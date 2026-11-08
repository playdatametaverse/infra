# ansible/edge.yml

[소스](../../../../../srcs/aws/ansible/edge.yml) · [AWS 목록](../../README.md)

전체 Nginx·배스천·워커 3대 선택과 check 모드 금지를 변경 전에 검사한다. 워커의 이전 프로젝트 터널 정리 → Nginx·배스천 키 준비/터널 → 배스천 nginx_kafka → 웹 nginx_edge 순서다. 워커에 WireGuard를 설치하지 않으며 컨트롤 노드·홈서버·Kubernetes 설치는 호출하지 않는다.

[검증 범위](../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
