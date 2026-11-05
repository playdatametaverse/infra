# home-server/inventory/group_vars/kafka.yml

홈서버 Kafka 환경값의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/inventory/group_vars/kafka.yml`
- [소스 파일](../../../../../../../../srcs/ansible/home-server/inventory/group_vars/kafka.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

홈서버 Kafka 환경값.

## 입력·기본값

WSL bind 0.0.0.0:9092·9093, Windows 광고 ansible_host:9097·9098, PLAINTEXT, kafka_heap_mb=1024(노드당 1 GiB), Linux 저장 경로.

## 처리와 연결

Kafka 역할의 환경 독립 기본값을 홈서버 NAT 포트 기준으로 덮어쓴다.

## 확인할 조건

kafka_heap_mb=1024는 Kafka 4.3.1 실행 스크립트의 기본 힙과 같은 값이며, 서비스 템플릿에서 -Xms1024m·-Xmx1024m으로 사용한다. 다른 환경에 대한 공통 역할의 기본값은 변경하지 않았다. 포트 프록시 자체는 여기서 생성하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
