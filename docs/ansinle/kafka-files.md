# Kafka·PostgreSQL Ansible 파일 지도

현재 `srcs/ansible/`의 소스 120개와 파일별 라우팅 문서 120개를 연결한다. 홈서버·AWS 실행 파일과 공통 역할을 구분하며 아직 작성하지 않은 서비스의 문서는 포함하지 않는다.

## 1:1 대응 규칙

- 소스: `srcs/ansible/<상대경로>`
- 대응 문서: `docs/conf-routing/ansibel/kafka/files/<상대경로>.md`
- 원본 확장자를 유지하고 `.md`를 덧붙인다. 예를 들어 `README.md`는 `README.md.md`다.
- 각 문서는 소스 링크, 역할, 입력·기본값, 처리·연결, 확인할 조건을 설명한다.
- 파일 추가·이동·삭제 시 아래 목록과 [묶음 README](../conf-routing/ansibel/kafka/README.md)를 함께 갱신한다.

## 파일별 연결

| 소스 | 대응 문서 | 역할 |
| --- | --- | --- |
| [.gitignore](../../srcs/ansible/.gitignore) | [문서](../conf-routing/ansibel/kafka/files/.gitignore.md) | 로컬 실행 자료의 Git 제외 규칙 |
| [ansible.cfg](../../srcs/ansible/ansible.cfg) | [문서](../conf-routing/ansibel/kafka/files/ansible.cfg.md) | 기존 루트 경로의 Ansible 실행 설정 |
| [home-server/ansible.cfg](../../srcs/ansible/home-server/ansible.cfg) | [문서](../conf-routing/ansibel/kafka/files/home-server/ansible.cfg.md) | 홈서버 전용 실행 설정 |
| [home-server/inventory/group_vars/all.yml](../../srcs/ansible/home-server/inventory/group_vars/all.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/group_vars/all.yml.md) | 홈서버 공통 SSH 접속 입력 |
| [home-server/inventory/group_vars/kafka.yml](../../srcs/ansible/home-server/inventory/group_vars/kafka.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/group_vars/kafka.yml.md) | 홈서버 Kafka 환경값 |
| [home-server/inventory/hosts.yml](../../srcs/ansible/home-server/inventory/hosts.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/hosts.yml.md) | 홈서버 서비스별 대상 그룹 |
| [home-server/kafka.yml](../../srcs/ansible/home-server/kafka.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/kafka.yml.md) | 홈서버 Kafka 구축과 순차 적용 |
| [home-server/README.md](../../srcs/ansible/home-server/README.md) | [문서](../conf-routing/ansibel/kafka/files/home-server/README.md.md) | 홈서버 실행과 필수 입력 안내 |
| [home-server/site.yml](../../srcs/ansible/home-server/site.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/site.yml.md) | 서비스 실행을 모으는 홈서버 진입점 |
| [home-server/verify-game-access.yml](../../srcs/ansible/home-server/verify-game-access.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/verify-game-access.yml.md) | 게임 서버에서 브로커 TCP 접속 검사 |
| [home-server/verify-kafka.yml](../../srcs/ansible/home-server/verify-kafka.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/verify-kafka.yml.md) | 설치 없이 Kafka를 검증하는 진입점 |
| [import-manifest.json](../../srcs/ansible/import-manifest.json) | [문서](../conf-routing/ansibel/kafka/files/import-manifest.json.md) | 최초 Kafka 가져오기 출처 기록 |
| [inventory/hosts.example.yml](../../srcs/ansible/inventory/hosts.example.yml) | [문서](../conf-routing/ansibel/kafka/files/inventory/hosts.example.yml.md) | 별도 환경용 3노드 인벤토리 예시 |
| [kafka.yml](../../srcs/ansible/kafka.yml) | [문서](../conf-routing/ansibel/kafka/files/kafka.yml.md) | 기존 경로의 Kafka 실행 연결 |
| [README.md](../../srcs/ansible/README.md) | [문서](../conf-routing/ansibel/kafka/files/README.md.md) | Kafka 코드의 전체 실행 안내 |
| [requirements.txt](../../srcs/ansible/requirements.txt) | [문서](../conf-routing/ansibel/kafka/files/requirements.txt.md) | 관리 PC의 Ansible 의존성 |
| [roles/java/defaults/main.yml](../../srcs/ansible/roles/java/defaults/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/defaults/main.yml.md) | Java 역할 공통 입력 |
| [roles/java/tasks/install.yml](../../srcs/ansible/roles/java/tasks/install.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/tasks/install.yml.md) | 준비된 Java 설정의 내부 설치 작업 |
| [roles/java/tasks/main.yml](../../srcs/ansible/roles/java/tasks/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/tasks/main.yml.md) | Java 준비·설치·검증 연결 |
| [roles/java/tasks/prepare.yml](../../srcs/ansible/roles/java/tasks/prepare.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/tasks/prepare.yml.md) | Java 독립 준비와 환경 검사 |
| [roles/java/tasks/verify-runtime.yml](../../srcs/ansible/roles/java/tasks/verify-runtime.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/tasks/verify-runtime.yml.md) | 준비된 Java 실행 파일의 내부 검증 |
| [roles/java/tasks/verify.yml](../../srcs/ansible/roles/java/tasks/verify.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/tasks/verify.yml.md) | 정확한 Java 실행 파일과 버전 검증 |
| [roles/java/vars/amazon.yml](../../srcs/ansible/roles/java/vars/amazon.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/vars/amazon.yml.md) | 기존 Amazon Linux 지원용 Java 변수 |
| [roles/java/vars/ubuntu.yml](../../srcs/ansible/roles/java/vars/ubuntu.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/java/vars/ubuntu.yml.md) | Ubuntu OpenJDK 패키지·경로 |
| [roles/kafka/defaults/main.yml](../../srcs/ansible/roles/kafka/defaults/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/defaults/main.yml.md) | Kafka 공통 기본값과 검증 옵션 |
| [roles/kafka/meta/main.yml](../../srcs/ansible/roles/kafka/meta/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/meta/main.yml.md) | Kafka 역할의 자동 의존성 선언 |
| [roles/kafka/tasks/apply.yml](../../srcs/ansible/roles/kafka/tasks/apply.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/apply.yml.md) | 한 노드씩 설정 변경 적용 |
| [roles/kafka/tasks/bootstrap.yml](../../srcs/ansible/roles/kafka/tasks/bootstrap.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/bootstrap.yml.md) | 동적 KRaft 최초 구성과 재실행 |
| [roles/kafka/tasks/configure.yml](../../srcs/ansible/roles/kafka/tasks/configure.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/configure.yml.md) | Kafka 설정·서비스 생성과 적용 필요 상태 보존 |
| [roles/kafka/tasks/health.yml](../../srcs/ansible/roles/kafka/tasks/health.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/health.yml.md) | 컨트롤러 quorum과 메타데이터 복제 검증 |
| [roles/kafka/tasks/inspect.yml](../../srcs/ansible/roles/kafka/tasks/inspect.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/inspect.yml.md) | 기존 데이터와 초기 기록 조사 |
| [roles/kafka/tasks/install.yml](../../srcs/ansible/roles/kafka/tasks/install.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/install.yml.md) | Kafka 사용자·경로·배포 파일 설치 |
| [roles/kafka/tasks/main.yml](../../srcs/ansible/roles/kafka/tasks/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/main.yml.md) | Kafka 구축 단계 연결 |
| [roles/kafka/tasks/prepare-runtime.yml](../../srcs/ansible/roles/kafka/tasks/prepare-runtime.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/prepare-runtime.yml.md) | 검증된 Kafka 입력의 실행 변수 준비 |
| [roles/kafka/tasks/prepare.yml](../../srcs/ansible/roles/kafka/tasks/prepare.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/prepare.yml.md) | Kafka 공통 변수와 실행 환경 준비 |
| [roles/kafka/tasks/provision.yml](../../srcs/ansible/roles/kafka/tasks/provision.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/provision.yml.md) | 준비와 상태 검사를 마친 Kafka 내부 구축 |
| [roles/kafka/tasks/service.yml](../../srcs/ansible/roles/kafka/tasks/service.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/service.yml.md) | 최초 기동과 외부 전달 포트 대기 |
| [roles/kafka/tasks/smoke.yml](../../srcs/ansible/roles/kafka/tasks/smoke.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/smoke.yml.md) | 선택적 임시 토픽 송수신 검증 |
| [roles/kafka/tasks/validate-state.yml](../../srcs/ansible/roles/kafka/tasks/validate-state.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/validate-state.yml.md) | 보존된 초기 기록과 메타데이터 대조 |
| [roles/kafka/tasks/validate.yml](../../srcs/ansible/roles/kafka/tasks/validate.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/validate.yml.md) | 원격 연결 전 입력 계약 검사 |
| [roles/kafka/tasks/verify.yml](../../srcs/ansible/roles/kafka/tasks/verify.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/verify.yml.md) | Kafka 버전과 외부 API 검증 |
| [roles/kafka/tasks/wait.yml](../../srcs/ansible/roles/kafka/tasks/wait.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/tasks/wait.yml.md) | 외부 브로커·컨트롤러 포트 응답 대기 |
| [roles/kafka/templates/kafka.service.j2](../../srcs/ansible/roles/kafka/templates/kafka.service.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/templates/kafka.service.j2.md) | Kafka systemd 서비스 템플릿 |
| [roles/kafka/templates/log4j2.yaml.j2](../../srcs/ansible/roles/kafka/templates/log4j2.yaml.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/templates/log4j2.yaml.j2.md) | Kafka 파일 로그 설정 |
| [roles/kafka/templates/server.properties.j2](../../srcs/ansible/roles/kafka/templates/server.properties.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/kafka/templates/server.properties.j2.md) | 동적 KRaft 서버 설정 템플릿 |
| [roles/pkg/tasks/apt_repo.yml](../../srcs/ansible/roles/pkg/tasks/apt_repo.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/pkg/tasks/apt_repo.yml.md) | 공통 APT 저장소 등록 보조 |
| [roles/pkg/tasks/install.yml](../../srcs/ansible/roles/pkg/tasks/install.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/pkg/tasks/install.yml.md) | 공통 패키지 설치 작업 |
| [tests/contracts.yml](../../srcs/ansible/tests/contracts.yml) | [문서](../conf-routing/ansibel/kafka/files/tests/contracts.yml.md) | Kafka 입력·템플릿·초기 기록 계약 검사 |
| [tests/inventory.yml](../../srcs/ansible/tests/inventory.yml) | [문서](../conf-routing/ansibel/kafka/files/tests/inventory.yml.md) | 로컬 계약 검사용 가상 노드 목록 |
| [tests/manifest.yml](../../srcs/ansible/tests/manifest.yml) | [문서](../conf-routing/ansibel/kafka/files/tests/manifest.yml.md) | 로컬 검사용 초기 구성 명세 |

