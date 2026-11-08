# 홈서버·AWS 인프라 구성

게임·광고 서비스, Kafka·PostgreSQL 클러스터, AWS Spark·S3 데이터 처리를 위한 구성 계획과 구축 코드를 관리한다.

홈서버는 Windows 10 + WSL2 Ubuntu 24.04의 8대 구성이다. AWS는 2026-11-08 삭제 후 재생성했으며 단일 AZ의 EC2 6대·NAT 4개, Terraform No changes와 배스천 경유 SSH 사전 점검을 확인했다. 기존 state 버킷은 유지한다. 필요 시 계정 2에 PostgreSQL t3.small 3대를 별도 생성하는 실행 구성도 준비한다. WireGuard·Nginx·Kubernetes Ansible 코드는 작성했으며 실제 서비스 설치·Spark는 후속이다.

**이 문서의 목표 구성과 현재 구현 상태는 다르다.** 홈서버 Kafka 동적 KRaft Ansible과 홈서버·AWS 공통 PostgreSQL 클러스터 역할을 작성했다. PostgreSQL은 Patroni·etcd·HAProxy를 함께 구성하며 환경별 실행 파일을 둔다. 문서의 포트·통신·권한 요구사항은 실제 서버 적용 완료를 의미하지 않는다.

## 환경별 안내

필요할 때 기본 platform에 추가하는 PostgreSQL 구성은 [독립 AWS DB 폴더](srcs/set-up/aws/README.md)에 있다. 계정 1에 2대·계정 2에 1대의 t3.small과 DB 전용 서브넷을 추가하며, 기존 홈서버와 별도 클러스터로 구축한다.

| 환경 | 요약 | 상세 문서 |
| --- | --- | --- |
| 홈서버 | 이동·서비스·광고, Kafka·PostgreSQL, 포인트 동기화, 모니터링·Jenkins | [홈서버 README](docs/home-server/README.md) |
| AWS | Nginx·배스천·Kubernetes·Spark·S3, PostgreSQL 독립 구축 대안 | [AWS README](docs/aws/README.md) |

## 전체 흐름

- bootcamp·광고 도메인 요청은 AWS Nginx에서 이동·서비스·광고 서버로 분기한다.
- 확인한 event 앱은 PostgreSQL에 저장하며 PostgreSQL CDC → Kafka → Spark로 전달하는 구성을 사용한다. feat/15의 기존 MySQL CDC를 PostgreSQL용으로 전환하는 작업은 남아 있다.
- Spark가 Kafka를 읽어 S3 Bronze에 원본을 저장하고 Silver·Gold로 가공한다. 역방향 Kafka 발행·DB 반영은 현재 확인한 파이프라인 구현에 포함하지 않는다.
- 계정 1의 데이터 S3에는 Spark 작업·PC 배포 작업·결과 탐색 앱만 접근한다. 작업별 OIDC 역할과 별도 state 버킷을 사용한다.
- 포인트 동기화 PC는 게임·광고 서버 및 PostgreSQL과 양방향으로 통신한다.
- Prometheus·Grafana·Jenkins PC는 홈서버·AWS 서버 전체와 통신하고, 별도 배스천 EC2는 AWS 서버 관리 접속을 담당한다.

전체 연결 방향과 흐름도는 [전체 구성 계획](docs/architecture.md)을 참고한다. 위 목록은 주요 흐름을 요약한 것이다.

## 현재 코드와 계획 상태

| 항목 | 저장소 상태 | 안내 |
| --- | --- | --- |
| Windows SSH·방화벽 준비 | 기존 스크립트 있음 | [Windows SSH README](srcs/set-up/windows-ssh/README.md) |
| Windows WSL 설치·배포 | 기존 스크립트 있음 | [Windows WSL README](srcs/set-up/windows-wsl/README.md) |
| Kafka Ansible | 동적 KRaft 3노드·Java 21·상태 검증·순차 변경 적용 코드 작성 | [Kafka 실행 안내](srcs/ansible/README.md) |
| 홈서버 수신·접속 주소 분리 | Kafka·PostgreSQL·Patroni·etcd의 수신/광고 주소 분리 구현 | 실제 Windows 전달 경로 검증은 배포 시 필요 |
| PostgreSQL 클러스터 | PostgreSQL 18.6·Patroni 4.1.5·etcd 3.7.3·HAProxy 3.2.26 역할 작성 | [PostgreSQL 검증 기록](docs/ansinle/postgresql-validation.md) |
| 홈서버용·AWS용 Ansible | 독립 실행 폴더와 공통 역할 분리 | [홈서버](srcs/ansible/home-server/README.md) · [AWS PostgreSQL](srcs/ansible/aws/README.md) |
| AWS Terraform | 기존 5개 모듈 재사용, 기본 인프라·state·OIDC·선택 DB 실행 구성 작성 | [AWS 작업 폴더](srcs/aws/README.md) · [Terraform 검증](docs/aws/terraform-validation.md) |
| Jenkins·Prometheus·Grafana | 이후 확장 대상 | 배스천 경유 Prometheus 수집 구성 계획 |
| Windows 포트 프록시 | 노드 1~4 적용·WSL SSH 접속 확인, 노드 5~6 미적용 | [실행 안내](srcs/set-up/windows-portproxy/README.md) |

