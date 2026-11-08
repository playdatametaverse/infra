# 홈서버 Kafka·PostgreSQL 실행 안내

[상위 README](../README.md) · [파일 지도](../../../docs/ansinle/kafka-files.md)

홈서버용 실행 파일과 인벤토리다. Kafka 4.3.1 동적 KRaft 3노드와 PostgreSQL·Patroni·etcd·HAProxy를 각각 실행하거나 `site.yml`로 순서대로 구성한다. 공통 작업은 `../roles/`와 `../playbooks/`에서 불러온다. Kafka Connect·실제 데이터 연동과 이후 운영 서비스는 별도 작업이다.

## 대상과 필수 입력

[inventory/hosts.yml](inventory/hosts.yml)에 Windows LAN 주소와 서비스별 그룹을 기록한다.

| 그룹 | 호스트 | 주소 | Kafka node.id |
| --- | --- | --- | ---: |
| kafka | home-node-201 | 192.168.0.201 | 1 |
| kafka | home-node-202 | 192.168.0.202 | 2 |
| kafka | home-node-203 | 192.168.0.203 | 3 |
| game_servers | movement | 192.168.0.199 | 해당 없음 |
| game_servers | service | 192.168.0.200 | 해당 없음 |

`postgresql_stack` 아래 `postgresql`·`etcd`·`haproxy` 그룹에도 현재 `home-node-201`·`202`·`203`을 배정한다. 같은 장비를 재사용하는 환경 목록이며, 역할 내부에는 이 IP가 고정되어 있지 않다. 다른 배치에서는 각 그룹에 별도 서버를 지정할 수 있다. PostgreSQL과 그 프로세스를 관리하는 Patroni는 같은 노드에 설치한다.

노드 ID는 IP에서 계산하지 않는 명시 값이며, 기존 데이터가 생긴 뒤 임의로 바꾸면 안 된다. 다른 배치에는 해당 환경의 서버 목록을 전달하고 기존 데이터 이전·노드 교체는 별도 절차로 다룬다.

배포 전 아래 입력값과 준비 조건을 확인한다. SSH 계정 등 필수 입력이 없는 상태에서는 구축을 진행하지 않는다.

| 위치 | 입력·확인할 내용 |
| --- | --- |
| [group_vars/all.yml](inventory/group_vars/all.yml) | `ansible_user: CHANGE_ME`를 WSL Linux 계정으로 변경, SSH 키 경로 또는 대화형 SSH 인증 준비 |
| [group_vars/kafka.yml](inventory/group_vars/kafka.yml) | `kafka_heap_mb: 1024`: Kafka 기본 힙과 같은 노드당 1 GiB. 필요하면 노드별 또는 그룹별로 변경 |
| 동일 파일·호스트 변수 | WSL 수신 주소, Windows LAN 광고 주소·포트, 데이터·로그·설정 경로 |
| [group_vars/postgresql_stack.yml](inventory/group_vars/postgresql_stack.yml) | DB 구성의 수신/광고 주소·포트, 복제·클라이언트 CIDR의 공통 시작값 |
| [host_vars/home-node-201.yml](inventory/host_vars/home-node-201.yml) · [202](inventory/host_vars/home-node-202.yml) · [203](inventory/host_vars/home-node-203.yml) | 각 수신 노드에서 관측한 `postgresql_replication_cidrs`로 그룹의 빈 목록을 덮어씀 |
| [secrets.example.yml](inventory/secrets.example.yml) | 관리자·복제 계정의 서로 다른 실제 비밀번호를 별도 `secrets.local.yml`에 입력 |
| 대상 WSL | Ubuntu 24.04, systemd, Python 3, 관리자 권한, 패키지·Kafka 배포 파일 다운로드 접근 |
| 다른 브랜치의 Windows 설정 | SSH·Kafka·PostgreSQL 계열의 포트 전달 및 필요한 방화벽 규칙. 아래 표 참조 |

Kafka 데이터 경로는 WSL 내부 Linux 파일시스템을 사용한다. 기본은 `/var/lib/kafka/data`이며 `/mnt/` 경로는 거부한다. SSH 접속 대상은 Windows SSH가 아니라 Windows 포트 프록시 뒤의 WSL SSH다.

일반 인벤토리에 SSH 비밀번호를 기록하지 않는다. SSH 키 인증을 사용할 때도 sudo가 비밀번호를 요구하면 `--ask-become-pass`를 사용한다. SSH 비밀번호 인증이 필요하면 Ansible의 `--ask-pass`와 필요한 관리 PC 의존성을 별도로 준비한다.

