# roles/haproxy/templates/haproxy.cfg.j2

PostgreSQL TCP 라우팅 템플릿의 파일별 라우팅 문서다.

- 대응 소스: `srcs/ansible/roles/haproxy/templates/haproxy.cfg.j2`
- [소스 파일](../../../../../../../../srcs/ansible/roles/haproxy/templates/haproxy.cfg.j2) · [묶음 README](../../../../README.md)

## 역할

Primary 쓰기와 Replica 읽기 접속을 각각 다른 frontend에 제공한다.

## 입력·기본값

HAProxy 수신 주소·5000/5001 포트·시간값, PostgreSQL 그룹의 로컬·광고 주소와 수신·광고 포트, Patroni 로컬·광고 주소와 포트.

## 처리와 연결

쓰기 backend는 Patroni /primary, 읽기 backend는 /replica에서 HTTP 200을 반환하는 노드만 사용한다. SQL 데이터 포트와 HTTP 상태 검사 포트·주소를 분리한다. 같은 인벤토리 호스트의 DB에는 `postgresql_local_host:postgresql_port`, 상태 검사에는 `patroni_local_host:patroni_port`를 사용한다. 다른 호스트는 기존 광고 주소·포트를 사용하므로 별도 HAProxy 노드에서는 모든 DB가 외부 경로가 된다. 기본 프로필은 init-state fully-down을 유지한다. 홈서버 CDC 프로필은 실제 설정처럼 init-state down, fastinter 500ms, on-marked-down shutdown-sessions를 사용한다.

## 확인할 조건

홈서버의 같은 노드는 PostgreSQL 5432·Patroni 8008, 다른 노드는 광고 포트 5437·8013을 사용한다. AWS도 같은 계산을 쓰되 실제 수신 포트가 환경값 5437·8013이다. 같은 장비 여부는 인벤토리 호스트 이름으로 구분하므로 하나의 장비에 서비스 그룹을 겹쳐 배정할 때 같은 이름을 사용한다. 기본 프로필은 기존 연결을 강제로 종료하지 않는다. 홈서버 CDC 프로필은 역할 검사 실패 시 기존 연결을 종료하며 SQL client/server timeout 7d, TCP keepalive idle 300s / interval 30s / count 3과 loopback 통계 7000을 추가한다. 쓰기·읽기 listen은 공통 반복문으로 생성하며 읽기만 roundrobin이다.

[Patroni 상태 검사](https://patroni.readthedocs.io/en/latest/rest_api.html) · [HAProxy 3.2 설정](https://docs.haproxy.org/3.2/configuration.html)
