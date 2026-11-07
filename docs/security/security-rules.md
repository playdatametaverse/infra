# 보안 규칙

작성일: 2026-11-04 · AWS 권한 갱신: 2026-11-07

합의한 접근·권한 요구사항과 아직 결정하지 않은 정책을 구분한다. 계정·인증서·IAM·DB 권한·서비스 인증을 실제로 생성하거나 적용한 기록은 아니다.

## 확정된 접근 요구사항

| 주체 | 대상 | 요구사항 | 추가 확인할 범위 |
| --- | --- | --- | --- |
| 별도 AWS 배스천 EC2 | AWS 서버 전체 | Nginx·Kubernetes·Spark 등 AWS 서버에 관리 접속 가능 | 접속 계정·인증 방식·수행 권한 |
| Spark·탐색 앱·PC 배포 역할 | 계정 1 데이터 S3 | Spark·탐색 앱은 OIDC, 탐색 읽기 전용, PC는 기존 IAM 인증으로 배포 역할 AssumeRole 후 release 업로드 | 실제 principal·issuer·generation/release |
| 모니터링·Jenkins PC `192.168.0.206` | 홈서버 전체·AWS 서버 전체 | 모니터링·배포 등에 필요한 양방향 통신 | Prometheus·Grafana·Jenkins 각각의 계정과 작업 권한 |
| 이동·서비스·광고 서버 | PostgreSQL | 업무 데이터 사용·송수신 | DB·스키마·테이블·읽기·쓰기 범위 |
| Kafka Connector | Kafka·PostgreSQL | PostgreSQL CDC → Kafka | 커넥터별 계정·토픽·테이블·처리 범위 |
| 포인트 동기화 PC `192.168.0.205` | 이동·서비스·광고 서버와 PostgreSQL | 포인트 데이터 동기화 | API·DB 권한과 동기화 규칙 |
| AWS Spark | Kafka·S3 | Kafka 구독과 S3 Bronze·Silver·Gold 읽기·저장 | 토픽·버킷·경로별 권한 |

배스천은 Nginx와 별도의 EC2다. 2026-11-07 최신 확정에서는 배스천·Nginx·일반 EC2 노드에 데이터 S3 역할을 부여하지 않는다. Spark·탐색 앱은 서비스 계정별 임시 권한, PC는 별도 배포 역할을 사용한다. [AWS 권한 구성](../aws/README.md#s3-권한)을 따른다.

모니터링 도구는 Prometheus·Grafana를 사용한다. S3 모니터링 포함 여부는 아직 결정하지 않았으며, `.206`에 S3 객체 읽기·쓰기 권한을 부여한다고 정한 것도 아니다.

## 접속 환경과 작업 범위

- 홈서버 관리 접속 대상은 WSL Linux SSH다. Windows LAN 주소의 `27`에서 WSL `22`로 전달한다.
- AWS Ubuntu의 초기 SSH 수신 포트 `27`은 Terraform cloud-init에 작성했다. 실제 EC2 적용·접속은 미검증이다.
- 주소·포트는 [포트 구성](ports.md), 서비스 간 통신 요구는 [방화벽 규칙](firewall-rules.md)을 참고한다.
- Windows 포트 프록시 코드와 기존 적용 범위는 [실행 안내](../../srcs/set-up/windows-portproxy/README.md)를 따른다.
- PostgreSQL을 AWS에 배치하는 경우 홈서버와 독립된 클러스터로 구성한다. 환경별 계정·인증정보의 공유 여부는 아직 정하지 않았다.

## 사용자 확인이 필요한 보안 정책

| 항목 | 현재 상태 |
| --- | --- |
| 관리 계정·SSH 키·관리자 권한 범위 | 미정 |
| 서비스별 인증 방식과 계정별 권한 | 미정 |
| Kafka 브로커·컨트롤러의 TLS·사용자 인증 | 사용자 결정에 따라 TLS·SASL 없이 PLAINTEXT로 구현. ACL 설정 없음 |
| PostgreSQL·Patroni·etcd의 TLS | 사용자 결정에 따라 TLS 없이 구성 |
| PostgreSQL 관리자·복제 인증 | 비밀번호 인증(scram-sha-256). 서로 다른 실제 비밀번호를 배포 시 입력 |
| Patroni 관리 REST API·etcd 인증 | 원자료 기준으로 별도 계정·비밀번호 인증을 추가하지 않음 |
| Connect TLS·서비스 계정·토픽/DB 권한 | 별도 단계, 미정 |
| 비밀번호·키·인증서의 보관 및 전달 방식 | 미정 |
| S3 대상 버킷·경로와 IAM 세부 정책 | 계정 1 소유·작업별 경로·최소 권한은 Terraform 작성 및 mock 검증 완료. 실제 버킷명·generation/release·인증 주체와 AWS 적용은 남음. [세부 권한](../../srcs/aws/terraform/README.md#s3-접근-범위) |
| 관리 화면·REST API 접근 주체와 공개 범위 | 미정 |
| Prometheus 수집 인증·Grafana 사용자 권한·Jenkins 배포 권한 | 미정 |

이전에 제안한 보안 방식이나 가져온 코드의 기본값은 사용자 확정 정책으로 취급하지 않는다. 구체적인 설정은 해당 항목을 확인한 뒤 작성한다.

PostgreSQL의 복제 출발지 CIDR은 필수 입력이고 앱 접속 CIDR의 기본값은 빈 목록이다. 실제 Windows portproxy를 지난 출발지를 확인한 후 지정한다. DB 비밀값은 Git에서 제외한 `secrets.local.yml` 또는 Ansible Vault 등으로 전달할 수 있으며 저장소에는 예시 키와 `null`만 둔다. 이것은 조직 전체의 비밀값 관리 방식을 확정한 것이 아니다.

## 관련 문서

- [전체 구성 계획](../architecture.md)
- [포트 구성](ports.md)
- [방화벽 규칙](firewall-rules.md)
