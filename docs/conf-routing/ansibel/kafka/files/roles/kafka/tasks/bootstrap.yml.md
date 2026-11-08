# roles/kafka/tasks/bootstrap.yml

동적 KRaft 최초 구성과 재실행의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/bootstrap.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/bootstrap.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

동적 KRaft 최초 구성과 재실행.

## 입력·기본값

기존 공통 manifest 또는 최초 생성 cluster ID·노드별 directory ID, 노드 완료 기록, Kafka CLI·server.properties·데이터 경로.

## 처리와 연결

필요 시 ID 생성 → 기록 검증 → 모든 노드에 manifest 보존 → 동일 --initial-controllers로 빈 노드만 포맷 → 메타데이터 재검증 → 각 노드의 storage-initialized.json에 cluster/node/directory ID와 데이터 경로 저장. 완료 기록을 보존한 뒤 후속 service.yml에서 서비스를 시작한다.

## 확인할 조건

포맷 전 전체 초기 기록 보존을 전제로 한다. 정상 메타데이터가 있고 완료 기록만 없다면 초기 포맷 중단의 재실행으로 보고 기록을 보완한다. 완료했던 노드의 메타데이터 유실은 inspect.yml에서 거부한다. 기존 데이터 삭제·--ignore-formatted·ID 재생성을 통한 복구를 수행하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