DB 비밀번호는 예제의 `null`을 그대로 사용하지 않는다. 추적에서 제외한 `inventory/secrets.local.yml`에 `vault_postgresql_superuser_password`, `vault_postgresql_replication_password`를 입력하고 `-e @inventory/secrets.local.yml`로 전달한다. 이 파일을 Vault로 암호화했다면 실행 때 `--ask-vault-pass`도 사용한다. PostgreSQL은 TLS 없이 DB 비밀번호 인증을 사용하며 Patroni·etcd는 인증 없는 HTTP다.

| 서비스 | Windows LAN 수신 → WSL 내부 |
| --- | --- |
| SSH | 27 → 22 |
| Kafka 브로커 / 컨트롤러 | 9097 → 9092 / 9098 → 9093 |
| PostgreSQL / Patroni | 5437 → 5432 / 8013 → 8008 |
| etcd 클라이언트 / 멤버 간 | 2384 → 2379 / 2385 → 2380 |
| HAProxy 쓰기 / 읽기 / 통계 | 외부 전달 사용 안 함, WSL 127.0.0.1:5000 / 5001 / 7000 |

포트 프록시와 방화벽은 이 Ansible이 만들지 않는다. PostgreSQL의 허용 CIDR은 Windows LAN 주소를 추측해서 넣지 않고, 실제 전달 경로에서 수신 측 WSL이 관측한 출발지를 사용한다. 각 WSL의 5432에 임시 TCP 수신을 두고 다른 두 노드에서 Windows 5437로 접속하는 6방향 검사를 통해 다음 주소를 확인했다.

| 수신 노드 | 해당 host_vars의 복제 허용 출발지 |
| --- | --- |
| home-node-201 | `172.29.48.1/32` |
| home-node-202 | `172.27.16.1/32` |
| home-node-203 | `172.30.240.1/32` |

이 목록은 복제 계정의 물리 복제 연결과 관리 계정의 `postgres` DB 연결을 허용한다. HAProxy 경유 SQL 검증도 같은 관리 계정·DB를 사용하므로 DB가 보는 출발지가 위 주소와 같으면 이 규칙을 사용한다. `postgresql_client_cidrs: []`는 유지하며 앱 계정·다른 DB를 위한 추가 허용은 별도로 정한다. WSL 네트워크나 전달 경로가 바뀌면 출발지를 다시 관측해 해당 노드의 host_vars를 갱신해야 한다. 이번 TCP 관측은 PostgreSQL 설치·인증·복제 또는 HAProxy 동작의 완료 검증이 아니다.

같은 인벤토리 호스트 안의 etcd·Patroni·PostgreSQL에 접속할 때는 WSL 내부 주소와 수신 포트를 사용한다. 기본 전체 수신에서는 자기 etcd를 127.0.0.1:2379, 자기 Patroni를 127.0.0.1:8008, 같은 노드의 HAProxy가 사용하는 자기 DB를 127.0.0.1:5432로 연결한다. 다른 노드에는 기존 Windows LAN 광고 주소와 +5 포트를 사용한다. 홈서버 HAProxy 자체의 수신은 실제 환경대로 loopback 전용이며 게임 서버가 DB 노드의 5005/5006으로 직접 접속하는 경로는 제공하지 않는다.

etcd의 광고 멤버 목록과 기존 cluster.json은 바꾸지 않고 조회용 목록만 노드별로 구분한다. Patroni는 노드별 etcd 접속 목록에 `use_proxies: true`를 적용한다. 자기 노드가 PostgreSQL 리더이면 관리 API도 로컬 주소를 사용한다. loopback HAProxy의 읽기·쓰기 SQL 검사는 해당 프록시가 있는 DB 노드에 위임한다. 같은 장비의 서비스 그룹은 같은 인벤토리 호스트 이름에 배정한다.

## 실행 파일

| 파일 | 동작 |
| --- | --- |
| [kafka.yml](kafka.yml) | 입력 검사 → Java·Kafka 준비 → 동적 KRaft 초기 구성 또는 기존 기록 재사용 → 기동 → 순차 변경 적용 → 전체 검증 |
| [postgresql.yml](postgresql.yml) | PostgreSQL·Patroni·etcd·HAProxy 전체 구축과 검증 |
| [site.yml](site.yml) | Kafka 다음 PostgreSQL을 순서대로 구성 |
| [verify-kafka.yml](verify-kafka.yml) | 설치·설정 적용 없이 기존 Java·Kafka 상태 확인 |
| [verify-game-access.yml](verify-game-access.yml) | `.199`·`.200`에서 각 브로커의 Windows `9097` TCP 접속 검사 |
| [verify-postgresql.yml](verify-postgresql.yml) | etcd·Patroni·DB·HAProxy 상태와 프록시 경유 SQL 역할 조회 |
| [verify-game-postgresql-access.yml](verify-game-postgresql-access.yml) | 외부 프록시가 구성된 경우 TCP 검사. 현재 loopback 구성에서는 접속 시도 전에 경로 미구성으로 중단 |

