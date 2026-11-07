# terraform/stacks/platform/security.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/security.tf) · [AWS 목록](../../../../README.md)

관리 SSH·Kubernetes·WireGuard·모니터링·인터넷/S3 접근 규칙을 계정별로 구성한다.

k8s_groups에서 계정별 control/worker SG를 선택하고, 공통 VXLAN·kubelet 규칙은 k8s_peer_rules, HTTP/HTTPS 송신은 web_egress에서 한 번 정의한다. provider가 다른 rules1~rules5 모듈 호출은 유지한다.

웹 제한 요구에 따라 공개 web-http 규칙을 web-http-<CIDR>별 TCP 80 규칙으로 교체했다. web-https는 OIDC 공개 문서 때문에 TCP 443 전체 IPv4 수신을 유지하며 서비스 경로의 제한은 후속 Nginx에서 수행해야 한다. admin/home 출발지 목록에 웹 클라이언트 목록을 섞지 않는다.

[Terraform 검증 기록](../../../../../../aws/terraform-validation.md)을 따른다. 실제 AWS 적용·Ansible 실행·통신 성공을 증명하는 문서가 아니다.
