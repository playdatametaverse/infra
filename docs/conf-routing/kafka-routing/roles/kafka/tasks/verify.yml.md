# roles/kafka/tasks/verify.yml

Kafka 설치 후 동작 검사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/verify.yml`
- [원본 파일](../../../../../../srcs/ansible/roles/kafka/tasks/verify.yml) · [전체 파일 지도](../../../../kafka-files.md)

## 역할

서비스 상태, KRaft quorum, 임시 토픽의 복제와 메시지 송수신을 확인한다.

## 입력·기본값

`kafka_node_id`, 그룹 첫 노드, `kafka_home`, `ip`, broker 포트, CLI 환경과 `kafka_check_topic`을 사용한다. 설치 작업에서 계산한 값에 의존한다.

## 처리와 연결

모든 노드에서 서비스 active/enabled를 검사한다. 그룹 첫 노드에서 quorum leader·voter 수 확인 → 파티션 1·복제 수 3 토픽 생성 → ISR 수 확인 → acks=all로 메시지 발행 → 메시지 한 건 수신 → 토픽 삭제를 수행한다.

## 확인할 조건

읽기 전용 검사가 아니다. 업무 토픽과 이름이 겹치면 기존 토픽에 쓰거나 삭제할 수 있다. 실패 시 always 정리 블록이 없어 토픽이 남을 수 있다. `--tags verify`만 실행하면 내부 계산을 생략할 수 있어 독립 진입점으로 사용하지 않는다.

이 문서는 파일 내용을 기준으로 작성했다. 실제 설치·운영 성공 여부는 [검증 기록](../../../../kafka-validation.md)의 범위와 구분한다.

