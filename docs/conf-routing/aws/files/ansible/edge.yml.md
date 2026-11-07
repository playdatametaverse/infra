# ansible/edge.yml

[소스](../../../../../srcs/aws/ansible/edge.yml) · [AWS 목록](../../README.md)

AWS Nginx·배스천·워커 3대 전체를 대상으로 키 준비 → 터널·nft 설정 → Nginx 순서로 실행한다. Ubuntu 24.04와 전체 호스트 선택을 확인하고 --check를 거부한다. 컨트롤 노드·홈서버·Kubernetes에는 적용하지 않는다.

[검증 범위](../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
