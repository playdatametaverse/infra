# AWS PostgreSQL 실행 안내

[상위 README](../README.md) · [홈서버 실행 안내](../home-server/README.md)

Ubuntu 24.04 amd64 EC2에서 PostgreSQL·Patroni·etcd·HAProxy를 구성하는 별도 실행 폴더다. 설치 역할과 구축 순서는 `../roles/`·`../playbooks/`를 공유하고, 주소·클러스터 이름·수신 포트는 AWS 인벤토리에서 받는다. 홈서버와 연결한 하나의 DB 클러스터를 만들지 않는다.

## 배치와 필수 입력

[inventory/hosts.example.yml](inventory/hosts.example.yml)의 `aws-pg-1`·`2`·`3`에 실제 EC2 사설 IP를 입력한다. `CHANGE_ME` 상태에서는 사전 검사에서 중단한다. 예제는 같은 세 호스트를 `postgresql`·`etcd`·`haproxy`에 배정하지만 각각 다른 호스트로 나눌 수 있다. PostgreSQL과 Patroni는 같은 노드에서 동작한다. Kafka·Spark·Kubernetes·Bastion EC2를 만드는 실행 파일은 포함하지 않는다.

| 위치 | 배포 전 입력·확인 |
| --- | --- |
| [hosts.example.yml](inventory/hosts.example.yml) | 실제 EC2 사설 IP, SSH 사용자(예제 `ubuntu`), SSH 27 접속 경로와 키 |
| [group_vars/postgresql_stack.yml](inventory/group_vars/postgresql_stack.yml) | 실제 복제 출발지 CIDR, 필요한 HAProxy·클라이언트 허용 CIDR, 환경별 기본값 변경 |
| [secrets.example.yml](inventory/secrets.example.yml) | 서로 다른 관리자·복제 비밀번호를 별도 `secrets.local.yml`에 입력 |
| 대상 EC2 | Ubuntu 24.04 amd64, systemd, Python 3, sudo 권한, 패키지·배포 파일 다운로드 경로 |
| 접속 준비 | 관리 PC에서 각 EC2로 연결되는 SSH·네트워크 경로, 노드 간 필요한 보안 그룹·방화벽 |

EC2·보안 그룹·Bastion·SSH 포트 변경을 이 코드가 생성하지 않는다. SSH 27은 준비된 대상에 접속할 때 쓰는 값이다. Bastion을 거쳐야 한다면 해당 환경의 SSH 접속 옵션도 별도로 지정한다. 사설 IP를 지정하는 것만으로 관리 PC에서 그 주소에 접근할 수 있게 되는 것은 아니다.

`inventory/secrets.local.yml`은 Git 추적 제외 대상이다. `vault_postgresql_superuser_password`와 `vault_postgresql_replication_password`의 실제 값을 넣고 `-e @파일`로 전달한다. Vault로 암호화하면 `--ask-vault-pass`를 함께 사용한다. 홈서버의 비밀번호를 자동 복사하지 않는다.

## 포트와 실행

AWS Ubuntu는 아래 포트에서 서비스가 직접 수신한다. Windows 포트 프록시는 사용하지 않는다.

| 서비스 | 직접 수신·다른 노드에 안내할 포트 |
| --- | ---: |
| SSH | 27 |
| PostgreSQL | 5437 |
| Patroni REST API | 8013 |
| etcd 클라이언트 / 멤버 간 | 2384 / 2385 |
| HAProxy 쓰기 / 읽기 | 5005 / 5006 |

HAProxy 통계 화면은 구성하지 않는다. PostgreSQL은 TLS 없이 SCRAM 비밀번호 인증, Patroni와 etcd는 인증 없는 HTTP로 구성한다. 허용 출발지는 실제 접속 경로에 맞춰 입력하며 인터넷 공개 여부를 이 문서에서 추가로 지정하지 않는다.

공통 역할은 같은 인벤토리 호스트의 서비스에 내부 수신 주소·실제 포트로 연결한다. 전체 수신이면 127.0.0.1, 특정 주소 수신이면 그 주소를 사용하며 AWS의 실제 포트 5437·8013·2384를 그대로 따른다. 다른 호스트에는 EC2 광고 주소를 사용한다. 별도 HAProxy·etcd 배치도 지원하며 같은 장비의 서비스를 겹쳐 배정할 때는 인벤토리 호스트 이름을 공유한다. Patroni는 명시한 etcd 접속 목록을 `use_proxies: true`로 유지하고, HAProxy 외부 SQL 검사는 대상 프록시와 다른 PostgreSQL 노드에서 수행한다.

```bash
cd /mnt/c/database/srcs/ansible/aws
# /mnt/c에서 실행하는 관리 PC도 올바른 설정을 읽도록 경로를 명시한다.
export ANSIBLE_CONFIG="$PWD/ansible.cfg"
ansible-inventory --graph
ansible-playbook postgresql.yml --syntax-check
ansible-playbook verify-postgresql.yml --syntax-check

# 실제 IP·비밀번호·허용 CIDR·SSH 경로 준비 후 실행한다.
ansible-playbook postgresql.yml -e @inventory/secrets.local.yml --ask-become-pass
ansible-playbook verify-postgresql.yml -e @inventory/secrets.local.yml --ask-become-pass
```

다른 인벤토리를 쓰려면 `-i`로 지정하고 같은 그룹·변수 구조를 제공한다. 전체 사전 검사에서 런타임과 기존 DB·DCS 식별자를 확인한 뒤 etcd → PostgreSQL·Patroni 기동·실제 DB 식별자 기록 → 동적 복제 설정 → 필요한 DB 순차 재시작 → HAProxy → SQL 역할 검증 순서로 구축한다. `verify-postgresql.yml`은 설치·설정 반영·데이터 쓰기 없이 상태를 조회한다.

## 재사용 범위와 제한

버전·복제 정책·DB 메모리·HAProxy 타임아웃은 [상위 README의 구성 기준](../README.md#postgresql-구성과-기본값)을 따른다. `quorum`, 동기 노드 1, `strict: false`이며 동기 대상이 없을 때 비동기 쓰기로 전환할 수 있다. 재시작은 기본적으로 Standby부터, 공유 메모리 한도 감소는 Primary부터 적용한다. 감소 시 각 Standby의 `pg_controldata`에서 낮아진 한도의 WAL 반영을 확인한 뒤 재시작한다. 실제 SQL 값에 대해 한도 증가와 감소가 섞이면 별도 적용으로 나누도록 중단한다. DB 재시작과 장애 전환 중 연결 단절이 발생할 수 있다.

조회 검증은 SQL 역할·버전·동기 커밋·연결 한도, Primary의 streaming Standby 2대와 동기/quorum 대상, HAProxy 읽기·쓰기 도달 역할을 확인한다. 특정 `postgresql_bind_host`를 지정한 경우 로컬 SQL 검증 주소도 이를 따른다.

PostgreSQL·etcd 각 3대와 지정한 HAProxy 전체로 실행한다. 부분 `--limit`와 구축 `--check`는 지원하지 않는다. 기존 데이터·클러스터 기록을 보존하며 자동 삭제·데이터 이전·버전 업그레이드·운영 비밀번호 회전은 수행하지 않는다. `/mnt/` 대신 EC2 Linux 파일시스템의 지정 경로를 사용한다.

Kafka Connect·CDC 논리 슬롯·게임 앱 설정·AWS 리소스 생성·모니터링·Jenkins는 이번 구성에 포함하지 않는다. 이 README는 실행 코드의 안내이며 EC2 실제 구축 완료 기록이 아니다.
