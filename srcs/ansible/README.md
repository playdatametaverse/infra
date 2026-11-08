# Kafka·PostgreSQL 클러스터 Ansible

홈서버 Windows 10 + WSL2 Ubuntu 24.04에서 Kafka 4.3.1 동적 KRaft combined 3노드와 PostgreSQL·Patroni·etcd·HAProxy를 구성한다. PostgreSQL 구성은 AWS Ubuntu 24.04에서도 같은 공통 역할을 사용하며, 환경별 실행 파일과 인벤토리는 분리했다. 홈서버와 AWS는 독립된 PostgreSQL 클러스터다.

이 문서는 코드의 동작과 실행 조건을 설명한다. 2026-11-08 실제 `.201`·`.202`·`.203`을 읽기 전용으로 조회하고 홈서버 프로필을 대조했다. 기존 실행 환경 관측과 수정 코드의 재배포 검증은 구분한다.

## 실행 위치와 구성

- [home-server/README.md](home-server/README.md): 배포 전 입력값, 구축·독립 검증·게임 서버 접속 검사.
- [aws/README.md](aws/README.md): AWS PostgreSQL의 별도 인벤토리와 실행 안내.
- [home-server/kafka.yml](home-server/kafka.yml): Kafka 구축 → 한 노드씩 변경 적용 → 전체 검증.
- [home-server/postgresql.yml](home-server/postgresql.yml) · [aws/postgresql.yml](aws/postgresql.yml): 공통 PostgreSQL 구축 절차를 환경별로 호출한다.
- [home-server/site.yml](home-server/site.yml): Kafka 다음 PostgreSQL을 순서대로 구성하는 통합 진입점.
- [playbooks/](playbooks/): PostgreSQL 사전 검사·구축·조회 전용 검증을 환경 간 공유한다.
- [roles/postgresql/](roles/postgresql/) · [roles/patroni/](roles/patroni/) · [roles/etcd/](roles/etcd/) · [roles/haproxy/](roles/haproxy/): DB 패키지, 복제·리더 관리, 상태 저장, Primary·Replica 접속 분기를 각각 담당한다.
- [roles/kafka/](roles/kafka/): 입력 검사, 데이터 상태 검사, 설치, 설정, 동적 KRaft 초기 구성, 기동, 순차 적용과 검증.
- [roles/java/](roles/java/): Ubuntu OpenJDK 21 설치 및 독립 버전 검증. Java 역할에는 Amazon Linux 2023용 변수도 있지만 Kafka 진입점의 대상은 Ubuntu 24.04다.
- [roles/pkg/](roles/pkg/): 공통 패키지 설치 보조 작업.
- [kafka.yml](kafka.yml): 기존 경로에서 홈서버 Kafka 실행 파일을 호출하는 연결 파일.
- [파일 지도](../../docs/ansinle/kafka-files.md) · [파일별 라우팅](../../docs/conf-routing/ansibel/kafka/README.md).

홈서버 프로필은 실행 중이던 슬롯 동기화 서비스·Patroni 콜백·종료 훅과 loopback HAProxy 튜닝을 포함한다. Kafka Connect 설치·CDC 논리 슬롯 생성·실제 데이터 연동·Jenkins·Prometheus·Grafana·Spark는 별도다. PostgreSQL 설치는 Kafka 동시 배치에 의존하지 않는다. 기본 프로필은 etcd·HAProxy 분리 배치를 지원하며, 홈서버 CDC 프로필은 DB와 HAProxy가 같은 노드에 있다.

상위 실행 파일은 입력 검사와 기존 데이터 검사를 마친 뒤 내부 작업을 연결한다. Java의 `main`·`verify`와 Kafka의 `main`·`prepare`는 독립 호출에 필요한 준비를 유지한다. `java/tasks/install.yml`·`verify-runtime.yml`, `kafka/tasks/prepare-runtime.yml`·`provision.yml`은 해당 준비가 완료된 호출 경로에서 사용하는 내부 작업이며, 별도 설치 전용 실행 기능으로 공개한 파일이 아니다.

## 주소·포트와 보안

홈서버 역할의 배치는 인벤토리에 있다. 공통 역할은 `.201`·`.202`·`.203`을 고정하지 않으며, 호스트 이름의 숫자로 노드 ID를 계산하지 않는다.

| 용도 | 다른 PC가 사용할 Windows LAN 포트 | WSL 내부 포트 |
| --- | ---: | ---: |
| Ansible SSH | 27 | 22 |
| Kafka 브로커 | 9097 | 9092 |
| Kafka 컨트롤러 | 9098 | 9093 |
| PostgreSQL | 5437 | 5432 |
| Patroni REST API | 8013 | 8008 |
| etcd 클라이언트 / 멤버 간 | 2384 / 2385 | 2379 / 2380 |
| 홈서버 HAProxy 쓰기 / 읽기 | 외부 전달 사용 안 함 | 127.0.0.1:5000 / 5001 |

