# terraform/modules/db-account/main.tf

- 대응 소스: `srcs/set-up/aws/terraform/modules/db-account/main.tf`
- [소스 파일](../../../../../../../../srcs/set-up/aws/terraform/modules/db-account/main.tf)

기존 VPC 안의 새 사설 서브넷과 라우팅 연결·DB SG·compute 호출을 구성한다. 복제/관리/프록시 포트만 허용한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