기존 Windows 준비 스크립트의 Windows SSH 접속과, 향후 Linux Ansible이 사용할 WSL SSH 접속은 구분한다. 실행 전에는 해당 하위 README의 준비 조건과 제한을 확인한다.

Kafka의 기존 검사 결과는 [가져오기 검증 기록](docs/ansinle/kafka-validation.md)에 있다. 해당 기록은 실제 목표 서버의 클러스터 구축 완료를 증명하지 않는다.

## Ansible 설계 방향

- 홈서버용과 AWS용을 독립된 두 구성으로 나눈다.
- Kafka·PostgreSQL 및 향후 Jenkins·Prometheus·Grafana를 서비스별로 실행할 수 있게 한다.
- 설치 대상 사설 IP는 서버 목록으로 받으며, 역할에 특정 IP를 고정하지 않는다.
- 서비스별 배치 대상을 분리한다. Kafka와 PostgreSQL의 동일 장비 배치를 필수 조건으로 넣지 않는다.
- SSH 접속 정보, 실제 수신 주소·포트, 다른 노드가 사용할 주소·포트, 데이터 경로를 구분한다.
- PostgreSQL 로직은 홈서버·AWS에서 재사용하되 각 클러스터는 독립적으로 구성한다.

홈서버 진입점은 `srcs/ansible/home-server/`, AWS PostgreSQL 진입점은 `srcs/ansible/aws/`, 공통 역할은 `srcs/ansible/roles/`에 있다. 서비스별 그룹으로 설치 대상을 지정한다. 서버 목록이나 데이터 경로 변경만으로 기존 데이터 이전과 클러스터 노드 교체가 자동 수행되는 것은 아니다.

## 문서 안내

| 문서 | 내용 |
| --- | --- |
| [전체 구성 계획](docs/architecture.md) | 전체 흐름도, 서버 배치, 데이터 방향 |
| [포트 구성](docs/security/ports.md) | 홈서버 전달 포트와 AWS 서비스 수신 포트 |
| [방화벽 규칙](docs/security/firewall-rules.md) | 통신 요구사항과 미정인 허용 규칙 |
| [보안 규칙](docs/security/security-rules.md) | 접근·권한 요구사항과 미정 정책 |
| [비용 구성](docs/cost-plan.md) | 구성 목록, 미확정 비용 항목·계산식 |
| [코드 탐색 라우팅](docs/conf-routing/ROUTING-README.md) | 기존 코드의 위치와 역할 안내 |
| [Ansible 파일별 라우팅](docs/conf-routing/ansibel/kafka/README.md) | Kafka·PostgreSQL 실행·역할·검증 소스와 대응 문서 |
| [Windows SSH 파일별 라우팅](docs/conf-routing/set-up/windows-ssh/README.md) | SSH·방화벽 소스 5개와 대응 문서 |
| [Windows WSL 파일별 라우팅](docs/conf-routing/set-up/windows-wsl/README.md) | WSL·인증·테스트 소스 16개와 대응 문서 |
| [Windows·WSL 인프라 요청 자료](docs/ansinle/ansible.md) | 초기 전달 자료. 이후 합의한 구성과 구분 |
| [초기 구성 자료](docs/set-up/set-up.md) | 초기 배치 검토 자료. 현재 확정 구성과 구분 |

`docs/ansinle/`은 실제 폴더 이름이다. 초기 자료의 가정이나 버전·정책을 현재 확정값으로 자동 적용하지 않는다.

## 아직 확인할 내용

AWS와 홈서버는 WireGuard, 모니터링은 배스천 경유 SSH 포워딩으로 연결한다. Spark는 자체 Kubernetes·Calico VXLAN을 사용한다. Terraform 코드 검증 후 보고하고 Ansible로 넘어가며, 스왑은 마스터·워커에서 비활성화할 예정이다. 실제 계정·주소·도메인·AMI·터널 설정·처리 주기·비용 입력은 추가 확인 대상이다. Terraform → Ansible → Prometheus·Grafana → Jenkins 순서를 따른다.
