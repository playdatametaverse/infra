# terraform/stacks/workload-identity/main.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/workload-identity/main.tf) · [AWS 목록](../../../../README.md)

공개 HTTPS issuer와 정확한 서비스 계정 subject/audience를 신뢰하는 IAM 역할·PC 배포 역할을 만든다.

입력: `name`, `region`, `profile`, `account_id`, `issuer_url`, `namespace`, `service_accounts`, `policy_arns`, `deploy_principal_arns`.

출력: `workload_roles`, `deploy_role_arn`.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
