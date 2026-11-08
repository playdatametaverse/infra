# AWS 구성

[통합 README](../../README.md) · [Terraform 실행 안내](../../srcs/aws/terraform/README.md) · [검증 기록](terraform-validation.md)

2026-11-07 대화에서 확정한 구성을 바탕으로 한다. 2026-11-08 삭제 후 사용자가 platform을 재생성했으며 실제 AWS 조회와 Terraform No changes를 확인했다. **새 EC2 IP를 Ansible hosts.local.yml에 반영했고 6대 모두 배스천 경유 SSH·Python·sudo 사전 점검을 통과했다.** 기존 state 버킷은 유지한다. 이후 Kubernetes 배포와 검증 보완을 거쳐 실제 마스터 1대·워커 3대의 Ready·기본 구성·DNS·6방향 워커 간 Service 통신을 확인했다. 홈서버 Kafka·Spark·S3 통신은 후속이다. [Kubernetes 검증 기록](kubernetes-validation.md)과 [재생성 검증 기록](terraform-validation.md#재생성-검증과-ansible-인벤토리-갱신--2026-11-08)을 따른다.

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

기본 platform의 계정별 Name 태그는 프로젝트명에 번호를 바로 붙인다. 예를 들어 metaverse1-bastion·metaverse1-nginx·metaverse2-control·metaverse3-worker-1·metaverse4-worker-2·metaverse5-worker-3이다. VPC·서브넷·라우팅·IGW·NAT·EIP·SG·S3 Endpoint도 metaverse1~metaverse5 접두사를 사용한다. 표시 이름은 display_name으로 분리하며, 재생성을 유발할 수 있는 SG 고유 이름·SSH 키페어 이름과 계정 profile·Terraform 식별자는 유지한다. 공유 S3 버킷·IAM·피어링의 기존 이름은 계정별 -account- 접두사 변경 대상이 아니다.

2026-11-08 표시 이름 변경을 실제 적용했다. plan JSON에서 56개 자원의 Name 태그 외 속성·다른 태그가 유지됨을 검사했고, apply는 0 add / 56 change / 0 destroy, 재조회 plan은 No changes였다. platform·postgresql validate와 기존 mock 테스트 9개를 통과했다. 진단 계획·적용 로그는 Git 제외 srcs/aws/terraform/.local/naming-change/에 보관한다.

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
Spark Pod → 워커 사설망 → 배스천 Nginx TCP 중계 → WireGuard → 각 Kafka 노드
Kafka에서 읽은 데이터 → Spark → S3 Bronze → Silver → Gold
PC 운영자 → 배포 역할 → S3 apps/<release>
탐색 앱 → 읽기 전용 역할 → S3 결과

인증: Kubernetes 서비스 계정 토큰 → AWS STS → 작업별 임시 권한
공개 검증 문서: 기존 Nginx의 별도 HTTPS OIDC 경로
~~~

홈서버 Kafka 3대 각각에 WireGuard를 설치한다. AWS 데이터 터널은 배스천에만 두며 워커에는 설치하지 않는다. 배스천 사설 TCP 19092·19093·19094는 각각 10.200.1.201·202·203의 AWS용 TCP 9094로 중계한다. Kafka가 AWS listener에서 광고할 주소도 배스천 사설 IP의 해당 포트다. 기존 LAN 9092·Windows 9097은 유지한다. .199/.200을 Kafka 통로로 사용하거나 Tailscale을 섞지 않는다. 홈서버 listener·터널 적용은 별도이며 광고 .204는 현재 앱 터널 범위에서 제외한다.

앱 event 브랜치와 feat/15 파이프라인은 서로 다른 확인 기준이다. 확인한 feat/15 c0d9d3f의 Step1은 MySQL용 CDC이며 PostgreSQL용 전환은 남아 있다. Step2는 Kafka를 읽고 Delta에 저장하며 RustFS 전용 인증·배포 설정을 AWS S3/OIDC로 바꿔야 한다. 역방향 Kafka 발행·DB 반영을 이번 코드의 구현 기능으로 표시하지 않는다.

## S3 권한

계정 1에 서비스 데이터 버킷과 별도 Terraform state 버킷을 둔다. 서비스 데이터 접근 대상은 Spark 작업·PC 배포 작업·결과 탐색 앱뿐이다. Nginx·배스천·홈서버 앱·Kafka에는 데이터 S3 역할을 주지 않는다.

Bronze·Silver·Gold는 자기 출력/checkpoint/상태 기록에 쓰고 필요한 앞 단계만 읽는다. 탐색 앱은 결과 읽기 전용, PC 배포 역할은 특정 release 코드 읽기·업로드만 허용한다. 상세 prefix와 권한은 [Terraform 안내](../../srcs/aws/terraform/README.md#s3-접근-범위)를 따른다. OIDC의 subject/audience를 명시하고 서비스 계정별로 IAM 역할을 분리한다. S3 데이터는 Nginx를 경유하지 않는다.

## 실행 경계와 후속 작업

실행 순서는 state 버킷 준비 → 기본 인프라 생성 → Nginx의 HTTPS 인증 문서 준비 후 OIDC 역할 적용이다. PostgreSQL 대안은 필요할 때만 별도로 실행한다. 폴더별 담당 자원과 분리 이유는 [실행 루트](../../srcs/aws/terraform/README.md#실행-루트)에 정리했다.

후속 작업으로 [AWS WireGuard·Nginx Ansible](../../srcs/aws/ansible/README.md)을 작성했다. edge.yml은 Nginx·배스천의 터널, 배스천의 Kafka TCP 중계, 웹 점검 페이지를 구성하고 기존 프로젝트 워커 터널을 정리한다. 앱 터널은 10.200.0.0/24, Kafka 터널은 10.200.1.0/24를 사용한다. bootcampmetaverse.site의 DNS 레코드·인증서는 후속이므로 TLS·앱 프록시는 기본 비활성이다. [Kafka 중계 검증 기록](kafka-proxy-validation.md)은 실제 AWS 배포·통신 완료를 의미하지 않는다.

별도 kubernetes.yml·verify-kubernetes.yml을 추가했다. containerd·kubeadm으로 마스터 1대·워커 3대를 구성하고 Calico VXLAN을 사용한다. 승인한 Pod 10.244.0.0/16·Service 10.96.0.0/12, 스왑 비활성화, API 6448·kubelet 10255·VXLAN 4794를 적용하며 내부 etcd·scheduler·controller-manager·kube-proxy 상태 포트는 기본값이다. 배스천으로 나가는 Pod 연결은 Calico natOutgoing으로 워커 사설 IP를 사용하며 실제 IPPool 설정도 검증한다. [Kubernetes 로컬 검증](kubernetes-validation.md)과 실제 배포 완료를 구분한다.

기존 [AWS PostgreSQL Ansible](../../srcs/ansible/aws/README.md)은 독립 실행 구성을 유지한다. Kubernetes·Calico의 실제 4노드 기본 구성과 Pod DNS·워커 간 Service 통신을 확인했다. 홈서버 준비 후 kafka_verify_home=true로 워커별 Pod에서 브로커별 Kafka 응답을 검사할 수 있다. Spark·S3 임시 인증·작업별 NetworkPolicy는 별도 후속이다. Terraform 완료 보고 후 Ansible, 다음 Prometheus·Grafana, 마지막 Jenkins 순서다.

모니터링의 최종 경로는 .206 Prometheus → HTTPS → 배스천 Nginx → EC2 지표다. Ansible monitoring.yml·verify-monitoring.yml은 기본 EC2 6대의 node_exporter 설치·자동 시작·배스천 경유 지표 검증을 제공한다. 배스천 loopback 및 나머지 사설 IP의 9105를 사용하고 기존 Terraform SG를 유지한다. HTTPS 중계·인증서·.206 수집·kubelet Pod 지표는 후속이며 실제 AWS 적용은 아직이다. [exporter 검증](node-exporter-validation.md)을 참고한다.

자동 확장은 이번 범위에 없다. future_worker_inputs 출력으로 계정 3~5의 subnet·SG·AMI·사양·API·Kafka bootstrap 주소와 wireguard_required=false를 제공한다. 고정 노드와 미래 확장 노드의 관리 태그를 구분하고, 이후 Launch Template·가입·Ready 확인·안전한 축소를 연결한다. 추가 워커의 WireGuard 키나 피어 등록은 필요하지 않다.

## 운영·비용

사용 예정은 한 주 월~금, 한국시간 08:30~22:00이다. 시작·중지·종료일 정리 자동화는 아직 없다. 준비 부팅 시간과 실제 생성/삭제 시각은 별도다.

과거 NAT 없는 약 5.4만 원 견적은 현재 사양에 적용하지 않는다. 마스터 사양 변경·NAT 4개·공인 IPv4 6개·기본 루트 EBS 230GiB·S3 버전 보관과 실제 전송량으로 다시 산정해야 한다. 선택 DB는 루트 60GiB+데이터 150GiB 및 EC2 3대가 추가된다. CPU Standard는 CPU 크레딧 초과 요금만 제한하며 NAT·EBS·S3·공인 IP·통신 요금은 별도다. EC2를 중지해도 생성된 NAT 등의 요금은 남는다.

데이터 EBS와 state 버킷은 삭제 방지, 데이터 S3는 자동 비우기 금지다. 금요일 종료 시 데이터·state 보존과 자원 정리 절차를 별도로 정해야 한다. [비용 문서](../cost-plan.md)
