# roles/kafka/defaults/main.yml

Kafka 공통 기본값과 검증 옵션의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/defaults/main.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/defaults/main.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka 공통 기본값과 검증 옵션.

## 입력·기본값

Kafka 4.3.1·Scala 2.13, 미러·SHA512, Linux 경로, PLAINTEXT, RF3·minISR2, 수신·광고 포트, CLI 제한·상태 재시도.

## 처리와 연결

홈서버 인벤토리가 환경별 주소·포트를 지정하고 역할의 각 단계가 값을 읽는다.

## 확인할 조건

kafka_heap_mb는 명시 입력한다. kafka_verify_messages 기본값 false이며 실제 자원 배정·보존 정책은 임의로 확정하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
