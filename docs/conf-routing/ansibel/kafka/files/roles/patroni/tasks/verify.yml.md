# roles/patroni/tasks/verify.yml

PostgreSQL SQL·정책 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/verify.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/verify.yml) · [묶음 README](../../../../README.md)

## 역할

Patroni 상태와 DB가 보고하는 역할·버전·설정을 대조한다.

## 입력·기본값

psql 경로, postgresql_local_host·DB 포트, 관리자 비밀번호, 기대 버전·연결 한도와 복제 정책.

## 처리와 연결

health 확인 후 pg_is_in_recovery·system identifier·버전·wal_level·ssl·synchronous_commit·max_connections와 streaming/quorum 복제 수를 SELECT한다. Primary에서는 streaming Standby2대와 필요한 sync/quorum 대상 수가 확인될 때까지 재시도한다.

실제 SQL의 동기 커밋 on·요청한 연결 한도, Patroni 역할, pending_restart 해소, DCS의 quorum·동기 수·strict·synchronous_commit을 대조한다.

## 확인할 조건

DB 쓰기와 재시작을 하지 않는다. SQL 비밀번호와 결과 처리는 no_log이며 system identifier 전체 일치는 공통 검증 playbook이 확인한다.

## 현재 홈서버 반영 (2026-11-08)

슬롯 동기화 활성화 시 `systemctl is-active pg-slotsync`와 DCS의 sync_replication_slots 활성화, 관리 대상 동적 설정 일치를 조회한다. 실제 논리 슬롯 생성이나 데이터 전달 성공을 증명하는 검사는 아니다.
