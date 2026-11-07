# ansible/inventory/group_vars/all/edge.yml

[소스](../../../../../../../../srcs/aws/ansible/inventory/group_vars/all/edge.yml) · [AWS 목록](../../../../../README.md)

합의한 앱 10.200.0.0/24·Kafka 10.200.1.0/24 주소, UDP 51825, MTU 1380, 홈 피어 공개키 목록, Kafka 포트와 Nginx IP 제한·도메인·기능 스위치를 정의한다. 홈 피어는 빈 목록, TLS·프록시는 false가 기본이다. Pod CIDR은 예약 입력으로 빈 목록만 허용한다.

[검증 범위](../../../../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
