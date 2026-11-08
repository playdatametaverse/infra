# 홈서버와 AWS 전체 구성 계획

작성일: 2026-11-04 · AWS 목표 갱신: 2026-11-07

지금까지 합의한 서버 배치와 데이터 흐름을 정리한다. 홈서버는 사설 IP별로 장비 한 대를 배정하며 총 8대다. AWS는 기본 EC2 6대·S3·NAT 4개와 선택적 PostgreSQL 3대 구성을 작성했다. 실제 계정·주소 입력과 배포는 남아 있다.

이 문서는 구축 계획이다. 문서에 적힌 연결·권한이 실제 서버에 적용됐거나 검증됐다는 뜻은 아니다. DB는 PostgreSQL을 사용하며, 이전에 언급한 MySQL을 대체한다.

## 전체 배치

> 아래 PNG·SVG·draw.io 그림은 별도 Spark EC2를 두던 이전 9대 구성 참고다. 현재 목표는 EC2 6대와 Kubernetes 내부 Spark이며, 최신 배치·WireGuard·배스천 경유 수집 계획은 [AWS README](aws/README.md)를 따른다. 그림은 아직 갱신하지 않았다.

아래 과거 그림의 왼쪽은 홈서버, 오른쪽은 AWS다. 양방향은 `↔`, 단방향은 `→`다. 배스천의 S3 점선도 과거 권한안이며 현재는 데이터 S3 권한을 부여하지 않는다. 최신 흐름은 본문과 AWS README를 따른다.

![홈서버 8대와 AWS EC2 9대 구성안 및 S3 전체 흐름도. Kafka와 Spark는 양방향으로 연결한다.](assets/architecture/home-aws-architecture.png)

- [고해상도 PNG](assets/architecture/home-aws-architecture.png): 문서 삽입용 이미지.
- [SVG](assets/architecture/home-aws-architecture.svg): 확대 가능한 벡터 이미지.
- [draw.io 원본](assets/architecture/home-aws-architecture.drawio): 도형·레이블·화살표 편집용 파일.

그림의 이동·서비스·광고 역할과 실제 IP 배정은 아래 표에 정리한다. Kafka와 Spark는 양방향으로 데이터를 주고받으며, S3의 Bronze → Silver → Gold 가공은 Spark가 수행한다.

주요 환경 간 연결은 다음과 같다.

- AWS Nginx `↔` 홈서버의 이동·서비스·광고 서버 각각.
- 홈서버 Kafka `↔` AWS Spark `→` S3 Bronze.
- 홈서버 모니터링·Jenkins `↔` AWS 서버 전체.

## 홈서버 IP와 역할

아래 IP는 모두 `192.168.0`으로 시작하는 사설 LAN 주소다. Windows에서 연결을 받고 WSL 내부 서비스로 전달하는 계획이며, WSL 내부 IP와는 구분한다.

| 사설 IP | 장비 역할 | 배치 계획 |
| --- | --- | --- |
| `192.168.0.199` | 이동 PC | 게임 이동 서버 |
| `192.168.0.200` | 서비스 PC | 게임 서비스 서버 |
| `192.168.0.201` | 클러스터 노드 1 | Kafka·PostgreSQL 공용 |
| `192.168.0.202` | 클러스터 노드 2 | Kafka·PostgreSQL 공용 |
| `192.168.0.203` | 클러스터 노드 3 | Kafka·PostgreSQL 공용 |
| `192.168.0.204` | 광고 서버 | 광고 서비스 |
| `192.168.0.205` | 포인트 동기화 PC | 게임·광고 포인트 동기화 |
| `192.168.0.206` | 모니터링·Jenkins PC | Prometheus·Grafana 모니터링과 Jenkins |

Kafka와 PostgreSQL은 각각 별도의 클러스터이며 같은 장비 3대를 사용한다. Kafka Connector는 Kafka와 같은 위치에 묶어 표시한다. 이전에 터널링 서버라고 불렀던 `.205`의 역할은 포인트 동기화로 정정한다.

