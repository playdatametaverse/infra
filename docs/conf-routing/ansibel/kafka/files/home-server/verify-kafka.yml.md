# home-server/verify-kafka.yml

설치 없이 Kafka를 검증하는 진입점의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/home-server/verify-kafka.yml`
- [소스 파일](../../../../../../srcs/ansible/home-server/verify-kafka.yml) · [묶음 README](../../README.md) · [파일 지도](../../../../../ansinle/kafka-files.md)

## 역할

설치 없이 Kafka를 검증하는 진입점.

## 입력·기본값

기존 Java·Kafka, 3노드 전체, 인벤토리와 보존된 초기 구성 기록.

## 처리와 연결

접속 전 validate·팩트 조회 → 준비를 포함한 Java verify → Kafka prepare-runtime → inspect → Kafka verify 순서다. 접속 전에 마친 Kafka 입력 검사를 prepare-runtime에서 반복하지 않는다.

## 확인할 조건

기본은 상태 조회다. kafka_verify_messages=true를 주면 임시 토픽을 변경하는 송수신 검사가 추가된다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