브로커와 컨트롤러 모두 외부 접속 주소를 `advertised.listeners`에 넣는다. `controller.quorum.bootstrap.servers`도 Windows LAN 주소와 `9098`을 사용한다. 포트 프록시 생성·방화벽 수정은 다른 브랜치에서 준비하며 이 Ansible은 수행하지 않는다.

사용자가 정한 초기 Kafka 보안 방식은 **PLAINTEXT**다. TLS·SASL·ACL은 구현하지 않았다. SSH 키·로그인 비밀번호·sudo 비밀번호는 Kafka 통신 인증과 별개이며, 인벤토리에 비밀번호를 저장하지 않는다.

AWS PostgreSQL 환경은 위 Windows LAN 열과 같은 포트에서 Ubuntu 서비스가 직접 수신한다. PostgreSQL은 TLS 없이 SCRAM 비밀번호 인증을 사용하고, Patroni REST API와 etcd는 인증 없는 HTTP다. 필요한 출발지·보안 그룹·방화벽은 배포 환경에서 준비해야 한다. 이 코드가 인터넷 공개 규칙을 만들지는 않는다.

PostgreSQL 스택은 같은 인벤토리 호스트의 서비스를 조회하거나 연결할 때 내부 수신 주소·실제 포트를 사용하고, 다른 호스트에는 광고 주소·포트를 사용한다. 전체 수신 주소 0.0.0.0은 로컬 접속 시 127.0.0.1로 바꾸며, 특정 주소에 수신하면 그 주소를 사용한다. etcd 멤버의 광고 URL, PostgreSQL·Patroni의 connect_address와 기존 클러스터 기록은 유지한다. 하나의 장비에 서비스 그룹을 함께 배정할 때는 같은 인벤토리 호스트 이름을 사용한다.

Patroni의 etcd 접속 목록도 같은 기준으로 만들고 `etcd3.use_proxies: true`로 자동 토폴로지 검색을 끈다. etcd 상태 검사는 자기 로컬과 다른 두 멤버의 광고 경로를 모두 확인한다. loopback 전용 HAProxy는 같은 DB 노드에서 SQL로 확인하고, 외부 프록시 구성은 다른 DB 노드에서 검사한다.

## PostgreSQL 구성과 기본값

공통 구축 순서는 전체 입력·기존 상태 검사 → etcd 설치·기동·순차 적용 → PostgreSQL 패키지·Patroni 설치 → 3노드 기동·실제 DB 식별자 기록 → DCS 설정 비교·적용 → 변경 방향에 맞춘 DB 순차 재시작 → HAProxy 설치·순차 적용 → SQL 역할·프록시 검증이다. 사전 검사에는 전용 Python 런타임의 조회와 기존 DB·DCS 초기화 식별자 대조도 포함한다. PostgreSQL 프로세스는 Patroni가 관리하며 배포판 기본 클러스터를 자동 생성하지 않는다.

| 항목 | 구현 기준과 변경 위치 |
| --- | --- |
| 설치 버전 | PostgreSQL 18.6, Patroni 4.1.5, Patroni Python 3.13.18, etcd 3.7.3, HAProxy 3.2.26. 각 역할의 `defaults/main.yml`에 기록 |
| 복제 정책 | `synchronous_mode: quorum`, 동기 노드 1, `synchronous_mode_strict: false`, `synchronous_commit: on` |
| DB 시작값 | `shared_buffers: 128MB`, `work_mem: 4MB`, `maintenance_work_mem: 64MB`. `max_connections`는 공통/AWS 기본 100, 홈서버는 실제 실행값에 맞춘 200 |
| HAProxy 시작값 | 기본/AWS connect 10s, client/server 1m. 홈서버는 connect 4s, 기본 30m, DB 연결 7d와 TCP keepalive |
| HAProxy 범위 | `/primary`·`/replica`로 쓰기·읽기 분리. 홈서버 CDC 프로필은 loopback stats 7000, fastinter 500ms, 장애 판정 시 기존 연결 종료 |
| WAL 준비 | 홈서버는 sync_replication_slots=on, 명시적 ignore_slots와 pg-slotsync 서비스·역할 변경/종료 훅. 앱 DB·CDC 논리 슬롯·커넥터는 생성하지 않음 |
| 저장 위치 | PostgreSQL `/var/lib/postgresql/18/patroni`, Patroni 설정 `/etc/patroni`, Python 환경 `/opt/patroni-runtime`. 역할 기본값에서 변경 가능 |

