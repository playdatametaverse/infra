# AWS 구성

[통합 README](../../README.md) · [Terraform 실행 안내](../../srcs/aws/terraform/README.md) · [검증 기록](terraform-validation.md)

2026-11-07 대화에서 확정한 구성이다. 사용자가 platform을 적용한 뒤 실제 AWS에서 EC2 6대의 상태 검사, NAT·S3 Endpoint 각 4개, 피어링 10개, S3 보호 설정과 state 저장을 확인했다. EIP 연결 후 재계획에서 나타난 EC2 교체 차이를 코드에서 수정하고 실제 plan의 No changes를 확인했다. **후속 Ansible·서비스 배포와 실제 서버 간 통신 검증은 아직이다.**

이 문서는 **무엇을 구성하는지** 보는 기준 문서다. 실제 입력·명령·S3 세부 권한은 [Terraform 실행 안내](../../srcs/aws/terraform/README.md)에 모았다. 보통 이 두 문서만 읽으면 된다. 검증 기록은 검사 근거를 볼 때, [파일별 라우팅](../conf-routing/aws/README.md)은 특정 소스를 수정할 때 찾아본다.

## 계정과 사양

| 계정 | 역할 | 사양 | 디스크 |
| --- | --- | --- | --- |
| 1 | Nginx | t3.medium | 루트 20GiB |
| 1 | 별도 배스천 | t3.small | 루트 20GiB |
| 2 | Kubernetes 마스터 | t3.2xlarge | 루트 40GiB |
| 3 | Kubernetes 워커 1 | t3.large | 루트 50GiB |
| 4 | Kubernetes 워커 2 | t3.large | 루트 50GiB |
| 5 | Kubernetes 워커 3 | t3.large | 루트 50GiB |
| 2, 선택적 별도 실행 | PostgreSQL 3대 | 각각 t3.small | 각각 루트 20GiB + 데이터 50GiB |

기본 EC2는 6대다. PostgreSQL을 필요 시 별도 생성하면 9대이며 Kafka는 홈서버에 남긴다. Spark는 자체 kubeadm 클러스터의 Pod로 실행하고 EKS를 사용하지 않는다. 모든 T3는 Standard로 제한하며 Unlimited 입력을 거부한다. CPU 크레딧 초과 과금 대신 소진 시 성능 제한을 허용한다.

## 네트워크

- 서울 리전, 다섯 계정 모두 동일 물리 AZ ID 하나. VPC는 계정별 /16이며 기존 AWS·홈서버·WireGuard·Pod·Service 대역과 겹치지 않아야 한다.
- 각 VPC에 public/private 서브넷 하나씩, 피어링은 총 10개와 양방향 경로를 만든다. 계정별 같은 AZ 이름이 같은 위치를 의미한다고 가정하지 않는다.
- 계정 2~5의 단일 AZ에 NAT Gateway 하나씩 총 4개. 일반 인터넷 통신은 NAT를 사용하며 배스천 프록시가 필수 출구가 아니다.
- 같은 네 VPC에 S3 Gateway Endpoint 하나씩. 계정 1 데이터 버킷 접근은 NAT를 거치지 않는다. Endpoint는 IAM 권한을 대신하지 않는다.
- Nginx와 배스천에 EIP 하나씩, NAT용 EIP 4개로 기본 공인 IPv4 6개. 사설 Kubernetes 노드에는 공인 IP를 주지 않는다.
- 관리 SSH는 관리자 CIDR → 배스천 → 다른 노드 순서. 서비스 통신은 필요한 포트를 따로 허용한다.
- 외부 출발지는 관리 SSH 1개, 홈서버 WireGuard 1개(관리자와 같은 공인 IP), 웹서비스 7개로 구분한다. HTTP 80은 SG에서 웹 목록만 허용한다. HTTPS 443은 OIDC 문서용으로 연결을 열고 후속 Nginx에서 서비스 경로를 웹 목록으로 제한한다. Terraform 출력은 설정 요구사항이며 실제 Nginx 제한은 아직 적용하지 않았다.
- Calico VXLAN을 사용한다. 프로젝트 +5 기준의 VXLAN 4794/UDP 등은 후속 Ansible의 수신 설정과 맞춰야 한다.

## 앱·데이터·인증 경로

~~~text
외부 사용자 → AWS Nginx → WireGuard → 이동 .199 / 서비스 .200

앱 → HAProxy → PostgreSQL
PostgreSQL → Debezium/Kafka Connect → Kafka .201/.202/.203
Spark 워커 → WireGuard → AWS 배스천 → WireGuard → 각 Kafka 노드
Kafka에서 읽은 데이터 → Spark → S3 Bronze → Silver → Gold
PC 운영자 → 배포 역할 → S3 apps/<release>
탐색 앱 → 읽기 전용 역할 → S3 결과

인증: Kubernetes 서비스 계정 토큰 → AWS STS → 작업별 임시 권한
공개 검증 문서: 기존 Nginx의 별도 HTTPS OIDC 경로
~~~

