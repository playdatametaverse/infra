# roles/patroni/tasks/apply.yml

PostgreSQL 재시작 필요 설정 적용의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/apply.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/apply.yml) · [묶음 README](../../../../README.md)

## 역할

현재 역할과 pending_restart가 맞는 노드만 순차 재시작한다.

## 입력·기본값

serial1 play, patroni_restart_role replica 또는 primary, patroni_primary_first, 감소한 한도 목록과 목표 DCS 값, PostgreSQL 데이터·바이너리 경로, health 재시도 횟수와 간격.

## 처리와 연결

`patroni_local_api`의 /patroni를 읽고 대상이면 전체 health 확인 → 필요한 WAL 반영 대기 → 같은 로컬 API에 role/restart_pending 조건을 포함한 /restart POST → 복구 health를 확인한다. 다른 노드에 알리는 광고 API 주소는 변경하지 않는다.

공유 메모리 한도 감소로 Primary를 먼저 처리한 경우, 각 Standby 재시작 전에 pg_controldata에서 감소 대상 한도가 목표값 이하로 바뀌었는지 확인한다. max_prepared_transactions와 max_locks_per_transaction은 제어 정보의 max_prepared_xacts·max_locks_per_xact 이름으로 대조한다. 조건이 충족될 때까지 health 재시도 설정으로 대기하며 초과하면 해당 Standby를 재시작하지 않고 중단한다.

## 확인할 조건

상위 playbook이 dynamic에서 계산한 순서로 호출한다. 기본은 Standby 다음 Primary이고 공유 메모리 한도 감소는 Primary 다음 Standby다. Primary가 running이라는 사실만으로 감소 WAL이 Standby에 재생됐다고 판단하지 않는다. 계획 switchover를 수행하는 파일이 아니며 재시작 중 연결 단절이 가능하다.
