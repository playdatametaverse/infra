# terraform/modules/security-rules/main.tf

[소스](../../../../../../../srcs/aws/terraform/modules/security-rules/main.tf) · [AWS 목록](../../../../README.md)

TCP/UDP·포트 범위·SG/CIDR·S3 prefix list 규칙과 입력 검증을 제공한다. 기존 단일 TCP 입력을 지원한다.

all_rules에서 to_port의 기본값과 숫자 변환을 한 번 처리하고 검증식은 정규화한 값을 사용한다. 개별 자원의 입력·기본값 처리와 자원 주소는 유지한다.

입력: `ingress`, `egress`, `public_ingress`, `public_egress`, `prefix_egress`.

출력: `ingress`, `egress`, `public_ingress`.

최초 가져온 파일을 이번 요구에 맞춰 수정했다. import-manifest.json은 최초 원본 기준을 보존하며 수정본의 현재 해시를 뜻하지 않는다.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
