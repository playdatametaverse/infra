# Kafka·PostgreSQL Ansible 라우팅

홈서버·AWS 실행 파일과 공통 Kafka·Java·PostgreSQL·Patroni·etcd·HAProxy 역할을 안내한다. Kafka는 동적 KRaft combined 3노드, Java 21, PLAINTEXT다. PostgreSQL은 Primary 1대·Standby 2대와 HAProxy 읽기/쓰기 분기를 구성한다. 홈서버의 WSL 수신/Windows 광고 주소를 분리하며 대상 서버 배포 완료와 코드 구현 상태는 구분한다.

[통합 라우팅](../../ROUTING-README.md) · [실행 안내](../../../../srcs/ansible/README.md)

## 실행 흐름

`home-server/kafka.yml`은 접속 전 입력 검사 → Java prepare → Kafka prepare-runtime·inspect → Java install → Kafka provision → 한 노드씩 변경 적용 → 전체 검증을 연결한다. 내부 작업은 사전 준비를 전제로 하며 독립 호출은 필요한 준비를 유지한다.

홈서버·AWS `postgresql.yml`은 공통 `playbooks/postgresql.yml`을 호출한다. 전체 사전 검사 → etcd → PostgreSQL 패키지·Patroni 런타임 → 클러스터 기동·초기화 기록 → 동적 설정·필요한 순차 재시작 → HAProxy → 전체 검증 순서다. 그룹별 설치 대상을 분리할 수 있고 Kafka 설치 여부에 의존하지 않는다. `home-server/site.yml`은 Kafka 다음 PostgreSQL을 실행한다. `verify-postgresql.yml`은 조회 전용, `verify-game-postgresql-access.yml`은 게임 서버의 TCP 접속 검사다. Connect·CDC 연동·Jenkins·모니터링과 AWS Spark는 별도 단계다.

PostgreSQL 스택의 같은 인벤토리 호스트에는 내부 수신 주소·포트, 다른 호스트에는 광고 주소·포트를 사용한다. etcd의 조회 목록과 광고 멤버·기록을 구분하고 Patroni의 명시 접속 목록은 자동 검색으로 바꾸지 않는다. HAProxy는 자기 DB·Patroni만 로컬 경로를 사용하며 외부 수신 프록시는 다른 PostgreSQL 노드에서, 홈서버 loopback 프록시는 같은 DB 노드에서 SQL로 검증한다. 파일별 문서는 해당 prepare·health·템플릿·검증 파일의 연결 관계를 설명한다.

## 1:1 대응

소스 기준은 `srcs/ansible/`, 대응 문서는 `docs/conf-routing/ansibel/kafka/files/<상대경로>.md`다. 원래 상대경로와 확장자를 유지한다. README·숨김 파일·설정·검사 파일을 포함하며 현재 120개가 대응한다. 기존 경로 이름은 유지한다. 이 묶음 목록 자체는 대응 수에 포함하지 않는다.

