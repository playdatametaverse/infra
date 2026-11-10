# terraform/stacks/platform/accounts.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/accounts.tf) · [AWS 목록](../../../../README.md)

단일 AZ의 계정별 VPC·노드 모듈을 호출하고 계정 2~5에 NAT·S3 Endpoint를 활성화한다.

계정 1~5의 display_name은 각각 `${var.name}1`~`${var.name}5`다. 프로젝트가 metaverse이면 EC2 Name은 metaverse1-bastion, metaverse1-nginx, metaverse2-control, metaverse3-worker-1, metaverse4-worker-2, metaverse5-worker-3이 된다. VPC·서브넷·라우팅 테이블·IGW·NAT·EIP·SG·S3 Endpoint의 계정별 Name 접두사도 동일하다. name·key_name과 account_key는 기존 값으로 유지하며 계정 profile이나 Terraform 주소를 바꾸지 않는다.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.


`enable_autoscaler=true`이면 계정 2의 control에만 스케일러 instance profile을 연결한다. 기본값 false에서는 기존 profile 없는 구성을 유지한다.
