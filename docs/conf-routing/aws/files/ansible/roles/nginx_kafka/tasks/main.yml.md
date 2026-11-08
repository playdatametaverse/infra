# ansible/roles/nginx_kafka/tasks/main.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/nginx_kafka/tasks/main.yml) · [AWS 목록](../../../../../README.md)

배스천 사설 IP·등록된 Kafka 3피어·고유 포트·허용 CIDR·backend 9094를 검사한다. nginx와 libnginx-mod-stream을 기본 HTTP 사이트 자동 시작 없이 설치하고 후보/최종 설정을 nginx -t로 검사한다. 기존 nginx.conf는 변경 시 백업한다. wg-quick@wg-data 이후 자동 시작하고 사설 TCP listener를 확인한다. 홈서버 연결 자체는 필수로 검사하지 않는다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
