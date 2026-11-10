# terraform/stacks/platform/outputs.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/outputs.tf) · [AWS 목록](../../../../README.md)

계정 모듈 참조를 모아 inventory·account_links·s3·postgresql_network·future_worker_inputs를 출력한다. inventory.wireguard_hub 대신 kafka_wireguard_endpoint(홈서버용 공인 IP/UDP 포트/터널 IP)와 kafka_proxy(사설 IP·브로커별 포트·backend 9094·워커 CIDR·bootstrap_servers)를 제공한다. future_worker_inputs는 wireguard_required=false와 kafka_bootstrap_servers를 제공한다. nginx_requirements는 접근 제한 요구일 뿐 실제 서버 설정 결과가 아니다. 출력에는 개인키를 포함하지 않으며 Ansible 로컬 인벤토리 자동 갱신은 하지 않는다.

[검증 범위](../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.


`future_worker_inputs.instance_type`은 추가 워커용 t3.medium이다. 확장 준비 활성 시 전용 키 이름을 출력하고 Account 태그도 포함한다. 기본 워커의 t3.large는 변경하지 않는다. 실제 템플릿·IAM 연결 정보는 autoscaler.tf의 autoscaler 출력에서 제공한다.