구축은 접속 전 입력 검사 → Java 경로 준비 → Kafka 실행 변수 준비·기존 데이터 검사 → Java 설치 → Kafka 설치·설정·기동 순서다. 이미 마친 준비를 내부 작업에서 반복하지 않는다. 순차 재시작 뒤에는 서비스 시작 명령을 반복하지 않고 포트 응답·컨트롤러·복제 복구를 확인한다. 독립 검증 진입점은 필요한 Java 준비와 Kafka 입력 검사를 자체적으로 수행한다.

게임 서버 검사는 앱 설정·패키지를 바꾸지 않는다. TCP 연결 검사이며 Kafka 메시지 발행·소비, 앱 동작 또는 Cloudflare 요청 경로를 검증하는 것은 아니다.

PostgreSQL 구축은 전체 사전 검사 → etcd → PostgreSQL·Patroni 및 선택한 슬롯 동기화 서비스 기동 → 식별자 기록·동적 설정 → 필요한 DB 순차 재시작 → HAProxy → 조회 검증 순서다. 기존 DB·DCS 식별자를 보존한다. 홈서버 HAProxy는 Primary·Replica 분기와 loopback 통계 화면을 제공한다.

```bash
cd /mnt/c/database/srcs/ansible/home-server
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
# 파일과 변수 연결만 확인하며 서버를 변경하지 않는다.
ansible-inventory --graph
ansible-playbook kafka.yml --syntax-check

# 실제 입력값과 Windows 전달 경로를 준비한 후 운영자가 실행한다.
ansible-playbook kafka.yml --ask-become-pass

# 기존 Kafka 상태만 확인한다.
ansible-playbook verify-kafka.yml --ask-become-pass

# 명시적으로 선택한 경우에만 임시 토픽 송수신·삭제까지 검사한다.
ansible-playbook verify-kafka.yml --ask-become-pass -e '{"kafka_verify_messages": true}'

# 게임 앱 변경 없이 게임 서버에서 브로커 포트에 연결한다.
ansible-playbook verify-game-access.yml

# DB 비밀번호와 복제·클라이언트 허용 CIDR을 준비한 뒤 DB 전체를 구성한다.
ansible-playbook postgresql.yml -e @inventory/secrets.local.yml --ask-become-pass

# Kafka 다음 PostgreSQL을 한 명령으로 구성한다.
ansible-playbook site.yml -e @inventory/secrets.local.yml --ask-become-pass

# DB 구성 상태와 실제 SQL 역할을 조회한다.
ansible-playbook verify-postgresql.yml -e @inventory/secrets.local.yml --ask-become-pass

# 게임 앱 변경 없이 HAProxy 포트에 연결한다.
ansible-playbook verify-game-postgresql-access.yml
```

홈서버 실행 설정은 `inventory/hosts.yml`과 공통 `../roles`를 참조한다. 다른 서버 목록을 쓰려면 `-i`로 별도 인벤토리를 지정하고 같은 필수 변수 구조를 제공한다. [AWS 실행 안내](../aws/README.md)는 같은 PostgreSQL 구축 역할을 별도 인벤토리·클러스터 이름·직접 수신 포트로 호출한다.

## 재실행과 제한

2026-11-08 `.201`·`.202`·`.203`의 PostgreSQL 18.6 / Patroni 4.1.5 실행 설정을 조회해 홈서버 변수와 공통 역할을 맞췄다. 당시 Primary는 `.202`이고 나머지 두 노드는 streaming 상태였지만, Primary 주소는 코드에 고정하지 않는다. `sync_replication_slots=on`, 두 논리 슬롯의 `ignore_slots`, 관측한 추가 HBA 규칙을 홈서버 변수에 둔다.

`pg-slotsync` 서비스는 2초마다 Primary의 streaming 물리 슬롯 목록에 맞춰 `synchronized_standby_slots`를 갱신한다. Patroni 역할 변경 callback과 종료 전 `--drain-logical` hook도 배포한다. Standby에서는 허용 목록에 있는 비활성·미동기화 failover 논리 슬롯만 정리하고, 종료 전에는 해당 논리 슬롯의 walsender만 종료한다. 앱 데이터나 물리 슬롯을 삭제하는 도구가 아니다. 공통 기본값은 비활성화이며, 이미 설치된 서비스를 변수 변경만으로 제거하지는 않는다.

HAProxy는 현재 환경처럼 각 DB 노드의 `127.0.0.1:5000/5001`에서만 받고, 통계는 `127.0.0.1:7000`이다. SQL 연결 7일 timeout, TCP keepalive, 역할 검사 실패 시 기존 연결 종료를 반영한다. 게임 서버의 외부 접속은 별도 앱용 프록시나 접속 경로가 필요하므로 현재 변수로 `verify-game-postgresql-access.yml`을 실행하면 그 이유를 표시하고 중단한다.

