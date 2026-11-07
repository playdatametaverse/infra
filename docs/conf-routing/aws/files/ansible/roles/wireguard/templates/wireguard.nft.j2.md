# ansible/roles/wireguard/templates/wireguard.nft.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/templates/wireguard.nft.j2) · [AWS 목록](../../../../../README.md)

metaverse_wg 테이블만 원자적으로 교체한다. UDP 51825의 출발지를 제한하고 인터페이스로 들어오는 응답·ICMP 외 호스트 접근을 차단한다. 배스천에서 워커→Kafka의 명시한 TCP 포트·ICMP만 전달하고 터널의 나머지 forwarding은 차단한다. 다른 테이블과 기본 경로, SSH는 관리하지 않는다.

[검증 범위](../../../../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
