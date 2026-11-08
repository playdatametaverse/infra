# PostgreSQL Ansible 구현·검증 기록

확인일: 2026-11-05. 기준 브랜치 `infra;#1`, HEAD `d72b0c10b4a63061c33d8521eeccf1c5a9eb52e3`.

사용자가 요청한 PostgreSQL·Patroni·etcd·HAProxy 구성이다. 홈서버·AWS의 실행 파일과 환경 변수를 분리하고 공통 역할을 재사용한다. 초기 구현 검증은 실제 홈서버나 EC2 배포 기록이 아니며, 이후 홈서버에서 확인한 내용은 아래 후속 관측에 구분한다. 작업 시작 전에 스테이징되어 있던 Kafka·문서·Windows portproxy 변경은 보존했다. 이번 작업은 portproxy 소스를 바꾸지 않았다.

## 구현 기준

| 항목 | 근거와 적용 |
| --- | --- |
| 원자료 | `docs/ansinle/ansible.md`, `requirements.txt`, `send.zip` |
| 버전 | PostgreSQL 18.6, Patroni 4.1.5, Python 3.13.18, etcd 3.7.3. HAProxy 3.2 LTS의 3.2.26 |
| Python | 원자료 requirements를 바이트 그대로 보존. Miniforge 26.9.4-0·mamba 전용 환경에 설치 |
| 복제 | 사용자 확인한 quorum·strict=false, 공식 기본값인 동기 대상 1대·synchronous_commit=on |
| 인증 | TLS 없이 DB 비밀번호 인증. 원자료처럼 Patroni·etcd 별도 비밀번호 인증 없음 |
| 메모리 | PostgreSQL 시작값 shared_buffers 128MB, work_mem 4MB, maintenance_work_mem 64MB, max_connections 100. 장비 용량·트래픽을 계산한 튜닝값이 아님 |
| HAProxy | Primary·Replica 상태 검사와 접속 분기. connect 10s, client/server 1m는 공식 예제 시작값. 통계 화면·7일 타임아웃·추가 연결 튜닝 없음 |
| CDC | WAL·기본 물리 복제 준비. Connect, 논리 슬롯·publication·별도 슬롯 동기화 서비스는 생성하지 않음 |

복제 정책의 주석과 실제 생성 설정을 구분했다. 원자료 설정 생성부에 빠져 있던 synchronous 설정은 사용자 확인값을 명시한다. 비밀번호·실제 허용 출발지는 공통 기본값을 만들지 않았고 배포 입력으로 남겼다.