실제 조회에서는 기본 `postgres` DB만 있었고 `ads`·`metaverse` DB, publication, 논리 슬롯은 없었다. `ignore_slots` 이름이 존재한다고 CDC가 완성된 것은 아니다. 이번 작업은 비밀번호를 복사하거나 서버를 재배포하지 않았으며, 상세 근거는 [검증 기록](../../../docs/ansinle/postgresql-validation.md)에 남긴다.

세 노드 전체를 함께 지정한다. 최초 구성은 cluster ID·노드별 directory ID를 보존한 `kraft-bootstrap.json`을 먼저 모든 노드에 저장하고, 비어 있는 노드만 포맷한다. 재실행 시 남아 있는 동일 기록과 `meta.properties`를 대조한다.

포맷된 메타데이터를 확인한 뒤 서비스 기동 전에 `storage-initialized.json`을 각 노드의 설정 디렉터리에 기록한다. cluster ID·node ID·directory ID·데이터 경로를 담으며 기본 경로는 `/etc/kafka/storage-initialized.json`이다. 이 완료 기록이 있는데 메타데이터가 없으면, 기존 노드의 데이터가 유실된 것으로 보고 자동 재포맷하지 않는다. 최초 포맷 직후 중단돼 완료 기록만 없는 경우에는 정상 메타데이터와 초기 구성 기록을 확인한 뒤 완료 기록을 보완한다.

기록 없는 기존 데이터, 서로 다른 기록, 변경된 node.id·컨트롤러 주소·데이터 경로, 메타데이터 없는 비어 있지 않은 경로는 자동 초기화하지 않고 중단한다. 파일은 있어도 내용이 비어 있거나 손상된 메타데이터 역시 중단한다. 기록 파일만 지우거나 데이터 경로를 바꾸는 방식으로 기존 클러스터를 재설치하지 않는다.

설정 적용은 `serial: 1`로 실행하며 재시작 필요 상태를 보존한다. 컨트롤러 상태와 브로커 복제가 정상으로 확인돼야 다음 노드를 처리한다. 순차 적용 도중 실패하면 원인을 확인한 뒤 같은 전체 실행을 재시도한다.

주소·수신 포트의 변경은 새 환경을 지정하는 입력과 운영 중인 클러스터 이전 절차를 구분한다. 기존 프로세스가 이전 포트로 동작하는 동안 새 포트로 검사하면 순차 적용이 중단될 수 있으므로, 운영 포트 이전은 이 구축 실행으로 자동 처리하지 않는다.

Kafka 구축의 부분 `--limit`와 `--check`는 지원하지 않는다. 서비스별 실행 파일을 선택하는 방식으로 범위를 나누며, 검증만 하려면 `verify-kafka.yml`을 사용한다. Kafka는 PLAINTEXT로 구성하고 TLS·SASL·ACL은 설정하지 않는다.

PostgreSQL 구축도 PostgreSQL 3대·etcd 3대·지정한 HAProxy 전체를 대상으로 하며 부분 `--limit`와 구축 `--check`를 지원하지 않는다. 원격 변경 없는 문법 검사는 `--syntax-check`, 기존 상태 조회는 `verify-postgresql.yml`을 사용한다. 관리 기록 없는 기존 데이터, 손상된 저장소, 변경된 클러스터 식별값은 자동 초기화하지 않는다. DB 비밀번호 변경·버전 업그레이드·주소나 경로 이전은 별도 절차다.

PostgreSQL 데이터 기본 경로는 `/var/lib/postgresql/18/patroni`다. `quorum`, 동기 노드 1, `strict: false`로 구성하며 동기 대상이 없으면 비동기 쓰기로 전환할 수 있다. DCS 설정은 현재 값과 비교해 반영한다. 재시작은 기본적으로 Standby부터 처리하고, `max_connections` 등 공유 메모리 한도 감소는 실제 SQL 값을 확인해 Primary부터 처리한다. 감소 시 Standby의 `pg_controldata`가 낮아진 한도의 WAL 반영을 보여 줄 때까지 기다린 뒤 재시작한다. 증가·감소가 동시에 있어 순서가 충돌하면 적용을 나누도록 중단한다. 이 과정은 무중단 보장이 아니다. 앱 DB 생성·사용자 권한·테이블·CDC 슬롯·게임 앱 연결값 변경은 포함하지 않는다.

조회 검증은 API뿐 아니라 SQL의 동기 커밋·연결 한도, Primary에서 streaming인 Standby 2대와 동기/quorum 대상 수까지 확인한다. `postgresql_bind_host`에 특정 IPv4를 지정하면 로컬 SQL 검사도 해당 주소로 연결한다. 게임 서버 검사는 이 SQL 검증과 별개인 TCP 접속 검사다.
