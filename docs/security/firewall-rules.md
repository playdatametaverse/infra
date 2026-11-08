# 방화벽 규칙

작성일: 2026-11-04

지금까지 합의한 통신 요구사항을 기록한다. 아래 표는 실제 방화벽 허용 규칙이나 적용 결과가 아니다. `↔`는 데이터 송수신 요구를 뜻하며, 양쪽에서 새 연결을 시작하는지 또는 요청에 응답하는지는 프로토콜별로 확인해야 한다.

## 서비스 통신 요구사항

홈서버 IP의 공통 앞부분은 `192.168.0`이다. `.201`·`.202`·`.203`에는 Kafka·PostgreSQL을 함께 배치하고 Kafka Connector도 같은 위치에 둔다.

| 대상 A | 방향 | 대상 B | 목적 |
| --- | --- | --- | --- |
| bootcamp·광고 도메인 클라이언트 | ↔ | AWS Nginx | 서비스 요청·응답 |
| AWS Nginx | ↔ | 이동 `.199`, 서비스 `.200`, 광고 `.204` 각각 | 도메인·API에 따른 분기 |
| 이동 `.199` | ↔ | 서비스 `.200` | 서버 간 데이터 송수신 |
| 이동 `.199` | ↔ | 광고 `.204` | 서버 간 데이터 송수신 |
| 서비스 `.200` | ↔ | 광고 `.204` | 서버 간 데이터 송수신 |
| 이동 `.199`, 서비스 `.200` | → | PostgreSQL → CDC → Kafka | 확인한 event 앱의 변경 데이터 전달 |
| 이동 `.199`, 서비스 `.200`, 광고 `.204` 각각 | ↔ | PostgreSQL 클러스터 | 업무 데이터 사용 |
| PostgreSQL 클러스터 | → | Kafka 클러스터 | Kafka Connect·Debezium CDC 경유 |
| AWS Spark 워커 | → | 배스천 → Kafka | 사설 TCP 중계 → WireGuard로 Kafka 구독 |
| AWS Spark | → | S3 Bronze | Kafka에서 받은 원본 저장 |
| S3 Bronze·Silver | → | AWS Spark | 가공할 데이터 읽기 |
| AWS Spark | → | S3 Silver·Gold | 가공 결과 저장 |
| 포인트 동기화 `.205` | ↔ | 이동 `.199`, 서비스 `.200`, 광고 `.204`, PostgreSQL 각각 | 포인트 동기화 |
| 모니터링·Jenkins `.206` | ↔ | 홈서버 전체·AWS 서버 전체 | Prometheus·Grafana 모니터링 및 Jenkins 작업 |
| 별도 AWS 배스천 | ↔ | AWS 서버 전체 | 관리 접속 |

Kafka가 S3에 직접 적재하는 흐름은 없다. 광고 서버와 Kafka의 직접 연결은 아직 정하지 않았다. 최신 확정에서는 배스천에 데이터 S3 역할을 부여하지 않는다. 모니터링 서버의 S3 모니터링 포함 여부도 미정이다.

클러스터 내부 통신으로 Kafka 브로커·컨트롤러 간 연결, PostgreSQL 복제, Patroni·etcd·HAProxy 관련 연결도 필요하다. 각 구성요소의 실제 배치·연결 시작 주체·허용 범위는 상세 설계에서 확인한다.

AWS SG는 [platform 보안그룹 구성](../../srcs/aws/terraform/stacks/platform/security.tf)에 작성했다. 관리자 → 배스천 → 노드 SSH, API·kubelet·Calico VXLAN, WireGuard·exporter·S3 Endpoint 및 NAT용 HTTP/HTTPS를 구분한다. 실제 AWS·호스트 방화벽에는 아직 적용하지 않았다. 터널은 Nginx ↔ .199/.200과 배스천 ↔ Kafka .201/.202/.203을 구분한다. 워커는 WireGuard 없이 배스천 사설 TCP 19092·19093·19094로 연결한다. SG와 배스천 Nginx는 워커 사설 서브넷만 허용하며, 배스천 터널 출력은 Kafka TCP 9094와 ICMP만 허용한다. 홈서버 wg-data 입력도 10.200.1.1에서 자기 터널 IP의 TCP 9094로 오는 연결만 별도로 허용해야 한다.

외부 웹서비스 출발지 7개는 web_client_cidrs, 관리 SSH 출발지는 admin_cidrs, 홈서버 터널 출발지는 home_public_cidrs로 받는다. HTTP 80은 웹 목록만 허용한다. HTTPS 443 SG는 공개 OIDC 문서 접근을 위해 열어 두며 웹서비스 경로의 IP 제한은 후속 Nginx에서 적용한다. 관리 SSH와 홈서버 WireGuard는 같은 단일 공인 /32로 확정했고 로컬 입력에 반영했다.

## 환경별 포트 기준

- 홈서버: Windows LAN 주소의 기본값 +5 포트에서 받아 WSL 기본 포트로 전달한다. HTTP `80`·HTTPS `443`은 유지한다.
- SSH: Windows `27` → WSL Linux SSH `22`다.
- AWS Ubuntu: 서비스 자체가 기본값 +5 포트에서 수신하며 `80`·`443`은 유지한다.
- 서비스별 번호는 [포트 구성](ports.md)을 기준으로 한다. 번호 배정만으로 인터넷 공개나 전체 대역 허용을 결정하지 않는다.
- Windows 포트 프록시 코드와 기존 적용 범위는 [실행 안내](../../srcs/set-up/windows-portproxy/README.md)를 따른다. 이번 AWS 문서 정리에서 설정을 변경하지 않는다.

## 규칙 확정 전에 확인할 사항

| 확인 항목 | 현재 상태 |
| --- | --- |
| AWS와 홈서버 사이의 연결 방식·실제 접근 주소 | 앱 10.200.0.0/24, Kafka 10.200.1.0/24. 실제 터널·Kafka listener 연결은 추가 검증 |
| 관리 PC·AWS 노드의 IP 또는 허용 대역 | 미정 |
| 앱·포인트 동기화·Spark·모니터링·Jenkins 상세 포트 | 미정 |
| 서비스별 연결 시작 주체·수신 대상·프로토콜 | 상세 확인 필요 |
| Windows·WSL 및 AWS 측에서 실제 관측되는 출발지 주소 | 확인 필요 |
| 인터넷 공개 서비스·관리 화면 공개 범위 | 미정 |
| PostgreSQL의 직접 접속과 HAProxy 경유 접속 대상 | 상세 확인 필요 |
| Windows·Linux 방화벽 및 AWS 보안 그룹의 개별 허용 규칙 | AWS SG 코드·mock 검증 완료, 호스트/터널·실제 통신은 미검증 |

전체 서버와 통신해야 한다는 요구를 전체 포트·전체 출발지 허용으로 해석하지 않는다. 미정 항목은 사용자 확인 후 구체적인 규칙으로 작성한다.

## 관련 문서

- [전체 구성 계획](../architecture.md)
- [포트 구성](ports.md)
- [보안 규칙](security-rules.md)
