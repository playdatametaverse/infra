# terraform/stacks/platform/tests/platform.tftest.hcl

[소스](../../../../../../../../srcs/aws/terraform/stacks/platform/tests/platform.tftest.hcl) · [AWS 목록](../../../../../README.md)

모의 apply/plan으로 기본 6대·단일 AZ·NAT 4개·Standard·S3 권한·확장 계약과 잘못된 입력 거부를 검사한다.

HTTP의 웹 클라이언트 7개 제한, OIDC용 HTTPS 수신 유지, Nginx 제한 요구 출력, SSH·WireGuard 출발지 분리를 검사한다. 전체 웹 공개 입력 거부를 추가하여 run은 총 4개다. Nginx 서버의 실제 경로 접근 검증은 포함하지 않는다.

[Terraform 검증 기록](../../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
