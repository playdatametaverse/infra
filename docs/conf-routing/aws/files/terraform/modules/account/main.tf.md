# terraform/modules/account/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/account/main.tf) · [AWS 목록](../../../../README.md)

기존 network·compute·security-groups 모듈을 조합하고 선택적 S3 Gateway Endpoint를 붙인다.

선택 입력 display_name은 Name 태그 전용 접두사다. 미지정 시 name을 사용하며, platform은 프로젝트명에 계정 번호를 바로 붙인 값을 전달한다. network·compute의 표시 이름과 SG·S3 Endpoint의 Name 태그에 적용한다. SG 고유 이름은 기존 name, SSH 키페어 고유 이름은 key_name을 유지하여 표시 이름 변경으로 자원을 교체하지 않는다.

Endpoint 정책은 기존 데이터 버킷 접근과 별도로 해당 리전의 `prod-registry-k8s-io-<region>/containers/images/*`에 `s3:GetObject`만 허용한다. registry.k8s.io의 AWS 이미지 다운로드가 지역 S3로 연결되기 때문이다. 공개 이미지 읽기 허용은 데이터 버킷·IAM 권한을 확대하지 않으며, 임의의 S3 버킷이나 쓰기 권한을 추가하지 않는다.

입력: `name`, `display_name`, `account_key`, `vpc_cidr`, `az_id`, `ami_id`, `egress`, `key_name`, `public_key`, `ssh_port`, `cpu_credits`, `nodes`, `s3_bucket_arn`, `enable_s3_endpoint`.

출력: `vpc_id`, `subnet_ids`, `subnet_cidrs`, `route_table_ids`, `groups`, `instances`, `s3_prefix_list_id`, `nat_gateway_ids`.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.


선택 입력 `instance_profiles`(기본 빈 map)를 compute에 전달한다. platform은 확장 준비 활성 시 control에만 profile 이름을 넘기며 다른 노드는 그대로 유지한다.