이 배치는 현재 목표다. Ansible에서는 모든 서비스의 대상 사설 IP를 서버 목록으로 지정하고, 설치 역할에 특정 IP나 다른 서비스와의 동일 장비 배치를 필수 조건으로 넣지 않는다. PostgreSQL은 Kafka 없이도 별도로 구축할 수 있게 계획한다.

## AWS 서버 구성안

| 역할 | EC2 수량 | 정해진 내용 |
| --- | ---: | --- |
| Nginx | 1대 | `t3.medium`, 도메인·API 요청 분기 |
| 배스천 | 1대 | t3.small, 관리 접속·Kafka WireGuard 중계 |
| Kubernetes 마스터 | 1대 | t3.2xlarge, kubeadm 제어 노드 |
| Kubernetes 워커 | 3대 | 각각 t3.large, Spark Driver·Executor Pod 실행 |
| **합계** | **6대** | **단일 물리 AZ, CPU Standard 고정, 실제 배포 전** |

Kubernetes는 제어 노드 1대와 워커 3대로 자체 구축한다. Spark Operator와 Driver·Executor Pod를 Kubernetes에서 실행하며 별도 Spark EC2는 두지 않는다.

S3는 EC2 내부 디스크가 아닌 독립된 저장 서비스다. 계정 1 데이터 버킷의 경로별로 Bronze·Silver·Gold·checkpoint·상태·실행 코드를 구분하며, Terraform state는 별도 버킷에 둔다. 계정 2~5에는 NAT와 S3 Gateway Endpoint를 각각 하나씩 둔다. 상세 배치·권한은 [AWS README](aws/README.md)를 따른다.

필요하면 PostgreSQL만 계정 2에 t3.small 3대로 별도 구축한다. 각 노드는 루트 20GiB와 데이터 EBS 50GiB를 사용한다. 홈서버와 AWS를 단일 PostgreSQL 클러스터로 묶지 않으며 Kafka는 홈서버에 유지한다. 기본 6대에는 포함하지 않는다. 실제 데이터 이전·CDC 재개·접속 경로는 이전 시 별도로 확정한다.

홈서버용과 AWS용 Ansible은 독립된 두 구성으로 나누고, 서비스별로 실행할 수 있게 계획한다. PostgreSQL의 공통 설치 로직은 재사용하되 SSH 접속 정보, 수신 주소·포트, 다른 노드의 접속 주소·포트, 데이터 경로는 환경별로 받는다. Jenkins·Prometheus·Grafana는 추후 별도 구성으로 확장할 대상이다.

## 서비스 요청과 데이터 방향

| 연결 | 방향 | 의미 |
| --- | --- | --- |
| bootcamp 도메인을 통한 클라이언트와 Nginx | `↔` | 요청·응답 |
| 광고 도메인을 통한 클라이언트와 Nginx | `↔` | 요청·응답 |
| Nginx와 이동 PC `.199` | `↔` | 이동 관련 API 요청·응답 |
| Nginx와 서비스 PC `.200` | `↔` | 서비스 관련 API 요청·응답 |
| Nginx와 광고 서버 `.204` | `↔` | 광고 요청·응답 |
| 이동 PC와 서비스 PC | `↔` | 서버 간 데이터 송수신 |
| 이동 PC와 광고 서버 | `↔` | 서버 간 데이터 송수신 |
| 서비스 PC와 광고 서버 | `↔` | 서버 간 데이터 송수신 |
| 이동·서비스 앱 → PostgreSQL → CDC → Kafka | `→` | 확인한 event 앱의 변경 데이터 전달 목표, PostgreSQL CDC 전환 필요 |
| 이동 PC와 PostgreSQL | `↔` | 데이터 사용·송수신 |
| 서비스 PC와 PostgreSQL | `↔` | 데이터 사용·송수신 |
| 광고 서버와 PostgreSQL | `↔` | 데이터 확인·송수신 |
| PostgreSQL과 Kafka | `→` | Kafka Connect·Debezium CDC 경유 |
| Kafka와 AWS Spark | `→` | Spark가 Kafka를 구독해 처리 |

