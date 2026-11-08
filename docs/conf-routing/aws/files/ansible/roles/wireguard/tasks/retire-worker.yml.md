# ansible/roles/wireguard/tasks/retire-worker.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/tasks/retire-worker.yml) · [AWS 목록](../../../../../README.md)

Ubuntu 24.04 워커 전체 실행에서 이전 wg-data.conf의 프로젝트 표시를 확인한 후 해당 터널을 중지·비활성화한다. 프로젝트 nft 테이블·서비스·설정·sysctl 파일만 제거하며 개인키·패키지·다른 방화벽·Kubernetes IP forwarding 값은 보존한다. 식별되지 않은 기존 터널 설정은 실패시키며 자동 삭제하지 않는다. 신규 EC2에서는 존재하지 않는 파일 제거가 변경을 만들지 않는다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
