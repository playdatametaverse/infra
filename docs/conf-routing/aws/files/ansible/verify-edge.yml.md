# ansible/verify-edge.yml

[소스](../../../../../srcs/aws/ansible/verify-edge.yml) · [AWS 목록](../../README.md)

서비스별 is-enabled·is-active, WireGuard 공개키·전용 nft 테이블·워커→배스천 ping, Nginx 구문·로컬 상태·접근 제한을 확인한다. 키 생성이나 설정 변경은 하지 않으며 실제 SSH 접속이 필요하다.

[검증 범위](../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
