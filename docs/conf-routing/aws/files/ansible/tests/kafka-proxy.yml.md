# ansible/tests/kafka-proxy.yml

[소스](../../../../../../srcs/aws/ansible/tests/kafka-proxy.yml) · [AWS 목록](../../../README.md)

예제 인벤토리와 connection: local로 실행하는 렌더링 검사다. 공개 합성 개인키 fixture로 Nginx·배스천 WG 설정과 nft, 배스천 Nginx를 .local/kafka-proxy-check/rendered에 출력한다. 피어 개수·공개키·AllowedIPs·워커 피어 부재와 3포트 대응을 검사한다. 실제 AWS 접속·키 생성·서비스 적용은 하지 않는다.

[검증 범위](../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
