# ansible/roles/wireguard/tasks/main.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/tasks/main.yml) · [AWS 목록](../../../../../README.md)

모든 AWS 공개키 준비와 중복 없는 피어 신원을 검사한다. 배스천·워커 IP 전달을 켜고 전용 nft 규칙·systemd 의존성·WireGuard 설정을 배치한다. 변경 시 handler로 적용하고 자동 시작·실행 키·워커의 터널 ping을 확인한다. 설정 템플릿에는 no_log와 diff=false를 사용한다.

[검증 범위](../../../../../../../aws/edge-validation.md)는 로컬 검사이며 실제 AWS 적용·재부팅·홈서버 통신 완료를 의미하지 않는다.
