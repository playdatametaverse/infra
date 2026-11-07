# terraform/stacks/state-bootstrap/main.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/state-bootstrap/main.tf) · [AWS 목록](../../../../README.md)

계정 1의 Terraform state 전용 S3 버킷을 생성하고 공개 차단·암호화·버전 관리·삭제 방지를 설정한다.

입력: `bucket_name`, `region`, `profile`, `account_id`.

출력: `backend`.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
