# run-terraform.sh

- 대응 소스: `srcs/set-up/aws/run-terraform.sh`
- [소스 파일](../../../../../srcs/set-up/aws/run-terraform.sh)

독립 backend 키를 검사하고 plan/apply/inventory/destroy-plan 순서를 제공한다. apply 성공 후에만 인벤토리를 교체한다.

이 파일의 정적 검증과 실제 배포 결과는 별개다. 실행 상태는 작업 폴더의 validation.md를 확인한다.
