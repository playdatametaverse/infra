# terraform/modules/security-rules/tests/rules.tftest.hcl

[소스](../../../../../../../../srcs/aws/terraform/modules/security-rules/tests/rules.tftest.hcl) · [AWS 목록](../../../../../README.md)

AWS API를 호출하지 않는 mock-provider plan 테스트다. UDP 및 TCP 하위 호환·포트 범위 보존, 역전 범위 거부, 전체 프로토콜 허용 거부를 검사한다. 실제 네트워크 연결이나 IAM 인증을 검사하지 않는다.