Kafka와 PostgreSQL의 논리적 연결은 아래와 같다. Connector의 상세 설정은 별도 설계 대상이며, 아래 그림은 설치 완료나 검증 결과를 나타내지 않는다.

```mermaid
flowchart LR
    subgraph SHARED["192.168.0.201 · 202 · 203 공용 노드"]
        KAFKA["Kafka 클러스터<br/>Kafka Connector 포함"]
        PG["PostgreSQL 클러스터"]
        PG -->|"Debezium CDC"| KAFKA
    end
```

광고 서버와 Kafka의 직접 연결은 아직 지정하지 않았다. Nginx의 실제 도메인 문자열과 API별 분기 조건도 추가 확인한다.

## Kafka에서 S3까지의 처리

```mermaid
flowchart TD
    KAFKA["홈서버 Kafka<br/>Connector 포함"]
    SPARK["AWS Spark"]
    subgraph S3["S3"]
        BRONZE["Bronze · 원본"]
        SILVER["Silver"]
        GOLD["Gold"]
    end
    KAFKA -->|"Spark가 구독"| SPARK
    SPARK -->|"원본 저장"| BRONZE
    BRONZE -->|"Spark가 일정 주기로 읽고 가공·저장"| SILVER
    SILVER -->|"Spark가 읽고 가공·저장"| GOLD
```

현재 확인한 feat/15 파이프라인은 Spark가 Kafka를 읽어 S3에 저장한다. 역방향 Kafka 발행은 확인한 구현에 없다. Bronze → Silver → Gold는 Spark의 처리 과정이며 S3 자체가 가공하지 않는다. 원본은 AvailableNow 작업이고 운영 실행 주기는 미정이다. 워커 사설망 → 배스천 Nginx TCP 중계 → WireGuard → Kafka 각 노드 경로를 AWS Ansible에 구성했다. 배스천 19092·19093·19094가 각 Kafka의 AWS listener 9094에 대응하며 워커에 WireGuard는 설치하지 않는다. 실제 AWS·홈서버 연결은 별도 검증 대상이다.

## 포인트 동기화

포인트 동기화 PC `192.168.0.205`는 다음 대상과 각각 양방향으로 데이터를 주고받는다.

- 이동 PC `192.168.0.199`.
- 서비스 PC `192.168.0.200`.
- 광고 서버 `192.168.0.204`.
- PostgreSQL 클러스터.

포인트 동기화 주기·방식·데이터 규칙은 아직 정하지 않았다.

## 관리 접속과 모니터링

배스천은 AWS의 Nginx·Kubernetes 제어 노드·워커에 관리 접속한다. 최신 확정에서 배스천 EC2에 데이터 S3 권한을 부여하지 않는다. Spark·탐색 앱은 OIDC 역할, PC 배포는 별도 업로드 역할을 사용한다.

모니터링·Jenkins PC `192.168.0.206`은 홈서버 전체와 AWS 서버 전체에 양방향으로 통신할 수 있어야 한다. AWS 서버 범위에는 배스천도 포함한다. S3 모니터링 포함 여부와 수집 방식은 아직 확정하지 않았다. AWS 서버 지표는 배스천을 경유하는 지속 SSH 포워딩으로 홈서버 Prometheus가 수집할 계획이다.

모니터링 도구는 Prometheus와 Grafana를 사용한다. 수집 대상 지표·에이전트, 화면 접근 범위, Jenkins 실행·연결 방식은 추가 확인 대상이다.