기본값 근거: [Patroni 동적 설정](https://patroni.readthedocs.io/en/latest/dynamic_configuration.html), [PostgreSQL 메모리 설정](https://www.postgresql.org/docs/18/runtime-config-resource.html), [PostgreSQL WAL 설정](https://www.postgresql.org/docs/18/runtime-config-wal.html), [HAProxy 공식 구성 예제](https://www.haproxy.com/blog/the-four-essential-sections-of-an-haproxy-configuration).

## 배포 파일과 검사 범위

- 홈서버: `srcs/ansible/home-server/postgresql.yml`.
- AWS: `srcs/ansible/aws/postgresql.yml`.
- 공통: `srcs/ansible/playbooks/`와 `roles/postgresql/`, `roles/patroni/`, `roles/etcd/`, `roles/haproxy/`.
- 설치 대상 Ubuntu 24.04 amd64·systemd. 로컬 검증 WSL은 Ubuntu 26.04이므로 대상 OS 설치 검증과 구분한다.
- 테스트는 `/tmp` 전용 경로의 바이너리·사용자 프로세스를 사용했다. 시스템 패키지를 설치하거나 systemd 서비스를 등록하지 않았다.

## 확인한 결과

| 검사 | 결과와 범위 |
| --- | --- |
| YAML·Ansible 문법 | 홈서버·AWS 구축, 상태 검증, 게임 TCP 검사와 통합 site 파일 확인 |
| 입력·템플릿 | 실제 서버 대신 분리된 PG·etcd·HAProxy 그룹으로 홈서버/AWS 포트와 인증·복제 설정 렌더링 확인 |
| 잘못된 입력 거부 | 누락 비밀번호·CIDR, 전체 대역, 잘못된 IPv4·포트·TTL·연결 수, /mnt 데이터, 중복 이름, 부분 대상 지정 거부 |
| 공통 설정 일치 | 노드별 다른 클러스터 이름·복제 비밀번호·동적 정책·etcd 토큰 거부 |
| PostgreSQL 패키지 | PGDG noble amd64 메타데이터와 18.6 패키지 확인, 기존 패키지/클러스터 상태 보호 검사. 실제 시스템 APT 설치는 미수행 |
| Patroni 런타임 | Python 3.13.18 및 원자료 전체 고정 의존성 실제 설치, Patroni 4.1.5·드라이버 import·pip check 통과 |
| 런타임 재실행 | installing 재개와 정상 재실행 확인. 정상·기존 DB 재실행 changed=0, 변조·버전 변경·미관리 prefix 거부 |
| etcd | 공식 파일 해시·실제 3멤버 기동·다른 수신/광고 포트 전달·식별자 보존·재실행 검사 |
| HAProxy | 공식 소스 해시·실제 빌드·설정 검사, 모의 백엔드 역할 변경·reload, 실제 DB 읽기/쓰기 분기 |
| 설정 반영 재개 | Patroni 설정 저장 뒤 중단, 서비스/API 실패 후 재개를 fixture로 검사. HUP 대기 기록 보존 확인 |
| PG 실통합 | 실제 PostgreSQL·Patroni 3노드와 etcd 3멤버·HAProxy를 사용해 Primary 1대·Standby 2대, 쓰기와 3노드 복제 확인 |
| DCS 재실행 | 동일 동적 설정과 상태 조회 changed=0. 실제 pg_controldata ID와 etcd initialize 일치 통과, 잘못된 ID 거부 |
| 실제 설정 변경 | max_connections 100→110은 Replica 먼저, 110→100은 Primary 먼저 재시작. 감소 WAL의 제어값 반영을 확인한 뒤 Replica 재시작. 모든 SQL값 일치·pending_restart=false·동일 system ID·scope·최종 verify 통과 |
| 장애 전환 | 임시 Primary의 Patroni 종료·PostgreSQL 중지 후 새 Primary 선출, HAProxy 새 쓰기, 이전 Primary의 Replica 복귀, 전후 데이터 대조 통과 |
| 파일 대응 | Ansible 소스 112개와 대응 문서 112개. 기존 라우팅 경로와 파일명 보존 |

장애 전환은 이번 단일 로컬 관측에서 약 22.1초였다. 실제 노트북·네트워크의 전환 시간 목표나 보장으로 사용하지 않는다. `strict=false`는 동기 대상이 없을 때 비동기 쓰기를 허용할 수 있으므로 무손실 보장으로 설명하지 않는다.

검증 중 공통 설정 검사 순서와 한도 감소 시 WAL 반영 경합을 수정했다. 최신 prepare는 실제 DCS 검사와 입력 계약 검사로 확인했고, 실제 3노드를 보존 상태로 재기동하여 증가·감소·동일 설정 재실행을 다시 통과했다. 설정 감소 직후 단순한 running 상태만으로 다음 노드를 재시작하지 않고, pg_controldata에서 감소 WAL 반영을 확인한다. 전체 원격 배포 완료로 표시하지 않았다.

## 로컬 검증 자료

아래 경로는 이번 세션의 WSL 임시 자료이며 저장소에 포함한 운영 경로가 아니다.

| 자료 | 임시 경로 |
| --- | --- |
| 패키지·경로 검사 | `/tmp/postgres-package-check-5ncf6iuq`, `/tmp/postgresql-path-contracts-rr886z4t` |
| Patroni 설치와 재실행 | `/tmp/patroni-ansible-check-606ww9wz` |
| etcd 역할 검사 | `/tmp/etcd-role-validation-bf6oga1j` |
| HAProxy 역할 검사 | `/tmp/haproxy-role-check-9qeg7rsa` |
| Patroni 반영 재개 fixture | `/tmp/patroni-reload-contracts-m_qccvi7` |
| 실제 3노드 통합 | `/tmp/postgres-stack-live-pg4cygum/live-results.json` |
| 잘못된 입력 거부 | `/tmp/postgres-negatives-u_csvs54` |
| 최종 문법·입력 계약 | `/tmp/postgres-final-contracts-_ea01o27` |

저장소의 반복 가능한 입력·템플릿 검사는 `tests/postgresql-inventory.yml`, `tests/postgresql-contracts.yml`이다. 실제 운영 배포는 실행 README의 필수 입력과 네트워크 준비 후 별도 수행해야 한다.

## 홈서버 복제 출발지 관측과 환경 입력 추가

사용자 승인 아래 각 WSL의 5432에 임시 TCP 수신을 두고 다른 두 노드에서 대상 Windows 5437로 접속하는 6방향 검사를 수행했다. 수신 노드별 관측 출발지는 `.201`의 `172.29.48.1`, `.202`의 `172.27.16.1`, `.203`의 `172.30.240.1`이었다. 각 주소의 /32만 `home-server/inventory/host_vars/` 아래 `home-node-201.yml`·`home-node-202.yml`·`home-node-203.yml`의 `postgresql_replication_cidrs`에 지정해 그룹의 빈 목록을 덮어쓴다. `postgresql_client_cidrs`는 빈 목록을 유지한다.

설정 추가 후 관리 PC에서 `ansible-inventory --list` 결과를 해석하여 세 노드의 개별 /32와 클라이언트 빈 목록을 확인했다. 비밀번호를 출력하거나 비밀값 파일을 참조하지 않았으며, `postgresql.yml`·`verify-postgresql.yml`의 문법 검사도 통과했다. 이 설정·문서 변경 단계에서는 서버 접속·서비스 배포를 수행하지 않았다. 앞선 TCP 관측은 PostgreSQL 인증·복제 또는 HAProxy 동작 검증을 의미하지 않는다. WSL 네트워크나 전달 경로가 바뀌면 출발지를 다시 관측해야 한다.

## 홈서버 etcd 기동 후 접속 경로 관측

사용자가 구축을 실행한 뒤 `etcd/tasks/start.yml`의 자기 Windows LAN `2384` 대기가 세 노드에서 시간 초과로 중단됐다. 이후 읽기 전용 조회에서 각 etcd 서비스는 active/running이었고, 내부 `127.0.0.1:2379`의 `endpoint status`는 세 노드가 같은 클러스터 ID와 `.202`의 같은 리더를 보고 있음을 확인했다.

세 노드 모두 내부 `2379·2380`과 다른 두 노드의 Windows `2384·2385`에는 TCP 연결이 성공했지만 자기 Windows 주소의 `2384·2385`만 시간 초과였다. 이는 etcd 프로세스의 미기동과 구분되는 조회 경로 문제다. 이 관측에서는 데이터·서비스·Windows 전달 설정을 변경하지 않았다. 수정 코드로 실제 홈서버에 재배포한 결과는 아직 포함하지 않는다.

## 내부 접속과 광고 주소 분리 수정·검증

같은 인벤토리 호스트의 서비스에는 내부 수신 주소·실제 포트를 사용하도록 etcd·Patroni·HAProxy 경로를 수정했다. 전체 수신은 127.0.0.1로 연결하고 특정 주소 수신이면 해당 주소를 사용한다. 다른 노드는 기존 광고 주소를 사용한다. etcd의 광고 membership·manifest와 PostgreSQL·Patroni의 connect_address는 보존한다.

Patroni의 etcd 접속 목록은 자기 멤버만 내부 주소를 쓰고 `use_proxies: true`로 자동 토폴로지 검색을 끈다. 공통 etcd 광고 목록·정책과 노드별 접속 경로는 별도로 검사한다. 자기 노드가 리더이면 로컬 관리 API를 사용하고, HAProxy의 외부 SQL 검사는 해당 프록시와 다른 PostgreSQL 노드에 위임한다.

| 검사 | 확인한 결과와 한계 |
| --- | --- |
| Ansible 문법 | 홈서버 postgresql·verify-postgresql·site와 AWS postgresql·verify-postgresql의 5개 진입점 통과. AWS는 예제 인벤토리를 명시했고 원격 작업은 실행하지 않음 |
| 환경·배치·수신 주소 계약 | `home/aws × split/colocated × 0.0.0.0/127.0.0.2`의 8조합에서 etcd 조회·광고 분리, Patroni 접속 목록·정책, HAProxy 자기/다른 노드 backend 렌더링 통과. 실제 서버 배포는 아님 |
| Patroni 리더 API 분기 | 원본 health 작업과 모의 HTTP 응답으로 자기/다른 리더 두 경우 통과. 인벤토리 별칭과 Patroni 이름이 달라도 리더 이름을 기준으로 분기함. 실제 장애 전환 시험은 아님 |
| HAProxy 외부 SQL 위임 | 원본 검사 작업과 psql 대역으로 8회 실행해 대상 프록시와 다른 PostgreSQL 노드 선택, 광고 주소·포트 유지, 선택 노드의 바이너리·계정·환경값 전달 확인. 실제 DB 인증·SQL 실행 시험은 아님 |
| 실제 임시 etcd 조회 | 관리 PC WSL의 etcd 3멤버와 TCP 전달기에서 광고 127.0.0.2의 별도 포트를 내부 127.0.0.1의 실제 포트로 전달. 수정 health 작업이 각 노드 ok=22·changed=0·failed=0으로 통과했고 자기 로컬·다른 멤버 광고 조회와 membership 광고 URL 검증, 전후 cluster/member ID 보존 확인 |
| Patroni 실제 etcd 클라이언트 | Patroni 4.1.5의 get_cluster 조회와 endpoint 캐시 갱신에서 use_proxies=true는 자기 로컬을 포함한 명시 목록 유지. false 대조에서는 전체 광고 목록으로 재검색됨을 확인. etcd 키 수는 0으로 유지했으며 실제 DB 기동 시험은 아님 |

이번 접속 경로 검증 자료는 `/tmp/pg-local-routing-contracts-wqj76pzl/results.json`, `/tmp/pg-local-routing-check-l84x4h3v/results.json`, `/tmp/etcd-query-health-wetbc5qx/results.json`에 있다. 임시 etcd 3개 프로세스와 TCP 전달기는 검증 후 종료했다. 운영 서버에 배포하거나 기존 클러스터 데이터를 삭제하지 않았다.

## 2026-11-05 당시 확인하지 않은 운영 범위

- 실제 `.201`·`.202`·`.203`의 PostgreSQL·Patroni·HAProxy 설치·systemd 기동, 수정 코드로 etcd 재실행, WSL 재부팅 및 AWS EC2 배포.
- 위 DB 포트 임시 TCP·etcd 관측을 제외한 나머지 Windows portproxy 경로와 실제 DB·HAProxy 연결, 보안 그룹·방화벽.
- 노트북 2대 장애·네트워크 분리·장시간 부하·디스크 부족·백업 복원.
- 게임 앱 인증·업무 테이블·CDC·Connect 연동. 게임 서버용 실행 파일은 TCP 접속 검사만 한다.
- DB 계정 회전, 운영 데이터·주소·경로 이전, 버전 업그레이드, 노드 증설.

문서와 입력 검사가 이런 운영 시험을 대신하지 않는다. [실행 안내](../../srcs/ansible/README.md) · [파일 지도](kafka-files.md) · [통합 라우팅](../conf-routing/ROUTING-README.md).

## 2026-11-08 실제 홈서버와 배포 코드 대조

기준 브랜치 `infra;#3`, HEAD `496148679a7f14ffee3524eb3b2e4bf326d41f3b`. 기존 AWS 변경과 원자료 삭제는 보존했다. 기존 Windows SSH 연결을 통해 WSL의 서비스·선별한 설정·SQL 카탈로그를 읽었다. 비밀번호·개인키는 복사하지 않았다. 이번 수정본을 운영 서버에 실행하지 않았다.

| 실제 관측 | 배포 코드 반영 |
| --- | --- |
| .201/.202/.203 PostgreSQL 18.6, Patroni 4.1.5, HAProxy 3.2.26. .202 Primary, 나머지 streaming·quorum, lag 0, 같은 system identifier | 버전·기존 클러스터 주소 유지. 현재 Primary를 고정하지 않음 |
| sync_replication_slots=on, ads/metaverse ignore_slots 항목 | 홈서버 동적 설정 override로 반영. 공통/AWS 기본값 유지 |
| loopback replicator와 samenet SCRAM HBA가 기존 규칙 앞에 있음 | 홈서버 추가 HBA 입력으로 반영. 사용자 비밀번호 인증 유지 |
| pg-slotsync 서비스와 역할 변경 callback, 종료 전 drain hook | 실제 Bash 파일을 그대로 가져와 wrapper·환경 파일·unit 배포 연결. Unix socket peer 인증을 사용하므로 비밀번호 복사 불필요 |
| Primary의 streaming 물리 슬롯만 synchronized_standby_slots에 포함 | 2초 주기 조회·변경 시 ALTER SYSTEM/reload. 허용 목록의 오래된 failover 논리 슬롯 정리와 논리 walsender 종료 동작 유지 |
| HAProxy loopback 5000/5001, 통계 7000, SQL timeout 7d, TCP keepalive, 실패 시 기존 연결 종료 | 홈서버 프로필에 반영. 내부 SQL 검사도 같은 DB 노드에서 실행. 게임 서버 검사에는 외부 경로 필요 오류 추가 |
| postgres DB와 postgres/replicator 역할만 존재, publication·논리 슬롯 없음 | ads/metaverse DB·논리 슬롯을 생성한 것처럼 표시하지 않음. 앱 스키마·CDC 구축은 별도 |

helper SHA256은 `70195e14a8fa21dc4d0d1fdd3fe84fde44bf4d3b05dd0aac3d10ae11ae8531da`로 실제 .202 파일과 일치한다. `STALE_SLOT_ALLOW`는 ads_outbox_slot·ads_e2e_slot·metaverse_outbox_slot이다. Standby의 logical/failover/not-synced/inactive 슬롯만 정리하며, 종료 훅은 Primary의 해당 논리 슬롯 walsender만 대상으로 한다. 이 동작이 실행될 수 있으므로 단순 상태 조회 스크립트와 구분한다. 비활성화 변수는 기존 서비스의 자동 삭제 기능이 아니다.

| 이번 로컬 검증 | 결과 |
| --- | --- |
| ansible-core 2.21.0 문법 검사 | 홈서버 postgresql·verify-postgresql·site·verify-game-postgresql-access와 AWS postgresql·verify-postgresql 6개 통과. 모의 inventory에서 Kafka/game 그룹 누락 경고는 해당 대상 미선택 때문 |
| 기존 기본 프로필·AWS 프로필 계약 | 각 7개 모의 호스트 실패 0. 홈서버 확장을 켜지 않은 기존 설정 유지 확인 |
| 홈서버 colocated 계약 | 실제 홈서버 변수, callback·HBA·DCS·HAProxy 렌더링 검사 통과. HAProxy 3.2.26 -c도 세 설정 모두 통과 |
| helper 구문·분기 | bash -n 통과. 가짜 curl/psql로 변경 없는 Primary, 변경된 Primary, Standby 제한 정리, 빈 허용 목록, 종료 훅, 잘못된 허용 이름의 6경우 통과 |
| 문서 대조 | 변경 소스의 파일별 문서·목록을 갱신. Bash 파일 LF 보존 규칙 포함 120개 소스에 120개 문서 대응 |

계약 검사 예시(WSL/Linux, srcs/ansible에서):

```bash
ANSIBLE_CONFIG=ansible.cfg ANSIBLE_ROLES_PATH="$PWD/roles" ansible-playbook \
  -i tests/postgresql-inventory.yml tests/postgresql-contracts.yml \
  -e contract_layout=colocated -e '{"contract_live_home":true}' \
  -e contract_haproxy_binary=/opt/haproxy-3.2.26/sbin/haproxy
```

운영 서버를 재배포·재시작하지 않았고, 장애 전환·백업 복원·앱 연결·CDC 데이터 전달은 시험하지 않았다. localhost HAProxy의 성공이 게임 서버에서의 접속 성공을 뜻하지 않는다. 기존 관리 기록 검사는 그대로 유지하며 기록 없는 운영 데이터를 자동 채택하거나 초기화하지 않는다.

## 2026-11-08 18:49 KST 재접속 대조

기준 HEAD `24da3c6`, 브랜치 `infra;#3`. Windows SSH → WSL root를 통해 `.201`·`.202`·`.203` 모두 직접 조회했다. 서비스 재시작·설정 쓰기·데이터 변경 없이 Patroni API, 선별한 설정 파일, PostgreSQL 카탈로그를 읽었다. 비밀번호는 수집하지 않았으며 인증값의 동일성은 비교 범위에서 제외했다.

| 항목 | 이번 관측 및 조치 |
| --- | --- |
| 실행 상태 | 세 노드의 Patroni·etcd·haproxy-postgresql·pg-slotsync 모두 active. .202 Primary, .201/.203 streaming·quorum, 조회 시 lag 0, system identifier 동일 |
| 실행 버전 | PostgreSQL 18.6, Patroni 4.1.5, etcd 3.7.3, HAProxy 3.2.26 |
| 최대 연결 수 불일치 | 기존 홈서버 코드는 공통 기본 100을 사용했지만 실제 DCS·세 노드 pg_settings는 200, pending_restart=false. 홈서버 group_vars에 postgresql_max_connections=200을 명시했다. 공통/AWS 기본값은 유지 |
| Patroni 및 etcd | 실제 인벤토리로 로컬 렌더링한 DCS가 세 노드의 현재 /config와 일치. 인증을 제외한 PostgreSQL 설정·HBA·콜백·종료 훅, Patroni 이름·주소·etcd 접속 목록, etcd 설정 전체도 일치 |
| HAProxy | 주석·공백과 defaults 블록 내 독립 옵션의 순서 차이를 제외하면 세 노드 모두 렌더링과 일치. loopback 수신, backend 주소·포트, 7d timeout·keepalive·장애 판정 설정 유지 |
| 슬롯 동기화 | 세 노드 서비스 unit의 유효 설정과 helper SHA256이 저장소와 일치. Primary의 synchronized_standby_slots는 home_node_201,home_node_203이고 Standby는 빈 값. 역할에 따라 달라지는 이 값은 고정하지 않음 |
| 앱 DB | 이전 조회 이후 ads·metaverse DB가 추가되어 이번에는 postgres·ads·metaverse가 존재. 조회 시 논리 슬롯은 없고 물리 슬롯만 존재. 앱 DB·계정·테이블·publication 생성 및 데이터 복사는 이번 인프라 변경에 포함하지 않음 |
| 로컬 검증 | 홈서버 postgresql.yml 문법 검사 통과. 실제 홈서버 변수를 사용하는 colocated 계약 검사에서 pg-alpha/bravo/charlie 각각 ok=48, changed=0, failed=0. 실제 인벤토리의 세 노드 렌더링 대조도 통과 |

검증은 수정된 인벤토리의 로컬 렌더링과 실제 조회값 대조다. 운영 Ansible 재적용, 장애 전환, 부하 시험, 앱 SQL·CDC 전달 검증을 했다는 뜻은 아니다. 기존 bootstrap.dcs 파일에는 과거 100이 남아 있지만, 이미 생성된 클러스터의 현재 정책은 DCS에서 확인했다. 새 렌더링은 현재 정책인 200을 사용한다.
