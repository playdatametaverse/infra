# ansible/roles/wireguard/templates/wg.conf.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/templates/wg.conf.j2) · [AWS 목록](../../../../../README.md)

각 EC2의 /32 주소·고정 포트·보존 키·MTU를 출력한다. 워커는 배스천 사설 endpoint와 hub/Kafka /32만 AllowedIPs로 사용한다. 배스천은 워커와 등록된 Kafka 피어, Nginx는 등록된 앱 피어만 받는다. 홈 피어 endpoint는 접속 시 학습하며 SaveConfig·기본 경로·DNS 설정은 넣지 않는다.

[검증 범위](../../../../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
