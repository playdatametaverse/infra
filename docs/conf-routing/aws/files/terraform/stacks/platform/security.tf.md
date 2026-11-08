# terraform/stacks/platform/security.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/security.tf) · [AWS 목록](../../../../README.md)

관리 SSH·Kubernetes·WireGuard·모니터링·인터넷/S3 규칙을 계정별로 구성한다. kafka_proxy_ingress는 워커 3개 사설 서브넷 × 브로커 3포트의 배스천 TCP 수신 9개 규칙이다. 워커 송신은 배스천 /32의 해당 TCP 포트만 추가하며 이전 워커↔배스천 UDP 규칙은 제거했다. 홈서버↔배스천/Nginx UDP는 유지한다. k8s_peer_rules·web_egress 공통식과 계정별 rules1~rules5 호출은 유지한다. HTTP는 7개 웹 출발지, HTTPS는 OIDC 공개 문서 때문에 전체 수신을 유지하며 서비스 경로는 Nginx에서 제한한다.

[검증 범위](../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
