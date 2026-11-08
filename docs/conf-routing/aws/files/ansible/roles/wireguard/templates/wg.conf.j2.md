# ansible/roles/wireguard/templates/wg.conf.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/templates/wg.conf.j2) · [AWS 목록](../../../../../README.md)

Nginx는 앱 피어 2개, 배스천은 Kafka 피어 3개만 출력한다. 각 피어 AllowedIPs는 해당 홈서버 터널 /32이며 홈서버가 연결을 시작하므로 AWS 설정에 Endpoint·PersistentKeepalive를 넣지 않는다. /32 인터페이스·고정 포트·MTU·보존 개인키를 사용하며 워커 피어·기본 경로·SaveConfig를 넣지 않는다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
