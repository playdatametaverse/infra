# ansible/verify-edge.yml

[소스](../../../../../srcs/aws/ansible/verify-edge.yml) · [AWS 목록](../../README.md)

Nginx·배스천의 WireGuard와 전용 nft 서비스, 배스천 Nginx 상태를 확인한다. 워커는 wg-data 부재와 배스천 사설 중계 포트 3개의 TCP 연결을 검사한다. kafka_verify_home=true일 때 배스천에서 홈서버 TCP 9094도 확인한다. 기본 TCP handshake 검사는 Kafka 소비 성공을 보장하지 않는다. 웹 Nginx 구문·healthz·접근 제한 검사도 유지한다.

[검증 범위](../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
