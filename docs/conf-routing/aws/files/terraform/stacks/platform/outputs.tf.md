# terraform/stacks/platform/outputs.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/outputs.tf) · [AWS 목록](../../../../README.md)

Ansible용 비밀값 없는 inventory, 선택 DB 네트워크, S3 정책, 미래 워커 확장 계약을 출력한다.

명시적인 계정 모듈 5개의 참조를 account_modules에 모으고 account_links·groups·instances를 공통 식으로 조립한다. 모듈을 추가로 호출하는 것이 아니다. inventory.nginx_requirements에는 서비스 허용 CIDR·OIDC 문서만 공개·서비스 프록시 전 제한 적용 요구사항을 추가했다. 이는 실제 Nginx 설정 적용 결과가 아니다.

출력: `inventory`, `account_links`, `s3`, `postgresql_network`, `future_worker_inputs`.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
