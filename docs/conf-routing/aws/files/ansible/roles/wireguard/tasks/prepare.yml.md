# ansible/roles/wireguard/tasks/prepare.yml

[소스](../../../../../../../../srcs/aws/ansible/roles/wireguard/tasks/prepare.yml) · [AWS 목록](../../../../../README.md)

Nginx·배스천에만 주소·인터페이스·피어 입력을 검사하고 기존 pkg 역할로 도구를 설치한다. 키 파일이 없을 때만 생성하며 0700 디렉터리·0600 키를 유지한다. 개인키는 no_log로 메모리에서 읽고 공개키를 호스트 fact로 공유한다. 워커 Pod CIDR이나 워커 WireGuard 키는 요구하지 않는다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
