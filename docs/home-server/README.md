# 홈서버 구성

[통합 README](../../README.md) · [AWS README](../aws/README.md) · [전체 구성 계획](../architecture.md)

Windows 10 + WSL2 Ubuntu 24.04 기반 홈서버 8대의 구성 안내다. 2026-11-08 `.201`·`.202`·`.203`의 PostgreSQL 실행 환경을 읽기 전용으로 확인하고 배포 코드를 맞췄다. PostgreSQL 관측 결과는 아래에 구분하며, 전체 서비스 배치와 통신 흐름은 목표 구성이다.

## 장비 배치

각 사설 IP는 물리 장비 한 대를 뜻한다. 표의 주소는 Windows LAN 주소이며 WSL 내부 주소와 구분한다.

| 사설 IP | 역할 |
| --- | --- |
| `192.168.0.199` | 게임 이동 서버 |
| `192.168.0.200` | 게임 서비스 서버 |
| `192.168.0.201` | Kafka·PostgreSQL 공용 노드 1 |
| `192.168.0.202` | Kafka·PostgreSQL 공용 노드 2 |
| `192.168.0.203` | Kafka·PostgreSQL 공용 노드 3 |
| `192.168.0.204` | 광고 서버 |
| `192.168.0.205` | 포인트 동기화 PC |
| `192.168.0.206` | Prometheus·Grafana·Jenkins PC |

Kafka와 PostgreSQL은 같은 장비 3대에서 각각 별도 클러스터로 구성한다. Kafka Connect도 Kafka와 같은 위치에 배치하는 계획이다. `.205`는 앞서 터널링으로 부르던 장비이며, 확정 역할은 포인트 동기화다.

## 통신 흐름

- AWS Nginx는 이동·서비스·광고 서버 각각과 요청·응답을 주고받는다.
- 이동·서비스·광고 서버는 서로 양방향으로 통신하고, 각각 PostgreSQL과 데이터를 주고받는다.
- 이동·서비스 서버는 Kafka에 데이터를 보낸다.
- Kafka와 PostgreSQL은 양쪽 방향 모두 Kafka Connector를 거친다.
- Kafka는 AWS Spark와 양방향으로 데이터를 주고받는다.
- 포인트 동기화 PC는 이동·서비스·광고 서버 및 PostgreSQL과 양방향으로 통신한다.
- Prometheus·Grafana·Jenkins PC는 홈서버와 AWS 서버 전체에 통신할 수 있어야 한다. S3 모니터링은 미정이다.

양방향 데이터 흐름이 모든 포트의 양방향 개방을 의미하지는 않는다. 실제 연결 시작 주체와 수신 서비스는 [방화벽 규칙](../security/firewall-rules.md)에서 구체화한다.

## 주소와 포트

WSL 내부 서비스는 기본 포트로 수신한다. Windows에서는 해당 기준값보다 5 높은 포트로 받아 WSL에 전달하며, `80`·`443`은 유지한다.

| 서비스 예시 | 다른 PC가 접속할 Windows 포트 | WSL 서비스 포트 |
| --- | ---: | ---: |
| SSH | 27 | 22 |
| PostgreSQL | 5437 | 5432 |
| Kafka 브로커 | 9097 | 9092 |
| Kafka 컨트롤러 | 9098 | 9093 |
| Kafka Connect REST API | 8088 | 8083 |

SSH `27`의 목적지는 WSL Linux SSH다. Patroni·etcd·HAProxy를 포함한 번호는 [포트 구성](../security/ports.md)을 참고한다. [포트 프록시 스크립트](../../srcs/set-up/windows-portproxy/README.md)는 대상 Windows에서 실행하며, 노드 1~6(.201~.206) 설정 예시를 제공한다. 2026-11-04 노드 1~4에 규칙을 적용하고 WSL SSH 접속을 확인했다. 클러스터 서비스 통신은 미검증이며 노드 5~6은 미적용이다.

