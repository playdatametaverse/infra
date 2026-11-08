# ansible/inventory/group_vars/all/edge.yml

[소스](../../../../../../../../srcs/aws/ansible/inventory/group_vars/all/edge.yml) · [AWS 목록](../../../../../README.md)

wg_addresses는 nginx-1=10.200.0.1, bastion-1=10.200.1.1만 가진다. 앱 .199/.200과 Kafka .201/.202/.203 공개키를 보존하며 워커 터널 주소·wg_pod_cidrs·wg_kafka_ports는 제거했다. kafka_proxy_host는 배스천 private_ip, kafka_proxy_allowed_cidrs는 워커 3개 사설 /24, kafka_proxy_brokers는 201→19092·202→19093·203→19094, kafka_proxy_backend_port는 9094다. Terraform inventory.kafka_proxy와 맞춰야 한다. kafka_verify_home=false로 홈서버 검사만 기본 생략한다. 앱 도메인·7개 IP 제한·TLS/프록시 기본 비활성은 유지한다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
