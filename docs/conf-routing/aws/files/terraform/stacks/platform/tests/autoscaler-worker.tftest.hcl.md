# terraform/stacks/platform/tests/autoscaler-worker.tftest.hcl

[소스](../../../../../../../../srcs/aws/terraform/stacks/platform/tests/autoscaler-worker.tftest.hcl) · [AWS 목록](../../../../../README.md)

platform의 terraform test에서 autoscaler-worker 모듈을 별도 실행하는 mock 테스트 1개다. Standard medium, 기존 사설망·공인 IP 없음, 암호화 gp3·종료 시 삭제, IMDSv2·worker IAM profile 없음, IPv4/IPv6 SSH, join 토큰 미포함, 리소스 소유 태그, 신뢰 역할·권한 범위를 검사한다. 테스트 키와 AWS 식별자는 합성 fixture다. 실제 AWS 권한 평가나 부하·가입·종료 성공을 검증하지 않는다.
