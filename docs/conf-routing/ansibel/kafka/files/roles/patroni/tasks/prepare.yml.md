# roles/patroni/tasks/prepare.yml

Patroni 설정 준비의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/patroni/tasks/prepare.yml`
- [소스 파일](../../../../../../../../srcs/ansible/roles/patroni/tasks/prepare.yml) · [묶음 README](../../../../README.md)

## 역할

환경 입력을 manifest·etcd 접속 목록·pg_hba·Patroni 전체 설정 fact로 변환한다.

## 입력·기본값

PostgreSQL 패키지 역할의 경로·버전, 환경별 수신/광고 값, 별도 etcd 그룹, 비밀번호와 CIDR.

## 처리와 연결

후속 play에서도 필요한 DB 경로·버전·사용자·포트·관리자 비밀번호를 fact로 보존한다. PostgreSQL·Patroni의 해석된 광고 주소와 포트, Patroni의 실제 수신 포트도 보존해 다른 그룹의 HAProxy가 hostvars에서 같은 값을 읽도록 한다. `postgresql_local_host`와 `patroni_local_host`는 전체 수신인 0.0.0.0이면 127.0.0.1, 특정 수신 주소이면 그 주소다. 로컬 SQL 주소는 pg_hba 규칙에, Patroni 로컬 주소·실제 포트는 `patroni_local_api`에 반영한다.

인벤토리의 노드 이름을 검증하고 먼저 실행한 etcd prepare의 광고 주소를 공통 `patroni_etcd_endpoints`로 모은다. 실제 접속용 `patroni_etcd_query_endpoints`는 같은 인벤토리 호스트의 etcd만 로컬 주소·수신 포트로 바꾼다. 별도 etcd 그룹의 호스트에는 광고 주소를 사용한다. DCS 사전 조회는 같은 호스트에 etcd가 있으면 로컬 endpoint, 없으면 첫 접속 endpoint를 사용한다.

복제·rewind·승인 클라이언트용 SCRAM 규칙을 만든 뒤 REST·etcd3·bootstrap·PostgreSQL·watchdog 설정을 구성한다. `etcd3.hosts`에는 실제 접속 목록을 넣고 `use_proxies: true`로 자동 토폴로지 검색이 로컬 경로를 광고 주소로 바꾸지 않도록 한다. PostgreSQL·Patroni의 connect_address와 기존 manifest는 광고값을 유지한다.

세 노드의 scope·namespace·공통 etcd 광고 목록·hosts 이외의 etcd3 정책·DCS 정책·인증·버전을 대조한다. 노드별 실제 접속 목록의 차이는 공통 클러스터 불일치로 처리하지 않는다.

## 확인할 조건

파일을 쓰지 않는다. 비밀값을 포함한 fact·설정 구성·공통 정책 대조는 no_log다. PostgreSQL/Patroni는 같은 노드이지만 etcd 주소는 별도 그룹에서 받는다. 같은 장비의 서비스 그룹은 같은 인벤토리 호스트 이름을 사용해야 로컬 경로로 선택된다. [Patroni etcd 설정](https://patroni.readthedocs.io/en/latest/yaml_configuration.html#etcd).

## 현재 홈서버 반영 (2026-11-08)

`patroni_extra_pg_hba`를 기본 HBA 앞에 붙인다. 슬롯 동기화가 활성화되면 PostgreSQL 설정에 `callbacks.on_role_change: /usr/local/bin/pg-slotsync`와 `before_stop: /usr/local/bin/pg-slotsync --drain-logical`을 추가한다. 동적 설정은 병합한 환경값으로 비교한다.
