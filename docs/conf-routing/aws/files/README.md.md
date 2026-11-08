# README.md

`spark/README.md`로 AWS용 YAML·Operator 설정·수동 Secret 등록·S3 코드 업로드를 안내한다. 이번 Spark는 OIDC 대신 수동 키를 사용하며 실제 배포·검증 완료를 의미하지 않는다.

[소스](../../../../srcs/aws/README.md) · [AWS 목록](../README.md)

AWS 소스 진입점이다. 2026-11-08 인프라 재생성·Terraform No changes·EC2 6대 SSH 사전 점검 완료와 서비스 미배포를 구분한다. 배스천 경유 점검·WireGuard·Nginx·Kubernetes 설치 및 검증 안내와 확장 참고 코드로 연결한다.

[Terraform 검증 기록](../../../aws/terraform-validation.md)에서 실제 AWS 조회·SSH 사전 점검과 아직 실행하지 않은 서비스 설치·홈서버 통신을 구분한다.

Kafka AWS 경로는 워커 사설 TCP → 배스천 Nginx stream → WireGuard → 홈서버 TCP 9094다. 워커 터널은 제거하고 배스천의 브로커별 19092·19093·19094를 사용한다. 최신 실행 조건과 검증 한계는 소스 README를 따른다.

monitoring.yml로 기본 EC2 6대의 호스트 지표 설치·검증을 연결한다. 실제 EC2 적용과 .206 HTTPS 수집 완료는 구분한다.
