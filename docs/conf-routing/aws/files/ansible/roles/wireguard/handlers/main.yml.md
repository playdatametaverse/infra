# ansible/roles/wireguard/handlers/main.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/handlers/main.yml) · [AWS 목록](../../../../../README.md)

metaverse-wireguard-firewall 서비스를 reload하고 변경된 wg-quick 인터페이스를 restart한다. 핸들러 선언 순서대로 방화벽을 먼저 반영한다. 설정이 바뀌면 터널이 잠시 끊길 수 있다.

[검증 범위](../../../../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
