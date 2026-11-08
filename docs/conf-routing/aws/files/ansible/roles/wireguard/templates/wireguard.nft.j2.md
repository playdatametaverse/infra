# ansible/roles/wireguard/templates/wireguard.nft.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/templates/wireguard.nft.j2) · [AWS 목록](../../../../../README.md)

metaverse_wg 테이블만 원자적으로 교체한다. 외부 UDP 51825는 홈 공인 IP만 허용하며 터널 input은 응답·ICMP 외 차단한다. 터널 forwarding은 양방향 차단한다. 배스천 output은 Kafka 터널 IP 3대의 TCP 9094와 ICMP만 허용한다. Nginx TCP 중계가 만드는 로컬 연결에 적용하며 이전 워커 전달/SNAT 규칙은 없다. 다른 nft 테이블·SSH·기본 경로는 관리하지 않는다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
