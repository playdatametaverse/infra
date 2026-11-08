# ansible/roles/firewall/templates/infra-fw.nft.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/firewall/templates/infra-fw.nft.j2) · [AWS 목록](../../../../../README.md)

inet infra_fw input chain의 기본 drop, established·loopback·DHCP·IPv6 ND, SSH 22와 역할별 허용 규칙을 생성한다. CNI·WireGuard forwarding 정책은 없다.

[원본 파일](https://github.com/encore-ai-campus/mlo-01-p3-team2/blob/82760620ae9c29a55f69aef3fd75f4fd9f4ba059/platform/roles/firewall/templates/infra-fw.nft.j2)을 내용 수정 없이 가져왔다. 커밋·해시는 import-manifest.json에 기록했다.

검증 범위와 실행 전 제약은 AWS 목록의 검증 기록 및 해당 하위 README를 따른다.