## PostgreSQL 및 환경별 실행 파일

| 소스 | 대응 문서 | 역할 |
| --- | --- | --- |
| [aws/README.md](../../srcs/ansible/aws/README.md) | [문서](../conf-routing/ansibel/kafka/files/aws/README.md.md) | AWS PostgreSQL 실행·환경 설정 |
| [aws/ansible.cfg](../../srcs/ansible/aws/ansible.cfg) | [문서](../conf-routing/ansibel/kafka/files/aws/ansible.cfg.md) | AWS PostgreSQL 실행·환경 설정 |
| [aws/inventory/group_vars/postgresql_stack.yml](../../srcs/ansible/aws/inventory/group_vars/postgresql_stack.yml) | [문서](../conf-routing/ansibel/kafka/files/aws/inventory/group_vars/postgresql_stack.yml.md) | AWS PostgreSQL 실행·환경 설정 |
| [aws/inventory/hosts.example.yml](../../srcs/ansible/aws/inventory/hosts.example.yml) | [문서](../conf-routing/ansibel/kafka/files/aws/inventory/hosts.example.yml.md) | AWS PostgreSQL 실행·환경 설정 |
| [aws/inventory/secrets.example.yml](../../srcs/ansible/aws/inventory/secrets.example.yml) | [문서](../conf-routing/ansibel/kafka/files/aws/inventory/secrets.example.yml.md) | AWS PostgreSQL 실행·환경 설정 |
| [aws/postgresql.yml](../../srcs/ansible/aws/postgresql.yml) | [문서](../conf-routing/ansibel/kafka/files/aws/postgresql.yml.md) | AWS PostgreSQL 실행·환경 설정 |
| [aws/verify-postgresql.yml](../../srcs/ansible/aws/verify-postgresql.yml) | [문서](../conf-routing/ansibel/kafka/files/aws/verify-postgresql.yml.md) | AWS PostgreSQL 실행·환경 설정 |
| [home-server/inventory/group_vars/postgresql_stack.yml](../../srcs/ansible/home-server/inventory/group_vars/postgresql_stack.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/group_vars/postgresql_stack.yml.md) | 홈서버 PostgreSQL 실행·환경 설정 |
| [home-server/inventory/host_vars/home-node-201.yml](../../srcs/ansible/home-server/inventory/host_vars/home-node-201.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/host_vars/home-node-201.yml.md) | 201번에서 관측한 PostgreSQL 복제 허용 출발지 |
| [home-server/inventory/host_vars/home-node-202.yml](../../srcs/ansible/home-server/inventory/host_vars/home-node-202.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/host_vars/home-node-202.yml.md) | 202번에서 관측한 PostgreSQL 복제 허용 출발지 |
| [home-server/inventory/host_vars/home-node-203.yml](../../srcs/ansible/home-server/inventory/host_vars/home-node-203.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/host_vars/home-node-203.yml.md) | 203번에서 관측한 PostgreSQL 복제 허용 출발지 |
| [home-server/inventory/secrets.example.yml](../../srcs/ansible/home-server/inventory/secrets.example.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/inventory/secrets.example.yml.md) | 홈서버 PostgreSQL 실행·환경 설정 |
| [home-server/postgresql.yml](../../srcs/ansible/home-server/postgresql.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/postgresql.yml.md) | 홈서버 PostgreSQL 실행·환경 설정 |
| [home-server/verify-game-postgresql-access.yml](../../srcs/ansible/home-server/verify-game-postgresql-access.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/verify-game-postgresql-access.yml.md) | 홈서버 PostgreSQL 실행·환경 설정 |
| [home-server/verify-postgresql.yml](../../srcs/ansible/home-server/verify-postgresql.yml) | [문서](../conf-routing/ansibel/kafka/files/home-server/verify-postgresql.yml.md) | 홈서버 PostgreSQL 실행·환경 설정 |
| [playbooks/postgresql-preflight.yml](../../srcs/ansible/playbooks/postgresql-preflight.yml) | [문서](../conf-routing/ansibel/kafka/files/playbooks/postgresql-preflight.yml.md) | PostgreSQL 전체 순서·사전 검사·검증 |
| [playbooks/postgresql.yml](../../srcs/ansible/playbooks/postgresql.yml) | [문서](../conf-routing/ansibel/kafka/files/playbooks/postgresql.yml.md) | PostgreSQL 전체 순서·사전 검사·검증 |
| [playbooks/verify-postgresql.yml](../../srcs/ansible/playbooks/verify-postgresql.yml) | [문서](../conf-routing/ansibel/kafka/files/playbooks/verify-postgresql.yml.md) | PostgreSQL 전체 순서·사전 검사·검증 |
| [roles/etcd/defaults/main.yml](../../srcs/ansible/roles/etcd/defaults/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/defaults/main.yml.md) | etcd 역할의 defaults/main.yml |
| [roles/etcd/tasks/apply.yml](../../srcs/ansible/roles/etcd/tasks/apply.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/apply.yml.md) | etcd 역할의 tasks/apply.yml |
| [roles/etcd/tasks/configure.yml](../../srcs/ansible/roles/etcd/tasks/configure.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/configure.yml.md) | etcd 역할의 tasks/configure.yml |
| [roles/etcd/tasks/health.yml](../../srcs/ansible/roles/etcd/tasks/health.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/health.yml.md) | etcd 역할의 tasks/health.yml |
| [roles/etcd/tasks/inspect.yml](../../srcs/ansible/roles/etcd/tasks/inspect.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/inspect.yml.md) | etcd 역할의 tasks/inspect.yml |
| [roles/etcd/tasks/install.yml](../../srcs/ansible/roles/etcd/tasks/install.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/install.yml.md) | etcd 역할의 tasks/install.yml |
| [roles/etcd/tasks/main.yml](../../srcs/ansible/roles/etcd/tasks/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/main.yml.md) | etcd 역할의 tasks/main.yml |
| [roles/etcd/tasks/prepare.yml](../../srcs/ansible/roles/etcd/tasks/prepare.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/prepare.yml.md) | etcd 역할의 tasks/prepare.yml |
| [roles/etcd/tasks/record.yml](../../srcs/ansible/roles/etcd/tasks/record.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/record.yml.md) | etcd 역할의 tasks/record.yml |
| [roles/etcd/tasks/start.yml](../../srcs/ansible/roles/etcd/tasks/start.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/start.yml.md) | etcd 역할의 tasks/start.yml |
| [roles/etcd/tasks/validate.yml](../../srcs/ansible/roles/etcd/tasks/validate.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/validate.yml.md) | etcd 역할의 tasks/validate.yml |
| [roles/etcd/tasks/verify.yml](../../srcs/ansible/roles/etcd/tasks/verify.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/tasks/verify.yml.md) | etcd 역할의 tasks/verify.yml |
| [roles/etcd/templates/etcd.service.j2](../../srcs/ansible/roles/etcd/templates/etcd.service.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/templates/etcd.service.j2.md) | etcd 역할의 templates/etcd.service.j2 |
| [roles/etcd/templates/etcd.yml.j2](../../srcs/ansible/roles/etcd/templates/etcd.yml.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/etcd/templates/etcd.yml.j2.md) | etcd 역할의 templates/etcd.yml.j2 |
| [roles/haproxy/defaults/main.yml](../../srcs/ansible/roles/haproxy/defaults/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/defaults/main.yml.md) | haproxy 역할의 defaults/main.yml |
| [roles/haproxy/tasks/configure.yml](../../srcs/ansible/roles/haproxy/tasks/configure.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/tasks/configure.yml.md) | haproxy 역할의 tasks/configure.yml |
| [roles/haproxy/tasks/inspect.yml](../../srcs/ansible/roles/haproxy/tasks/inspect.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/tasks/inspect.yml.md) | haproxy 역할의 tasks/inspect.yml |
| [roles/haproxy/tasks/install.yml](../../srcs/ansible/roles/haproxy/tasks/install.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/tasks/install.yml.md) | haproxy 역할의 tasks/install.yml |
| [roles/haproxy/tasks/main.yml](../../srcs/ansible/roles/haproxy/tasks/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/tasks/main.yml.md) | haproxy 역할의 tasks/main.yml |
| [roles/haproxy/tasks/service.yml](../../srcs/ansible/roles/haproxy/tasks/service.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/tasks/service.yml.md) | haproxy 역할의 tasks/service.yml |
| [roles/haproxy/tasks/validate.yml](../../srcs/ansible/roles/haproxy/tasks/validate.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/tasks/validate.yml.md) | haproxy 역할의 tasks/validate.yml |
| [roles/haproxy/tasks/verify.yml](../../srcs/ansible/roles/haproxy/tasks/verify.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/tasks/verify.yml.md) | haproxy 역할의 tasks/verify.yml |
| [roles/haproxy/templates/haproxy.cfg.j2](../../srcs/ansible/roles/haproxy/templates/haproxy.cfg.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/templates/haproxy.cfg.j2.md) | haproxy 역할의 templates/haproxy.cfg.j2 |
| [roles/haproxy/templates/haproxy.service.j2](../../srcs/ansible/roles/haproxy/templates/haproxy.service.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/haproxy/templates/haproxy.service.j2.md) | haproxy 역할의 templates/haproxy.service.j2 |
| [roles/patroni/defaults/main.yml](../../srcs/ansible/roles/patroni/defaults/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/defaults/main.yml.md) | patroni 역할의 defaults/main.yml |
| [roles/patroni/files/requirements.txt](../../srcs/ansible/roles/patroni/files/requirements.txt) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/files/requirements.txt.md) | patroni 역할의 files/requirements.txt |
| [roles/patroni/tasks/apply.yml](../../srcs/ansible/roles/patroni/tasks/apply.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/apply.yml.md) | patroni 역할의 tasks/apply.yml |
| [roles/patroni/tasks/configure.yml](../../srcs/ansible/roles/patroni/tasks/configure.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/configure.yml.md) | patroni 역할의 tasks/configure.yml |
| [roles/patroni/tasks/dcs-check.yml](../../srcs/ansible/roles/patroni/tasks/dcs-check.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/dcs-check.yml.md) | patroni 역할의 tasks/dcs-check.yml |
| [roles/patroni/tasks/dynamic.yml](../../srcs/ansible/roles/patroni/tasks/dynamic.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/dynamic.yml.md) | patroni 역할의 tasks/dynamic.yml |
| [roles/patroni/tasks/health.yml](../../srcs/ansible/roles/patroni/tasks/health.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/health.yml.md) | patroni 역할의 tasks/health.yml |
| [roles/patroni/tasks/inspect.yml](../../srcs/ansible/roles/patroni/tasks/inspect.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/inspect.yml.md) | patroni 역할의 tasks/inspect.yml |
| [roles/patroni/tasks/install.yml](../../srcs/ansible/roles/patroni/tasks/install.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/install.yml.md) | patroni 역할의 tasks/install.yml |
| [roles/patroni/tasks/prepare.yml](../../srcs/ansible/roles/patroni/tasks/prepare.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/prepare.yml.md) | patroni 역할의 tasks/prepare.yml |
| [roles/patroni/tasks/record.yml](../../srcs/ansible/roles/patroni/tasks/record.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/record.yml.md) | patroni 역할의 tasks/record.yml |
| [roles/patroni/tasks/service.yml](../../srcs/ansible/roles/patroni/tasks/service.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/service.yml.md) | patroni 역할의 tasks/service.yml |
| [roles/patroni/tasks/validate.yml](../../srcs/ansible/roles/patroni/tasks/validate.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/validate.yml.md) | patroni 역할의 tasks/validate.yml |
| [roles/patroni/tasks/verify.yml](../../srcs/ansible/roles/patroni/tasks/verify.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/tasks/verify.yml.md) | patroni 역할의 tasks/verify.yml |
| [roles/patroni/templates/patroni.service.j2](../../srcs/ansible/roles/patroni/templates/patroni.service.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/templates/patroni.service.j2.md) | patroni 역할의 templates/patroni.service.j2 |
| [roles/patroni/templates/patroni.yml.j2](../../srcs/ansible/roles/patroni/templates/patroni.yml.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/templates/patroni.yml.j2.md) | patroni 역할의 templates/patroni.yml.j2 |
| [roles/postgresql/defaults/main.yml](../../srcs/ansible/roles/postgresql/defaults/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/postgresql/defaults/main.yml.md) | postgresql 역할의 defaults/main.yml |
| [roles/postgresql/tasks/inspect.yml](../../srcs/ansible/roles/postgresql/tasks/inspect.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/postgresql/tasks/inspect.yml.md) | postgresql 역할의 tasks/inspect.yml |
| [roles/postgresql/tasks/install.yml](../../srcs/ansible/roles/postgresql/tasks/install.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/postgresql/tasks/install.yml.md) | postgresql 역할의 tasks/install.yml |
| [roles/postgresql/tasks/main.yml](../../srcs/ansible/roles/postgresql/tasks/main.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/postgresql/tasks/main.yml.md) | postgresql 역할의 tasks/main.yml |
| [roles/postgresql/tasks/validate.yml](../../srcs/ansible/roles/postgresql/tasks/validate.yml) | [문서](../conf-routing/ansibel/kafka/files/roles/postgresql/tasks/validate.yml.md) | postgresql 역할의 tasks/validate.yml |
| [tests/postgresql-contracts.yml](../../srcs/ansible/tests/postgresql-contracts.yml) | [문서](../conf-routing/ansibel/kafka/files/tests/postgresql-contracts.yml.md) | 환경 분리 및 입력·템플릿 검사 |
| [tests/postgresql-inventory.yml](../../srcs/ansible/tests/postgresql-inventory.yml) | [문서](../conf-routing/ansibel/kafka/files/tests/postgresql-inventory.yml.md) | 환경 분리 및 입력·템플릿 검사 |