여기서 전체 서버와 통신한다는 것은 연결 요구사항이다. 전체 포트를 무제한 허용하거나 모든 작업 권한을 부여하는 방화벽·보안 정책으로 확정한 것은 아니다. 실제 통신 포트와 접근 정책은 별도로 정한다.

## Windows에서 WSL로 전달하는 원칙

홈서버 구성 기준은 Windows 10 + WSL2 Ubuntu 24.04이며, Windows의 포트 프록시로 WSL 내부 서비스에 연결한다.

- WSL 내부 서비스는 기본 포트를 사용한다.
- Windows 수신 포트는 기본 포트보다 5 높게 배정한다.
- `80`과 `443`은 Windows와 WSL에서 같은 포트를 사용한다.
- SSH는 Windows `27` → WSL `22`로 전달한다. 접속 대상은 WSL Linux SSH다.
- AWS Ubuntu는 Windows 포트 프록시를 사용하지 않고 서비스 자체의 수신 포트를 기존 기본값보다 5 높게 설정한다. `80`·`443`은 유지하며 SSH는 `27`이다.
- Windows 포트 프록시는 [별도 Windows 스크립트](../srcs/set-up/windows-portproxy/README.md)로 조회·등록·갱신한다. 초기 설정은 노드 1~6(.201~.206)을 대상으로 한다. 2026-11-04 노드 1~4에 규칙을 적용하고 WSL SSH 접속을 확인했다. 노드 5~6은 미적용이며 클러스터 서비스 통신은 미검증이다. Ansible은 포트 프록시를 설정하지 않는다.

| 서비스 예시 | Windows 수신 | WSL 목적지 |
| --- | ---: | ---: |
| SSH | 27 | 22 |
| PostgreSQL | 5437 | 5432 |
| Kafka 브로커 | 9097 | 9092 |
| HTTP | 80 | 80 |
| HTTPS | 443 | 443 |

위 표는 합의한 전달 규칙의 예시다. 합의한 서비스별 번호는 [포트 구성](security/ports.md)에 정리한다. 앱·Spark 등의 추가 포트, WSL 내부 IP, 방화벽 허용 주소, WireGuard 터널 주소·라우팅·UDP 연결은 구현·검증 대상이다.

## 다음에 확인할 사항

- 도메인의 정확한 주소와 Nginx의 API별 라우팅 조건.
- AWS와 홈서버 WireGuard의 주소·라우팅 및 접근 허용 범위.
- 서비스별 전체 포트 전달 목록과 WSL 내부 IP 관리 방식.
- PostgreSQL용 CDC 전환과 실제 테이블·데이터 형식·장애 후 재개.
- kubeadm·CNI·Spark Operator의 버전·세부 설정과 작업별 자원 배정.
- Spark 실행 주기와 작업별 처리 조건.
- 실제 S3 버킷 이름·generation/release, OIDC 도메인, 모니터링 포함 여부.
- 포인트 동기화 방식과 데이터 규칙.
- AWS 실제 계정 ID·profile·AZ ID·AMI·겹치지 않는 주소 대역.

미정 사항은 임의로 채우지 않고 확인한 뒤 갱신한다.

## 관련 문서

- [포트 구성](security/ports.md): 환경별 수신·전달 포트와 미정 항목.
- [방화벽 규칙](security/firewall-rules.md): 통신 요구사항과 추가 확인할 허용 규칙.
- [보안 규칙](security/security-rules.md): 접근·권한 요구사항과 미정 정책.
- [비용 구성](cost-plan.md): 서버·저장소 구성 목록과 미확정 산정 참고.
- [기존 인프라 요청 자료](ansinle/ansible.md): 전달 자료이며, 이후 합의된 구성과 구분한다.
- [현재 Kafka Ansible 안내](../srcs/ansible/README.md): 현재 가져온 코드의 범위와 제한.
- [코드 탐색 라우팅](conf-routing/ROUTING-README.md): 구현 파일 탐색용 문서.