홈서버 Kafka 3대 각각에 WireGuard를 설치한다. .199/.200을 Kafka 통로로 사용하거나 Tailscale을 섞지 않는다. WG 키·주소·라우팅·Kafka AWS용 listener는 후속 Ansible 대상이다. 광고 .204의 구체적인 Nginx 연결 경로는 이번 .199/.200 터널 확정에 포함하지 않는다.

앱 event 브랜치와 feat/15 파이프라인은 서로 다른 확인 기준이다. 확인한 feat/15 c0d9d3f의 Step1은 MySQL용 CDC이며 PostgreSQL용 전환은 남아 있다. Step2는 Kafka를 읽고 Delta에 저장하며 RustFS 전용 인증·배포 설정을 AWS S3/OIDC로 바꿔야 한다. 역방향 Kafka 발행·DB 반영을 이번 코드의 구현 기능으로 표시하지 않는다.

## S3 권한

계정 1에 서비스 데이터 버킷과 별도 Terraform state 버킷을 둔다. 서비스 데이터 접근 대상은 Spark 작업·PC 배포 작업·결과 탐색 앱뿐이다. Nginx·배스천·홈서버 앱·Kafka에는 데이터 S3 역할을 주지 않는다.

Bronze·Silver·Gold는 자기 출력/checkpoint/상태 기록에 쓰고 필요한 앞 단계만 읽는다. 탐색 앱은 결과 읽기 전용, PC 배포 역할은 특정 release 코드 읽기·업로드만 허용한다. 상세 prefix와 권한은 [Terraform 안내](../../srcs/aws/terraform/README.md#s3-접근-범위)를 따른다. OIDC의 subject/audience를 명시하고 서비스 계정별로 IAM 역할을 분리한다. S3 데이터는 Nginx를 경유하지 않는다.

## 실행 경계와 후속 작업

실행 순서는 state 버킷 준비 → 기본 인프라 생성 → Nginx의 HTTPS 인증 문서 준비 후 OIDC 역할 적용이다. PostgreSQL 대안은 필요할 때만 별도로 실행한다. 폴더별 담당 자원과 분리 이유는 [실행 루트](../../srcs/aws/terraform/README.md#실행-루트)에 정리했다.

후속 작업으로 [AWS WireGuard·Nginx Ansible](../../srcs/aws/ansible/README.md)을 작성했다. EC2 Nginx·배스천·워커 3대의 터널과 HTTP 점검 페이지를 먼저 준비하며 홈서버 설치·Kubernetes 설치는 포함하지 않는다. 앱 터널은 10.200.0.0/24, Kafka 터널은 10.200.1.0/24를 사용한다. bootcampmetaverse.site의 가비아 DNS·인증서는 나중에 준비하므로 TLS·앱 프록시는 기본 비활성이다. [로컬 검증 기록](edge-validation.md)은 실제 AWS 배포·통신 완료를 의미하지 않는다.

기존 [AWS PostgreSQL Ansible](../../srcs/ansible/aws/README.md)은 독립 실행 구성을 유지한다. Kubernetes 스왑 비활성화 및 재부팅 후 유지, kubelet failSwapOn=true, kubeadm·CNI·Spark·S3 임시 인증을 후속 작업에서 적용한다. 워커에 WireGuard를 설치해도 Pod 통신은 Calico·SNAT·NetworkPolicy 검증 후 연결한다. Terraform 완료 보고 후 Ansible, 다음 Prometheus·Grafana, 마지막 Jenkins 순서다.

모니터링은 홈서버 Prometheus가 배스천 경유 지속 SSH 포워딩으로 AWS 지표를 수집하는 계획이다. Terraform은 노드 exporter 수집용 포트만 준비하며 터널·exporter 설치를 하지 않는다.

자동 확장은 이번 범위에 없다. future_worker_inputs 출력으로 계정 3~5의 subnet·SG·AMI·사양·API·WireGuard 연결 정보를 제공한다. 고정 노드와 미래 확장 노드의 관리 태그를 구분하고, 이후 Launch Template·가입·Ready 확인·안전한 축소를 연결한다.

## 운영·비용

사용 예정은 한 주 월~금, 한국시간 08:30~22:00이다. 시작·중지·종료일 정리 자동화는 아직 없다. 준비 부팅 시간과 실제 생성/삭제 시각은 별도다.

과거 NAT 없는 약 5.4만 원 견적은 현재 사양에 적용하지 않는다. 마스터 사양 변경·NAT 4개·공인 IPv4 6개·기본 루트 EBS 230GiB·S3 버전 보관과 실제 전송량으로 다시 산정해야 한다. 선택 DB는 루트 60GiB+데이터 150GiB 및 EC2 3대가 추가된다. CPU Standard는 CPU 크레딧 초과 요금만 제한하며 NAT·EBS·S3·공인 IP·통신 요금은 별도다. EC2를 중지해도 생성된 NAT 등의 요금은 남는다.

데이터 EBS와 state 버킷은 삭제 방지, 데이터 S3는 자동 비우기 금지다. 금요일 종료 시 데이터·state 보존과 자원 정리 절차를 별도로 정해야 한다. [비용 문서](../cost-plan.md)
