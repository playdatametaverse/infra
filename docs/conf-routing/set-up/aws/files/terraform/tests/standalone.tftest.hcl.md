# terraform/tests/standalone.tftest.hcl

- 대응 소스: `srcs/set-up/aws/terraform/tests/standalone.tftest.hcl`
- [소스 파일](../../../../../../../srcs/set-up/aws/terraform/tests/standalone.tftest.hcl)

외부 AWS 호출 없이 mock provider로 계정 배치·크레딧·사설 주소·인벤토리·잘못된 CIDR 거부를 검사한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
