# roles/kafka/tasks/verify.yml

Kafka 버전과 외부 API 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/verify.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/verify.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

Kafka 버전과 외부 API 검증.

## 입력·기본값

health.yml, 기대 Kafka 버전, 광고된 브로커 주소 3개, kafka_verify_messages.

## 처리와 연결

quorum·복제 검사 → 버전 확인 → 각 bootstrap 주소에서 전체 브로커 API 응답 확인 → 선택적 smoke.

## 확인할 조건

CLI 종료 코드뿐 아니라 ERROR 출력과 브로커 ID 목록도 확인한다. 기본값에서는 업무 토픽을 만들지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
