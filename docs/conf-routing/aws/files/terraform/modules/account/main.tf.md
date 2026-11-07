# terraform/modules/account/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/account/main.tf) · [AWS 목록](../../../../README.md)

기존 network·compute·security-groups 모듈을 조합하고 선택적 S3 Gateway Endpoint를 붙인다.

입력: `name`, `account_key`, `vpc_cidr`, `az_id`, `ami_id`, `egress`, `key_name`, `public_key`, `ssh_port`, `cpu_credits`, `nodes`, `s3_bucket_arn`, `enable_s3_endpoint`.

출력: `vpc_id`, `subnet_ids`, `subnet_cidrs`, `route_table_ids`, `groups`, `instances`, `s3_prefix_list_id`, `nat_gateway_ids`.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
