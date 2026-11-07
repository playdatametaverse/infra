# terraform/stacks/platform/variables.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/variables.tf) · [AWS 목록](../../../../README.md)

실제 계정 5개·CIDR·AZ ID·AMI·공개키·접속 CIDR·데이터 버킷 입력과 Standard 전용 검증을 정의한다.

입력: `name`, `region`, `accounts`, `az_id`, `ami_id`, `public_key`, `root_volume_gib`, `cpu_credits`, `admin_cidrs`, `web_client_cidrs`, `home_public_cidrs`, `data_bucket_name`, `generation`, `release`, `ports`.

web_client_cidrs는 비어 있지 않은 IPv4 /32 목록을 요구하며 HTTP SG와 후속 Nginx의 서비스 경로 제한에 사용한다. SSH·홈서버 WireGuard 출발지와 분리한다.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
