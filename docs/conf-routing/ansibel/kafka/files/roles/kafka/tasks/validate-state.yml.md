# roles/kafka/tasks/validate-state.yml

보존된 초기 기록과 메타데이터 대조의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/kafka/tasks/validate-state.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/kafka/tasks/validate-state.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

보존된 초기 기록과 메타데이터 대조.

## 입력·기본값

kafka_cluster_manifest의 schema·cluster ID·voters, kafka_local_meta, kafka_local_initialized의 노드 완료 기록.

## 처리와 연결

구성원·directory ID의 유효성, 인벤토리 ID/주소/데이터 경로, 기존 cluster/node/directory ID를 검사한다. 보존된 노드 완료 기록도 예상 cluster_id·node_id·directory_id·data_dir와 일치해야 한다.

## 확인할 조건

노드 ID·컨트롤러 주소 변경과 기존 정적 클러스터 자동 편입을 처리하지 않는다.

이 문서는 현재 파일의 동작을 설명하며 실제 서버 배포·장애 시험의 완료를 뜻하지 않는다.
