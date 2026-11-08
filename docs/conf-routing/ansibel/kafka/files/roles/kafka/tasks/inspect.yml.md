# roles/kafka/tasks/inspect.yml

기존 데이터와 초기 기록 조사의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/inspect.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/inspect.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

기존 데이터와 초기 기록 조사.

## 입력·기본값

kafka_data_dir/meta.properties, kafka_bootstrap_manifest, 설정 디렉터리의 storage-initialized.json, 전체 그룹 상태.

## 처리와 연결

디렉터리·파일 검사 → 초기화 완료 기록이 있는 노드의 메타데이터 존재 확인 → 기존 meta.properties의 필수 키·형식 검사 → 초기 구성·노드 완료 기록 읽기 → 전체 초기 기록 일치 확인 → validate-state.yml → 서비스 상태 조회. 이번 service_facts 호출의 등록 결과에서 현재 실행 상태를 읽는다.

## 확인할 조건

초기 구성 JSON과 초기화 완료 JSON도 파일이 존재하면 형식을 검사한다. 빈 객체나 손상된 기록을 아직 생성하지 않은 상태로 취급하지 않는다.

읽기 실패를 빈 데이터로 바꾸지 않는다. 파일이 존재하지만 비어 있거나 version·cluster.id·node.id·directory.id가 손상된 메타데이터도 새 노드로 취급하지 않고 중단한다. 완료 기록이 있는데 메타데이터가 없으면 데이터 유실로 판단해 재포맷을 거부한다. 초기 기록 없는 기존 데이터·메타데이터 없는 비어 있지 않은 경로도 중단한다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