`strict: false`이므로 동기 복제 대상이 없을 때 비동기 쓰기로 전환할 수 있다. 이때 Primary 장애로 아직 복제되지 않은 변경이 유실될 수 있다. 세 노드 구성만으로 모든 장애에서 데이터 보존·무중단을 보증하지 않는다. 재시작이 필요한 설정은 기본적으로 Standby부터 한 대씩 처리하지만, `max_connections` 등 공유 메모리 한도를 낮출 때는 Primary를 먼저 처리한다. 감소 시에는 각 Standby의 `pg_controldata`에서 낮아진 한도의 WAL 반영을 확인한 뒤 해당 Standby를 재시작한다. 현재 SQL 값을 기준으로 증감을 판단하며 반대 순서가 필요한 한도를 동시에 올리고 내리는 변경은 나누어 적용하도록 중단한다. Primary 재시작에는 연결 단절이 있을 수 있다.

배포 전 입력은 실제 SSH 계정·주소, 서로 다른 관리자/복제 비밀번호, PostgreSQL이 실제로 관측하는 복제 출발지 CIDR이다. 이 값들은 예제에서 비워 두며 자동 생성하지 않는다. HAProxy를 경유한 SQL 검증까지 통과하려면 프록시에서 들어오는 출발지 역시 복제 또는 클라이언트 허용 CIDR에 포함되어야 한다. 실제 비밀번호는 `secrets.local.yml`에 넣고 `-e @파일`로 전달하며 필요하면 Ansible Vault로 암호화한다.

기존 DB·etcd 상태와 관리 기록을 대조하며 데이터 삭제·자동 이전·강제 재초기화를 하지 않는다. DB가 있다면 사용자가 별도로 덤프·제거·재구축·복원하는 절차를 수행한다. 운영 중 노드 주소·포트·경로·버전·DB 계정과 비밀번호의 변경도 일반 재실행으로 자동 이전하지 않는다. 메모리·타임아웃·관리 대상 DCS 설정은 환경 변수에서 바꿀 수 있고, 변경 내용을 비교해 반영한다.

DB 검증은 API 상태와 함께 실제 SQL의 버전·역할·동기 커밋·연결 한도를 확인한다. Primary에서 streaming 상태의 Standby 2대와 필요한 동기/quorum 대상 수를 확인하고, HAProxy의 쓰기·읽기 연결이 각각 Primary·Replica에 도달하는지 조회한다. 이 검증은 장애 주입 시험이나 데이터 누락·중복 대사를 대신하지 않는다.

## 상태 보존과 재실행

- 복제 수 3, 최소 ISR 2, 토픽 자동 생성 비활성화를 기본 구성으로 둔다.
- 홈서버의 `kafka_heap_mb`는 사용자 요청에 따라 Kafka 4.3.1 실행 스크립트의 기본값과 같은 `1024`(노드당 1 GiB)로 설정했다. 공통 역할의 기본값은 `null`이므로 다른 환경에서는 해당 환경 변수로 지정한다. 힙 이외의 JVM 메모리와 OS·다른 서비스의 메모리 사용량은 별도다.
- 최초 구성은 세 노드에 같은 cluster ID와 서로 다른 controller directory ID를 지정하는 `--initial-controllers` 방식을 사용한다.
- `kraft-bootstrap.json`을 모든 노드에 저장한 뒤 비어 있는 노드만 포맷한다. 기본 경로는 `/etc/kafka/kraft-bootstrap.json`이다.
- 포맷된 메타데이터를 확인한 뒤, 서비스 기동 전에 각 노드의 `/etc/kafka/storage-initialized.json`에 cluster/node/directory ID와 데이터 경로를 보존한다. 이 완료 기록이 있는데 메타데이터가 사라졌다면 데이터 유실로 보고 자동 재포맷을 거부한다.
- 기존 데이터가 있는데 초기 기록이 없거나, 기록·메타데이터의 cluster/node/directory ID가 다르면 중단한다. 비어 있거나 손상된 메타데이터 파일도 새 노드로 취급하지 않는다. 기존 정적 KRaft 클러스터 자동 전환, 데이터 삭제·이전, 노드 교체·증설은 수행하지 않는다.
- 최초 포맷 후 완료 기록 저장 전에 중단된 경우에는 정상 메타데이터와 초기 구성 기록을 대조한 뒤 완료 기록을 보완한다. 이미 초기화가 끝난 노드의 데이터 유실 복구와 구분한다.
- 설정 변경의 재시작 필요 상태를 파일로 보존하고, 컨트롤러와 복제 상태를 확인하면서 한 노드씩 적용한다. 이 절차가 무중단을 보증하는 것은 아니다.
- 구축·전체 검증은 세 노드 전체를 대상으로 한다. 일부 노드만 `--limit`로 지정하는 실행은 거부한다.
- 같은 클러스터에 구축 명령을 동시에 여러 번 실행하지 않는다. 실행 간 분산 잠금과 노드 증설·버전 업그레이드 절차는 포함하지 않았다.
- 기존 파일 로그 방식을 유지하며 로그 회전 자동화는 별도 구성 대상이다.

