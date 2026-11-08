# terraform/stacks/platform/terraform.tfvars.example

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/terraform.tfvars.example) · [AWS 목록](../../../../README.md)

해당 루트의 실제 입력을 채우기 위한 예제다. REPLACE 항목은 사용자 확인이 필요하며 비밀키는 넣지 않는다.

admin_cidrs·web_client_cidrs·home_public_cidrs를 각각 관리자 SSH·웹서비스·홈서버 WireGuard 입력으로 구분한다.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
