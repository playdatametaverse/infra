# ansible/roles/nginx_kafka/templates/nginx.conf.j2

[소스](../../../../../../../../srcs/aws/ansible/roles/nginx_kafka/templates/nginx.conf.j2) · [AWS 목록](../../../../../README.md)

HTTP 블록 없이 stream 모듈을 사용한다. 배스천 사설 IP의 19092/19093/19094를 각 Kafka 터널 IP:9094에 1:1 대응시키고 워커 CIDR 외에는 거부한다. proxy_bind=10.200.1.1로 홈서버가 보는 출발지를 고정하며 브로커 간 재시도/부하 분산은 끈다. Kafka 연결 timeout은 1h, 연결 수립 timeout은 5s다. 웹 Nginx EC2 설정과 별개다.

[검증 범위](../../../../../../../aws/kafka-proxy-validation.md)는 로컬 검사이며 실제 AWS·홈서버 적용 및 Kafka 소비 완료를 의미하지 않는다.
