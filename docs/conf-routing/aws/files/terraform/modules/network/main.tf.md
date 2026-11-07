# terraform/modules/network/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/network/main.tf) · [AWS 목록](../../../../README.md)

입력한 AZ ID만으로 서브넷·IGW·선택 NAT·라우팅을 만든다. 현재 루트는 동일 AZ ID 하나씩 사용한다.

입력: `name`, `cidr`, `az_ids`, `public_subnets`, `egress`.

출력: `vpc_id`, `subnet_ids`, `subnet_cidrs`, `route_table_ids`, `nat_gateway_ids`, `nat_routes`.

최초 가져온 파일을 이번 요구에 맞춰 수정했다. import-manifest.json은 최초 원본 기준을 보존하며 수정본의 현재 해시를 뜻하지 않는다.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
