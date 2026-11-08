# terraform/modules/compute/versions.tf

- 대응 소스: `srcs/set-up/aws/terraform/modules/compute/versions.tf`
- [소스 파일](../../../../../../../../srcs/set-up/aws/terraform/modules/compute/versions.tf)

기존 compute 모듈의 독립 복사본. IPv4·IPv6 SSH 27 초기화, IMDSv2, Standard 크레딧, 암호화 루트/EBS 및 데이터 EBS 삭제 방지를 유지한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