| 소스 | 대응 문서 |
| --- | --- |
| [.gitignore](../../../../srcs/ansible/.gitignore) | [.gitignore.md](files/.gitignore.md) |
| [ansible.cfg](../../../../srcs/ansible/ansible.cfg) | [ansible.cfg.md](files/ansible.cfg.md) |
| [home-server/ansible.cfg](../../../../srcs/ansible/home-server/ansible.cfg) | [home-server/ansible.cfg.md](files/home-server/ansible.cfg.md) |
| [home-server/inventory/group_vars/all.yml](../../../../srcs/ansible/home-server/inventory/group_vars/all.yml) | [home-server/inventory/group_vars/all.yml.md](files/home-server/inventory/group_vars/all.yml.md) |
| [home-server/inventory/group_vars/kafka.yml](../../../../srcs/ansible/home-server/inventory/group_vars/kafka.yml) | [home-server/inventory/group_vars/kafka.yml.md](files/home-server/inventory/group_vars/kafka.yml.md) |
| [home-server/inventory/hosts.yml](../../../../srcs/ansible/home-server/inventory/hosts.yml) | [home-server/inventory/hosts.yml.md](files/home-server/inventory/hosts.yml.md) |
| [home-server/kafka.yml](../../../../srcs/ansible/home-server/kafka.yml) | [home-server/kafka.yml.md](files/home-server/kafka.yml.md) |
| [home-server/README.md](../../../../srcs/ansible/home-server/README.md) | [home-server/README.md.md](files/home-server/README.md.md) |
| [home-server/site.yml](../../../../srcs/ansible/home-server/site.yml) | [home-server/site.yml.md](files/home-server/site.yml.md) |
| [home-server/verify-game-access.yml](../../../../srcs/ansible/home-server/verify-game-access.yml) | [home-server/verify-game-access.yml.md](files/home-server/verify-game-access.yml.md) |
| [home-server/verify-kafka.yml](../../../../srcs/ansible/home-server/verify-kafka.yml) | [home-server/verify-kafka.yml.md](files/home-server/verify-kafka.yml.md) |
| [import-manifest.json](../../../../srcs/ansible/import-manifest.json) | [import-manifest.json.md](files/import-manifest.json.md) |
| [inventory/hosts.example.yml](../../../../srcs/ansible/inventory/hosts.example.yml) | [inventory/hosts.example.yml.md](files/inventory/hosts.example.yml.md) |
| [kafka.yml](../../../../srcs/ansible/kafka.yml) | [kafka.yml.md](files/kafka.yml.md) |
| [README.md](../../../../srcs/ansible/README.md) | [README.md.md](files/README.md.md) |
| [requirements.txt](../../../../srcs/ansible/requirements.txt) | [requirements.txt.md](files/requirements.txt.md) |
| [roles/java/defaults/main.yml](../../../../srcs/ansible/roles/java/defaults/main.yml) | [roles/java/defaults/main.yml.md](files/roles/java/defaults/main.yml.md) |
| [roles/java/tasks/install.yml](../../../../srcs/ansible/roles/java/tasks/install.yml) | [roles/java/tasks/install.yml.md](files/roles/java/tasks/install.yml.md) |
| [roles/java/tasks/main.yml](../../../../srcs/ansible/roles/java/tasks/main.yml) | [roles/java/tasks/main.yml.md](files/roles/java/tasks/main.yml.md) |
| [roles/java/tasks/prepare.yml](../../../../srcs/ansible/roles/java/tasks/prepare.yml) | [roles/java/tasks/prepare.yml.md](files/roles/java/tasks/prepare.yml.md) |
| [roles/java/tasks/verify-runtime.yml](../../../../srcs/ansible/roles/java/tasks/verify-runtime.yml) | [roles/java/tasks/verify-runtime.yml.md](files/roles/java/tasks/verify-runtime.yml.md) |
| [roles/java/tasks/verify.yml](../../../../srcs/ansible/roles/java/tasks/verify.yml) | [roles/java/tasks/verify.yml.md](files/roles/java/tasks/verify.yml.md) |
| [roles/java/vars/amazon.yml](../../../../srcs/ansible/roles/java/vars/amazon.yml) | [roles/java/vars/amazon.yml.md](files/roles/java/vars/amazon.yml.md) |
| [roles/java/vars/ubuntu.yml](../../../../srcs/ansible/roles/java/vars/ubuntu.yml) | [roles/java/vars/ubuntu.yml.md](files/roles/java/vars/ubuntu.yml.md) |
| [roles/kafka/defaults/main.yml](../../../../srcs/ansible/roles/kafka/defaults/main.yml) | [roles/kafka/defaults/main.yml.md](files/roles/kafka/defaults/main.yml.md) |
| [roles/kafka/meta/main.yml](../../../../srcs/ansible/roles/kafka/meta/main.yml) | [roles/kafka/meta/main.yml.md](files/roles/kafka/meta/main.yml.md) |
| [roles/kafka/tasks/apply.yml](../../../../srcs/ansible/roles/kafka/tasks/apply.yml) | [roles/kafka/tasks/apply.yml.md](files/roles/kafka/tasks/apply.yml.md) |
| [roles/kafka/tasks/bootstrap.yml](../../../../srcs/ansible/roles/kafka/tasks/bootstrap.yml) | [roles/kafka/tasks/bootstrap.yml.md](files/roles/kafka/tasks/bootstrap.yml.md) |
| [roles/kafka/tasks/configure.yml](../../../../srcs/ansible/roles/kafka/tasks/configure.yml) | [roles/kafka/tasks/configure.yml.md](files/roles/kafka/tasks/configure.yml.md) |
| [roles/kafka/tasks/health.yml](../../../../srcs/ansible/roles/kafka/tasks/health.yml) | [roles/kafka/tasks/health.yml.md](files/roles/kafka/tasks/health.yml.md) |
| [roles/kafka/tasks/inspect.yml](../../../../srcs/ansible/roles/kafka/tasks/inspect.yml) | [roles/kafka/tasks/inspect.yml.md](files/roles/kafka/tasks/inspect.yml.md) |
| [roles/kafka/tasks/install.yml](../../../../srcs/ansible/roles/kafka/tasks/install.yml) | [roles/kafka/tasks/install.yml.md](files/roles/kafka/tasks/install.yml.md) |
| [roles/kafka/tasks/main.yml](../../../../srcs/ansible/roles/kafka/tasks/main.yml) | [roles/kafka/tasks/main.yml.md](files/roles/kafka/tasks/main.yml.md) |
| [roles/kafka/tasks/prepare-runtime.yml](../../../../srcs/ansible/roles/kafka/tasks/prepare-runtime.yml) | [roles/kafka/tasks/prepare-runtime.yml.md](files/roles/kafka/tasks/prepare-runtime.yml.md) |
| [roles/kafka/tasks/prepare.yml](../../../../srcs/ansible/roles/kafka/tasks/prepare.yml) | [roles/kafka/tasks/prepare.yml.md](files/roles/kafka/tasks/prepare.yml.md) |
| [roles/kafka/tasks/provision.yml](../../../../srcs/ansible/roles/kafka/tasks/provision.yml) | [roles/kafka/tasks/provision.yml.md](files/roles/kafka/tasks/provision.yml.md) |
| [roles/kafka/tasks/service.yml](../../../../srcs/ansible/roles/kafka/tasks/service.yml) | [roles/kafka/tasks/service.yml.md](files/roles/kafka/tasks/service.yml.md) |
| [roles/kafka/tasks/smoke.yml](../../../../srcs/ansible/roles/kafka/tasks/smoke.yml) | [roles/kafka/tasks/smoke.yml.md](files/roles/kafka/tasks/smoke.yml.md) |
| [roles/kafka/tasks/validate-state.yml](../../../../srcs/ansible/roles/kafka/tasks/validate-state.yml) | [roles/kafka/tasks/validate-state.yml.md](files/roles/kafka/tasks/validate-state.yml.md) |
| [roles/kafka/tasks/validate.yml](../../../../srcs/ansible/roles/kafka/tasks/validate.yml) | [roles/kafka/tasks/validate.yml.md](files/roles/kafka/tasks/validate.yml.md) |
| [roles/kafka/tasks/verify.yml](../../../../srcs/ansible/roles/kafka/tasks/verify.yml) | [roles/kafka/tasks/verify.yml.md](files/roles/kafka/tasks/verify.yml.md) |
| [roles/kafka/tasks/wait.yml](../../../../srcs/ansible/roles/kafka/tasks/wait.yml) | [roles/kafka/tasks/wait.yml.md](files/roles/kafka/tasks/wait.yml.md) |
| [roles/kafka/templates/kafka.service.j2](../../../../srcs/ansible/roles/kafka/templates/kafka.service.j2) | [roles/kafka/templates/kafka.service.j2.md](files/roles/kafka/templates/kafka.service.j2.md) |
| [roles/kafka/templates/log4j2.yaml.j2](../../../../srcs/ansible/roles/kafka/templates/log4j2.yaml.j2) | [roles/kafka/templates/log4j2.yaml.j2.md](files/roles/kafka/templates/log4j2.yaml.j2.md) |
| [roles/kafka/templates/server.properties.j2](../../../../srcs/ansible/roles/kafka/templates/server.properties.j2) | [roles/kafka/templates/server.properties.j2.md](files/roles/kafka/templates/server.properties.j2.md) |
| [roles/pkg/tasks/apt_repo.yml](../../../../srcs/ansible/roles/pkg/tasks/apt_repo.yml) | [roles/pkg/tasks/apt_repo.yml.md](files/roles/pkg/tasks/apt_repo.yml.md) |
| [roles/pkg/tasks/install.yml](../../../../srcs/ansible/roles/pkg/tasks/install.yml) | [roles/pkg/tasks/install.yml.md](files/roles/pkg/tasks/install.yml.md) |
| [tests/contracts.yml](../../../../srcs/ansible/tests/contracts.yml) | [tests/contracts.yml.md](files/tests/contracts.yml.md) |
| [tests/inventory.yml](../../../../srcs/ansible/tests/inventory.yml) | [tests/inventory.yml.md](files/tests/inventory.yml.md) |
| [tests/manifest.yml](../../../../srcs/ansible/tests/manifest.yml) | [tests/manifest.yml.md](files/tests/manifest.yml.md) |

