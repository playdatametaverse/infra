# terraform/stacks/postgresql/main.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/postgresql/main.tf) · [AWS 목록](../../../../README.md)

계정 2 기존 사설 서브넷의 t3.small 3대·전용 EBS·클러스터 및 명시된 클라이언트 SG를 독립 state로 관리한다.

입력: `name`, `region`, `profile`, `account_id`, `vpc_id`, `subnet_id`, `az_id`, `ami_id`, `public_key`, `cpu_credits`, `root_gib`, `data_gib`, `bastion_cidr`, `client_cidrs`, `ports`.

출력: `inventory`.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
