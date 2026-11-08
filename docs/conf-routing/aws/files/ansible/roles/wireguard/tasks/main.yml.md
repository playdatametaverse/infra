# ansible/roles/wireguard/tasks/main.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/tasks/main.yml) · [AWS 목록](../../../../../README.md)

Nginx·배스천 2대의 공개키 준비와 피어 신원을 검사한다. 전용 nft·systemd 의존성·WireGuard 설정을 배치하고 서비스 자동 시작·실행 공개키를 확인한다. 이전 프로젝트 IP forwarding sysctl 파일은 제거하지만 커널 값을 0으로 바꾸지 않는다. 워커 키·배스천 ping·IP forwarding 활성화는 수행하지 않는다. 개인키 포함 템플릿은 no_log와 diff=false로 보호한다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
