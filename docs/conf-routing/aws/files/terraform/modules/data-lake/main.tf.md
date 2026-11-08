# terraform/modules/data-lake/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/data-lake/main.tf) · [AWS 목록](../../../../README.md)

비공개·암호화·버전 관리 S3와 Bronze/Silver/Gold/탐색/PC 배포별 경로 제한 IAM 정책을 만든다.

입력: `name`, `bucket_name`, `pipeline_prefix`, `generation`, `release`.

출력: `bucket_name`, `bucket_arn`, `policy_arns`, `access_paths`, `policy_json`.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
