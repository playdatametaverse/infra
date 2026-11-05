# playbooks/verify-postgresql.yml

PostgreSQL 공통 조회 검증의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/playbooks/verify-postgresql.yml`
- [소스 파일](../../../../../../srcs/ansible/playbooks/verify-postgresql.yml) · [묶음 README](../../README.md)

## 역할

독립 진입점에서도 필요한 준비를 포함해 클러스터 상태를 읽는다.

## 입력·기본값

전체 환경 인벤토리, DB 비밀번호, 동작 중인 etcd·Patroni·PostgreSQL·HAProxy.

## 처리와 연결

사전 검사 → etcd 상태 → 각 PostgreSQL SQL 역할·동기 커밋·연결 한도와 복제 정책 → Primary의 streaming Standby2대·동기/quorum 대상 수 → 같은 system identifier와 Primary1개 → HAProxy 상태 → 각 프록시의 rw/ro SQL pg_is_in_recovery 검사.

프록시 SQL 검사는 대상 HAProxy와 인벤토리 이름이 다른 PostgreSQL 호스트를 정렬 후 첫 항목으로 선택해 `delegate_to`한다. 대상 주소·포트는 프록시의 광고값을 유지하며, psql 바이너리·관리자 계정·비밀번호는 선택된 PostgreSQL 호스트의 hostvars에서 읽는다. 동일 장비를 Windows 광고 주소로 되돌아오는 경로 대신 다른 노드에서 외부 접속을 검사한다. 기존 run_once·rw/ro 반복·재시도·no_log는 유지한다.

## 확인할 조건

테이블·토픽을 만들거나 데이터 쓰기·설치·재시작을 하지 않는다. HAProxy 경유 SQL은 프록시 출발지가 pg_hba 허용 범위에 들어 있어야 한다. 외부 경로 검사를 로컬 검사로 대체하지 않으며, HAProxy 서비스 자체의 내부 포트 검사는 역할의 verify가 수행한다.
