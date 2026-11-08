# roles/patroni/tasks/dynamic.yml

Patroni 운영 설정 적용의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/dynamic.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/dynamic.yml) · [묶음 README](../../../../README.md)

## 역할

초기화 이후 DCS 설정에도 관리 대상 변경을 반영한다.

## 입력·기본값

현재 leader API, patroni_dynamic_config, 각 노드의 실제 SQL 접속 주소·포트·관리자 인증.

## 처리와 연결

/config를 읽고 각 DB의 실제 max_connections·max_prepared_transactions·max_locks_per_transaction·max_wal_senders·max_worker_processes를 SQL로 조회한다. 원하는 관리 대상 한도와 모든 노드의 현재 값을 비교해 증가·감소를 분류한다.

증가와 감소가 함께 있으면 DCS PATCH 전에 중단한다. 감소가 있으면 patroni_primary_first=true, 그 외에는 false를 보존한다. 원하는 값을 recursive combine한 결과가 현재 DCS와 다를 때만 PATCH한다.

## 확인할 조건

bootstrap.dcs는 최초 전용이므로 운영 변경을 파일 작성만으로 끝내지 않는다. 중단 후 재실행도 저장된 DCS 값만 보지 않고 실제 SQL 한도로 재시작 순서를 계산한다. 재시작은 뒤의 apply 단계가 처리하며, 순서가 충돌하는 한도 증감은 두 번의 별도 적용으로 나눈다.