`verify-kafka.yml`은 기본적으로 설치·기동·설정 변경 없이 상태를 조회한다. `kafka_verify_messages=true`를 명시하면 별도로 생성한 임시 토픽에 메시지를 쓰고 읽은 뒤 정리하므로, 그 옵션의 검증은 읽기 전용이 아니다.

## 준비와 정적 검사

관리 PC의 WSL/Linux에서 실행한다. Ansible 의존성은 [requirements.txt](requirements.txt), PostgreSQL 노드에 설치할 Patroni 의존성은 [roles/patroni/files/requirements.txt](roles/patroni/files/requirements.txt)이므로 혼용하지 않는다.

```bash
cd /mnt/c/database/srcs/ansible
# 필요한 경우 관리 PC에 Ansible 실행 환경을 준비한다.
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
cd home-server
# /mnt/c의 권한 때문에 설정 자동 탐색이 생략되지 않도록 명시한다.
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-inventory --graph
ansible-playbook kafka.yml --syntax-check
ansible-playbook verify-kafka.yml --syntax-check
ansible-playbook verify-game-access.yml --syntax-check
ansible-playbook postgresql.yml --syntax-check
ansible-playbook verify-postgresql.yml --syntax-check
ansible-playbook verify-game-postgresql-access.yml --syntax-check
```

위 문법 검사는 SSH·포트 프록시·실제 클러스터 기동을 확인하지 않는다. 구축 절차의 `--check` 실행은 지원하지 않으며, 상태 조회에는 별도 검증 진입점을 사용한다.

입력·템플릿·초기 기록의 로컬 계약 검사는 [tests/contracts.yml](tests/contracts.yml)에 있다. 아래 명령은 실제 서버 접속·설치 없이 테스트 인벤토리를 사용한다.

```bash
cd /mnt/c/database/srcs/ansible
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-playbook -i tests/inventory.yml tests/contracts.yml
# 아래 불일치 사례는 해당 assert에서 실패하고 종료 코드가 0이 아니어야 한다.
ansible-playbook -i tests/inventory.yml tests/contracts.yml -e contract_case=meta-cluster
# PostgreSQL은 실제 서버 대신 서로 분리된 테스트 그룹으로 입력·템플릿을 검사한다.
ansible-playbook -i tests/postgresql-inventory.yml tests/postgresql-contracts.yml
ansible-playbook -i tests/postgresql-inventory.yml tests/postgresql-contracts.yml -e contract_profile=aws

# 같은 노드에 DB·etcd·HAProxy를 배치하는 두 환경의 접속 경로를 검사한다.
ansible-playbook -i tests/postgresql-inventory.yml tests/postgresql-contracts.yml -e contract_layout=colocated
ansible-playbook -i tests/postgresql-inventory.yml tests/postgresql-contracts.yml -e contract_layout=colocated -e contract_profile=aws
```

테스트의 주소·heap·OS 팩트와 manifest ID는 운영값이 아니다. 실행 가능한 검사 사례는 테스트 파일에서 확인하고, 수행 결과는 검증 기록에 남긴다.

## 출처와 확인 범위

최초 원본은 `C:/third-project/aws/aws-platform/platform`, 커밋 `682b5db04d4b235bf0e1ddd201eadcceb2b3b03b`다. [import-manifest.json](import-manifest.json)은 **가져올 당시** 경로와 SHA256을 보존한 기록이다. 이후 수정된 파일의 현재 해시를 의미하지 않는다.

`docs/ansinle/ansible.md`와 `send.zip`은 구성 참고 자료다. Mac용 스크립트를 대상 서버에서 실행하지 않으며, Linux 작업과 systemd 서비스로 구성한다. 최초 3멤버 구성은 동적 KRaft의 다중 초기 컨트롤러 방식을 사용하므로 압축 스크립트의 단일 컨트롤러 시작·추가 명령 순서를 그대로 복사한 것은 아니다.

기존 가져오기 검사와 이번 변경의 실제 검증 범위는 [검증 기록](../../docs/ansinle/kafka-validation.md)을 구분해서 읽는다. 대상 서버 설치·장애 시험 결과는 별도 확인 대상이다.