## PostgreSQL 및 환경별 실행 파일

| 소스 | 대응 문서 |
| --- | --- |
| [aws/README.md](../../../../srcs/ansible/aws/README.md) | [aws/README.md.md](files/aws/README.md.md) |
| [aws/ansible.cfg](../../../../srcs/ansible/aws/ansible.cfg) | [aws/ansible.cfg.md](files/aws/ansible.cfg.md) |
| [aws/inventory/group_vars/postgresql_stack.yml](../../../../srcs/ansible/aws/inventory/group_vars/postgresql_stack.yml) | [aws/inventory/group_vars/postgresql_stack.yml.md](files/aws/inventory/group_vars/postgresql_stack.yml.md) |
| [aws/inventory/hosts.example.yml](../../../../srcs/ansible/aws/inventory/hosts.example.yml) | [aws/inventory/hosts.example.yml.md](files/aws/inventory/hosts.example.yml.md) |
| [aws/inventory/secrets.example.yml](../../../../srcs/ansible/aws/inventory/secrets.example.yml) | [aws/inventory/secrets.example.yml.md](files/aws/inventory/secrets.example.yml.md) |
| [aws/postgresql.yml](../../../../srcs/ansible/aws/postgresql.yml) | [aws/postgresql.yml.md](files/aws/postgresql.yml.md) |
| [aws/verify-postgresql.yml](../../../../srcs/ansible/aws/verify-postgresql.yml) | [aws/verify-postgresql.yml.md](files/aws/verify-postgresql.yml.md) |
| [home-server/inventory/group_vars/postgresql_stack.yml](../../../../srcs/ansible/home-server/inventory/group_vars/postgresql_stack.yml) | [home-server/inventory/group_vars/postgresql_stack.yml.md](files/home-server/inventory/group_vars/postgresql_stack.yml.md) |
| [home-server/inventory/host_vars/home-node-201.yml](../../../../srcs/ansible/home-server/inventory/host_vars/home-node-201.yml) | [home-server/inventory/host_vars/home-node-201.yml.md](files/home-server/inventory/host_vars/home-node-201.yml.md) |
| [home-server/inventory/host_vars/home-node-202.yml](../../../../srcs/ansible/home-server/inventory/host_vars/home-node-202.yml) | [home-server/inventory/host_vars/home-node-202.yml.md](files/home-server/inventory/host_vars/home-node-202.yml.md) |
| [home-server/inventory/host_vars/home-node-203.yml](../../../../srcs/ansible/home-server/inventory/host_vars/home-node-203.yml) | [home-server/inventory/host_vars/home-node-203.yml.md](files/home-server/inventory/host_vars/home-node-203.yml.md) |
| [home-server/inventory/secrets.example.yml](../../../../srcs/ansible/home-server/inventory/secrets.example.yml) | [home-server/inventory/secrets.example.yml.md](files/home-server/inventory/secrets.example.yml.md) |
| [home-server/postgresql.yml](../../../../srcs/ansible/home-server/postgresql.yml) | [home-server/postgresql.yml.md](files/home-server/postgresql.yml.md) |
| [home-server/verify-game-postgresql-access.yml](../../../../srcs/ansible/home-server/verify-game-postgresql-access.yml) | [home-server/verify-game-postgresql-access.yml.md](files/home-server/verify-game-postgresql-access.yml.md) |
| [home-server/verify-postgresql.yml](../../../../srcs/ansible/home-server/verify-postgresql.yml) | [home-server/verify-postgresql.yml.md](files/home-server/verify-postgresql.yml.md) |
| [playbooks/postgresql-preflight.yml](../../../../srcs/ansible/playbooks/postgresql-preflight.yml) | [playbooks/postgresql-preflight.yml.md](files/playbooks/postgresql-preflight.yml.md) |
| [playbooks/postgresql.yml](../../../../srcs/ansible/playbooks/postgresql.yml) | [playbooks/postgresql.yml.md](files/playbooks/postgresql.yml.md) |
| [playbooks/verify-postgresql.yml](../../../../srcs/ansible/playbooks/verify-postgresql.yml) | [playbooks/verify-postgresql.yml.md](files/playbooks/verify-postgresql.yml.md) |
| [roles/etcd/defaults/main.yml](../../../../srcs/ansible/roles/etcd/defaults/main.yml) | [roles/etcd/defaults/main.yml.md](files/roles/etcd/defaults/main.yml.md) |
| [roles/etcd/tasks/apply.yml](../../../../srcs/ansible/roles/etcd/tasks/apply.yml) | [roles/etcd/tasks/apply.yml.md](files/roles/etcd/tasks/apply.yml.md) |
| [roles/etcd/tasks/configure.yml](../../../../srcs/ansible/roles/etcd/tasks/configure.yml) | [roles/etcd/tasks/configure.yml.md](files/roles/etcd/tasks/configure.yml.md) |
| [roles/etcd/tasks/health.yml](../../../../srcs/ansible/roles/etcd/tasks/health.yml) | [roles/etcd/tasks/health.yml.md](files/roles/etcd/tasks/health.yml.md) |
| [roles/etcd/tasks/inspect.yml](../../../../srcs/ansible/roles/etcd/tasks/inspect.yml) | [roles/etcd/tasks/inspect.yml.md](files/roles/etcd/tasks/inspect.yml.md) |
| [roles/etcd/tasks/install.yml](../../../../srcs/ansible/roles/etcd/tasks/install.yml) | [roles/etcd/tasks/install.yml.md](files/roles/etcd/tasks/install.yml.md) |
| [roles/etcd/tasks/main.yml](../../../../srcs/ansible/roles/etcd/tasks/main.yml) | [roles/etcd/tasks/main.yml.md](files/roles/etcd/tasks/main.yml.md) |
| [roles/etcd/tasks/prepare.yml](../../../../srcs/ansible/roles/etcd/tasks/prepare.yml) | [roles/etcd/tasks/prepare.yml.md](files/roles/etcd/tasks/prepare.yml.md) |
| [roles/etcd/tasks/record.yml](../../../../srcs/ansible/roles/etcd/tasks/record.yml) | [roles/etcd/tasks/record.yml.md](files/roles/etcd/tasks/record.yml.md) |
| [roles/etcd/tasks/start.yml](../../../../srcs/ansible/roles/etcd/tasks/start.yml) | [roles/etcd/tasks/start.yml.md](files/roles/etcd/tasks/start.yml.md) |
| [roles/etcd/tasks/validate.yml](../../../../srcs/ansible/roles/etcd/tasks/validate.yml) | [roles/etcd/tasks/validate.yml.md](files/roles/etcd/tasks/validate.yml.md) |
| [roles/etcd/tasks/verify.yml](../../../../srcs/ansible/roles/etcd/tasks/verify.yml) | [roles/etcd/tasks/verify.yml.md](files/roles/etcd/tasks/verify.yml.md) |
| [roles/etcd/templates/etcd.service.j2](../../../../srcs/ansible/roles/etcd/templates/etcd.service.j2) | [roles/etcd/templates/etcd.service.j2.md](files/roles/etcd/templates/etcd.service.j2.md) |
| [roles/etcd/templates/etcd.yml.j2](../../../../srcs/ansible/roles/etcd/templates/etcd.yml.j2) | [roles/etcd/templates/etcd.yml.j2.md](files/roles/etcd/templates/etcd.yml.j2.md) |
| [roles/haproxy/defaults/main.yml](../../../../srcs/ansible/roles/haproxy/defaults/main.yml) | [roles/haproxy/defaults/main.yml.md](files/roles/haproxy/defaults/main.yml.md) |
| [roles/haproxy/tasks/configure.yml](../../../../srcs/ansible/roles/haproxy/tasks/configure.yml) | [roles/haproxy/tasks/configure.yml.md](files/roles/haproxy/tasks/configure.yml.md) |
| [roles/haproxy/tasks/inspect.yml](../../../../srcs/ansible/roles/haproxy/tasks/inspect.yml) | [roles/haproxy/tasks/inspect.yml.md](files/roles/haproxy/tasks/inspect.yml.md) |
| [roles/haproxy/tasks/install.yml](../../../../srcs/ansible/roles/haproxy/tasks/install.yml) | [roles/haproxy/tasks/install.yml.md](files/roles/haproxy/tasks/install.yml.md) |
| [roles/haproxy/tasks/main.yml](../../../../srcs/ansible/roles/haproxy/tasks/main.yml) | [roles/haproxy/tasks/main.yml.md](files/roles/haproxy/tasks/main.yml.md) |
| [roles/haproxy/tasks/service.yml](../../../../srcs/ansible/roles/haproxy/tasks/service.yml) | [roles/haproxy/tasks/service.yml.md](files/roles/haproxy/tasks/service.yml.md) |
| [roles/haproxy/tasks/validate.yml](../../../../srcs/ansible/roles/haproxy/tasks/validate.yml) | [roles/haproxy/tasks/validate.yml.md](files/roles/haproxy/tasks/validate.yml.md) |
| [roles/haproxy/tasks/verify.yml](../../../../srcs/ansible/roles/haproxy/tasks/verify.yml) | [roles/haproxy/tasks/verify.yml.md](files/roles/haproxy/tasks/verify.yml.md) |
| [roles/haproxy/templates/haproxy.cfg.j2](../../../../srcs/ansible/roles/haproxy/templates/haproxy.cfg.j2) | [roles/haproxy/templates/haproxy.cfg.j2.md](files/roles/haproxy/templates/haproxy.cfg.j2.md) |
| [roles/haproxy/templates/haproxy.service.j2](../../../../srcs/ansible/roles/haproxy/templates/haproxy.service.j2) | [roles/haproxy/templates/haproxy.service.j2.md](files/roles/haproxy/templates/haproxy.service.j2.md) |
| [roles/patroni/defaults/main.yml](../../../../srcs/ansible/roles/patroni/defaults/main.yml) | [roles/patroni/defaults/main.yml.md](files/roles/patroni/defaults/main.yml.md) |
| [roles/patroni/files/requirements.txt](../../../../srcs/ansible/roles/patroni/files/requirements.txt) | [roles/patroni/files/requirements.txt.md](files/roles/patroni/files/requirements.txt.md) |
| [roles/patroni/tasks/apply.yml](../../../../srcs/ansible/roles/patroni/tasks/apply.yml) | [roles/patroni/tasks/apply.yml.md](files/roles/patroni/tasks/apply.yml.md) |
| [roles/patroni/tasks/configure.yml](../../../../srcs/ansible/roles/patroni/tasks/configure.yml) | [roles/patroni/tasks/configure.yml.md](files/roles/patroni/tasks/configure.yml.md) |
| [roles/patroni/tasks/dcs-check.yml](../../../../srcs/ansible/roles/patroni/tasks/dcs-check.yml) | [roles/patroni/tasks/dcs-check.yml.md](files/roles/patroni/tasks/dcs-check.yml.md) |
| [roles/patroni/tasks/dynamic.yml](../../../../srcs/ansible/roles/patroni/tasks/dynamic.yml) | [roles/patroni/tasks/dynamic.yml.md](files/roles/patroni/tasks/dynamic.yml.md) |
| [roles/patroni/tasks/health.yml](../../../../srcs/ansible/roles/patroni/tasks/health.yml) | [roles/patroni/tasks/health.yml.md](files/roles/patroni/tasks/health.yml.md) |
| [roles/patroni/tasks/inspect.yml](../../../../srcs/ansible/roles/patroni/tasks/inspect.yml) | [roles/patroni/tasks/inspect.yml.md](files/roles/patroni/tasks/inspect.yml.md) |
| [roles/patroni/tasks/install.yml](../../../../srcs/ansible/roles/patroni/tasks/install.yml) | [roles/patroni/tasks/install.yml.md](files/roles/patroni/tasks/install.yml.md) |
| [roles/patroni/tasks/prepare.yml](../../../../srcs/ansible/roles/patroni/tasks/prepare.yml) | [roles/patroni/tasks/prepare.yml.md](files/roles/patroni/tasks/prepare.yml.md) |
| [roles/patroni/tasks/record.yml](../../../../srcs/ansible/roles/patroni/tasks/record.yml) | [roles/patroni/tasks/record.yml.md](files/roles/patroni/tasks/record.yml.md) |
| [roles/patroni/tasks/service.yml](../../../../srcs/ansible/roles/patroni/tasks/service.yml) | [roles/patroni/tasks/service.yml.md](files/roles/patroni/tasks/service.yml.md) |
| [roles/patroni/tasks/validate.yml](../../../../srcs/ansible/roles/patroni/tasks/validate.yml) | [roles/patroni/tasks/validate.yml.md](files/roles/patroni/tasks/validate.yml.md) |
| [roles/patroni/tasks/verify.yml](../../../../srcs/ansible/roles/patroni/tasks/verify.yml) | [roles/patroni/tasks/verify.yml.md](files/roles/patroni/tasks/verify.yml.md) |
| [roles/patroni/templates/patroni.service.j2](../../../../srcs/ansible/roles/patroni/templates/patroni.service.j2) | [roles/patroni/templates/patroni.service.j2.md](files/roles/patroni/templates/patroni.service.j2.md) |
| [roles/patroni/templates/patroni.yml.j2](../../../../srcs/ansible/roles/patroni/templates/patroni.yml.j2) | [roles/patroni/templates/patroni.yml.j2.md](files/roles/patroni/templates/patroni.yml.j2.md) |
| [roles/postgresql/defaults/main.yml](../../../../srcs/ansible/roles/postgresql/defaults/main.yml) | [roles/postgresql/defaults/main.yml.md](files/roles/postgresql/defaults/main.yml.md) |
| [roles/postgresql/tasks/inspect.yml](../../../../srcs/ansible/roles/postgresql/tasks/inspect.yml) | [roles/postgresql/tasks/inspect.yml.md](files/roles/postgresql/tasks/inspect.yml.md) |
| [roles/postgresql/tasks/install.yml](../../../../srcs/ansible/roles/postgresql/tasks/install.yml) | [roles/postgresql/tasks/install.yml.md](files/roles/postgresql/tasks/install.yml.md) |
| [roles/postgresql/tasks/main.yml](../../../../srcs/ansible/roles/postgresql/tasks/main.yml) | [roles/postgresql/tasks/main.yml.md](files/roles/postgresql/tasks/main.yml.md) |
| [roles/postgresql/tasks/validate.yml](../../../../srcs/ansible/roles/postgresql/tasks/validate.yml) | [roles/postgresql/tasks/validate.yml.md](files/roles/postgresql/tasks/validate.yml.md) |
| [tests/postgresql-contracts.yml](../../../../srcs/ansible/tests/postgresql-contracts.yml) | [tests/postgresql-contracts.yml.md](files/tests/postgresql-contracts.yml.md) |
| [tests/postgresql-inventory.yml](../../../../srcs/ansible/tests/postgresql-inventory.yml) | [tests/postgresql-inventory.yml.md](files/tests/postgresql-inventory.yml.md) |