## 실행과 확인

[실행 안내](../../srcs/ansible/README.md) · [홈서버 실행 안내](../../srcs/ansible/home-server/README.md) · [AWS 실행 안내](../../srcs/ansible/aws/README.md) · [Kafka 검증](kafka-validation.md) · [PostgreSQL 검증](postgresql-validation.md) · [통합 라우팅](../conf-routing/ROUTING-README.md)

파일 대응·링크 검사는 문서 구조에 대한 확인이다. 실제 서버 구축·메시지 송수신·장애 복구는 별도 실행 검증이 필요하다. `import-manifest.json`은 최초 가져오기 당시 기록으로, 현재 수정된 소스의 해시 목록이 아니다.

## 현재 PostgreSQL 실행 환경 반영 파일 (2026-11-08)

| 소스 | 대응 문서 |
| --- | --- |
| [.gitattributes](../../srcs/ansible/.gitattributes) | [문서](../conf-routing/ansibel/kafka/files/.gitattributes.md) |
| [roles/patroni/files/standby-slots-sync](../../srcs/ansible/roles/patroni/files/standby-slots-sync) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/files/standby-slots-sync.md) |
| [roles/patroni/templates/pg-slotsync.j2](../../srcs/ansible/roles/patroni/templates/pg-slotsync.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/templates/pg-slotsync.j2.md) |
| [roles/patroni/templates/slotsync.env.j2](../../srcs/ansible/roles/patroni/templates/slotsync.env.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/templates/slotsync.env.j2.md) |
| [roles/patroni/templates/pg-slotsync.service.j2](../../srcs/ansible/roles/patroni/templates/pg-slotsync.service.j2) | [문서](../conf-routing/ansibel/kafka/files/roles/patroni/templates/pg-slotsync.service.j2.md) |
