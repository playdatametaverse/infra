# terraform/stacks/platform/variables.tf

[소스](../../../../../../../srcs/aws/terraform/stacks/platform/variables.tf) · [AWS 목록](../../../../README.md)

기존 계정 5개·CIDR·AZ ID·AMI·공개키·접속 CIDR·버킷·Standard 전용 입력에 kafka_proxy_ports를 추가했다. 키는 201/202/203, 기본값은 19092/19093/19094다. 고유한 정수 1024~65535이며 기존 ports 값과 충돌하지 않아야 한다. 기존 name·region·accounts·root_volume_gib·generation·release·admin_cidrs·web_client_cidrs·home_public_cidrs 등의 검증도 유지한다. 비밀 액세스 키·SSH 개인키 입력이 아니다.

[검증 범위](../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.


`enable_autoscaler` 기본값은 false다. true일 때 `autoscaler_ssh_public_key`에 ed25519 공개키 형식이 필요하다. 실제 키 쌍 일치와 SSH 접속은 Terraform 문자열 검사만으로 확인되지 않는다. 개인키 입력은 없다.
