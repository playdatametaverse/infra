# roles/kafka/tasks/smoke.yml

선택적 임시 토픽 송수신 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/smoke.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/smoke.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

선택적 임시 토픽 송수신 검증.

## 입력·기본값

kafka_verify_messages=true, UUID 기반 임시 토픽과 검증용 메시지.

## 처리와 연결

기존 이름 충돌 확인 → 생성 → 복제·발행·소비 검사 → 직접 생성한 토픽 정리.

## 확인할 조건

읽기 전용 검증이 아니다. 업무 토픽이나 기존 동일 이름 토픽을 재사용·삭제하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