## 검증 범위

파일 대응·상대 링크와 문서 내용은 현재 소스와 대조한다. Ansible·YAML·Jinja 검사의 실제 수행 결과는 별도 검증 기록을 따른다. 문서 대응이 원격 설치·포트 프록시·복제·장애 복구 성공을 증명하지 않는다.

## 현재 PostgreSQL 실행 환경 반영 파일 (2026-11-08)

| 소스 | 대응 문서 |
| --- | --- |
| [.gitattributes](../../../../srcs/ansible/.gitattributes) | [문서](files/.gitattributes.md) |
| [roles/patroni/files/standby-slots-sync](../../../../srcs/ansible/roles/patroni/files/standby-slots-sync) | [문서](files/roles/patroni/files/standby-slots-sync.md) |
| [roles/patroni/templates/pg-slotsync.j2](../../../../srcs/ansible/roles/patroni/templates/pg-slotsync.j2) | [문서](files/roles/patroni/templates/pg-slotsync.j2.md) |
| [roles/patroni/templates/slotsync.env.j2](../../../../srcs/ansible/roles/patroni/templates/slotsync.env.j2) | [문서](files/roles/patroni/templates/slotsync.env.j2.md) |
| [roles/patroni/templates/pg-slotsync.service.j2](../../../../srcs/ansible/roles/patroni/templates/pg-slotsync.service.j2) | [문서](files/roles/patroni/templates/pg-slotsync.service.j2.md) |