## Ansible 구성 계획

홈서버 진입점은 `srcs/ansible/home-server/`에 작성했으며 공통 `roles/`를 사용한다. `kafka.yml`, `postgresql.yml`을 각각 실행하고 `site.yml`로 두 구성을 순서대로 실행할 수 있다. 상태 검증과 게임 서버의 TCP 접속 검사도 별도 실행 파일이다. Connect·Jenkins·Prometheus·Grafana는 이후 별도 역할로 확장한다.

모든 서비스의 설치 대상은 서버 목록에서 받는다. 현재 목표인 `.201`·`.202`·`.203`을 역할 내부에 고정하거나 PostgreSQL이 Kafka와 같은 장비에 있어야 한다는 조건을 넣지 않는다. SSH 접속 주소·포트, WSL 수신 주소·포트, 다른 노드에 알릴 주소·포트, 데이터 경로를 별도로 지정하도록 계획한다.

PostgreSQL은 Patroni·etcd·HAProxy까지 함께 구축한다. 기본 inventory는 `.201`·`.202`·`.203`에 각각 배치하며, 그룹을 바꿔 PostgreSQL·etcd·HAProxy를 별도 서버에 배치할 수 있다. PostgreSQL 18.6, Patroni 4.1.5, etcd 3.7.3, HAProxy 3.2.26을 사용한다. 복제 정책은 quorum·동기 대상 1대·strict=false이며 TLS 없이 DB 비밀번호 인증을 사용한다. 데이터 기본 경로는 WSL 내부 `/var/lib/postgresql/18/patroni`이고 AWS에서도 같은 역할을 재사용한다.

## 현재 사용할 수 있는 코드 안내

| 위치 | 현재 내용 |
| --- | --- |
| [Windows SSH README](../../srcs/set-up/windows-ssh/README.md) | 기존 Windows SSH·방화벽 준비 스크립트 안내 |
| [Windows WSL README](../../srcs/set-up/windows-wsl/README.md) | 기존 WSL 설치·배포 스크립트 안내 |
| [Kafka Ansible README](../../srcs/ansible/README.md) | 가져온 Kafka·Java·패키지 역할과 Kafka 실행 진입점 |

Kafka는 동적 KRaft 3노드·PLAINTEXT 구성으로 수신/광고 주소를 분리했다. PostgreSQL은 2026-11-08 Primary 1대와 streaming Standby 2대를 실제 조회했다. 기존 슬롯 동기화 서비스·Patroni hook·HBA·DCS 설정과 HAProxy 튜닝을 배포 코드에 반영했다. HAProxy는 DB 노드의 `127.0.0.1:5000/5001`, 통계는 `127.0.0.1:7000`에서만 수신한다. Windows의 5005/5006 전달 계획과 구분하며 게임 서버의 별도 DB 접속 경로는 남아 있다. 이번 수정본으로 서버를 재배포하거나 장애 전환을 시험하지는 않았다. 실제 앱 DB·논리 슬롯·publication은 없었으며 Connect의 설치·CDC 계정·슬롯·데이터 연동은 별도 단계다. [검증 기록](../ansinle/postgresql-validation.md)을 참고한다.

## 추가 확인할 내용

- Linux SSH 사용자·키·관리 권한과 실제 WSL 수신 주소.
- 배포할 서버의 리소스와 기본 경로 사용 여부, DB 비밀번호·실제 관측한 접속 출발지 CIDR.
- Kafka Connect의 양방향 연동 대상·커넥터 구성과 데이터 처리 규칙.
- 앱·포인트 동기화·모니터링·Jenkins의 상세 포트와 인증·접근 범위.
- AWS와 홈서버의 실제 연결 방식.

## 관련 문서

- [포트 구성](../security/ports.md)
- [방화벽 규칙](../security/firewall-rules.md)
- [보안 규칙](../security/security-rules.md)
- [비용 구성](../cost-plan.md)
