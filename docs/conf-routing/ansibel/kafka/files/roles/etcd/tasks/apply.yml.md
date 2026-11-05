# roles/etcd/tasks/apply.yml

etcd 한 노드씩 설정 적용의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/etcd/tasks/apply.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/etcd/tasks/apply.yml) · [묶음 README](../../../../README.md) · [파일 지도](../../../../../../../ansinle/kafka-files.md)

## 역할

etcd 한 노드씩 설정 적용.

## 입력·기본값

serial 1인 play, prepare·inspect·configure 결과.

## 처리와 연결

재시작 필요 기록이 있는 노드만 전체 건강 검사 → 재시작 → 내부 클라이언트 포트 대기 → 전체 건강 검사 → 대기 기록 제거 순서로 처리한다. 포트 대기는 prepare의 `etcd_local_host`와 실제 `etcd_client_port`를 사용하며 광고 주소는 변경하지 않는다.

## 확인할 조건

한 번에 한 멤버만 처리한다. 복구 실패 시 대기 기록을 유지하며 다음 노드를 진행하지 않도록 상위 play가 any_errors_fatal을 사용한다.

이 문서는 현재 구현을 설명하며 실제 서버 배포 완료를 뜻하지 않는다.
