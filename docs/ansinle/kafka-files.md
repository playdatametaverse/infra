# Kafka Ansible 파일 지도

`srcs/ansible/`의 현재 파일 20개에 대해 파일별 라우팅 문서 20개를 작성했다. 숨김 파일과 README·의존성·가져오기 기록도 포함한다.

## 1:1 대응 규칙

- 소스: `srcs/ansible/<상대경로>`
- 대응 문서: `docs/ansinle/kafka-routing/<상대경로>.md`
- 원본 확장자를 유지하고 `.md`를 덧붙인다. 예를 들어 `README.md`는 `README.md.md`, `.gitignore`는 `.gitignore.md`에 대응한다.
- 각 문서는 소스 링크, 역할, 입력·기본값, 처리·연결, 확인할 조건을 설명한다.
- 이 파일은 전체 목록이며 1:1 문서 수에 포함하지 않는다. 검증 기록과 통합 라우팅도 별도 안내 문서다.
- 파일 추가·이동·삭제 시 대응 문서와 이 목록도 함께 갱신한다. 아직 없는 PostgreSQL 파일의 문서는 만들지 않았다.

## 진입점·설정·안내

| 소스 파일 | 1:1 대응 문서 | 역할 |
| --- | --- | --- |
| [README.md](../../srcs/ansible/README.md) | [README.md.md](kafka-routing/README.md.md) | 실행 안내 |
| [.gitignore](../../srcs/ansible/.gitignore) | [.gitignore.md](kafka-routing/.gitignore.md) | 로컬 파일 제외 패턴 |
| [ansible.cfg](../../srcs/ansible/ansible.cfg) | [ansible.cfg.md](kafka-routing/ansible.cfg.md) | Ansible 실행 설정 |
| [kafka.yml](../../srcs/ansible/kafka.yml) | [kafka.yml.md](kafka-routing/kafka.yml.md) | Kafka 실행 진입점 |
| [inventory/hosts.example.yml](../../srcs/ansible/inventory/hosts.example.yml) | [inventory/hosts.example.yml.md](kafka-routing/inventory/hosts.example.yml.md) | 3노드 인벤토리 예시 |
| [requirements.txt](../../srcs/ansible/requirements.txt) | [requirements.txt.md](kafka-routing/requirements.txt.md) | 컨트롤 노드 의존성 |
| [import-manifest.json](../../srcs/ansible/import-manifest.json) | [import-manifest.json.md](kafka-routing/import-manifest.json.md) | 원본 추적 기록 |

## Kafka 역할

| 소스 파일 | 1:1 대응 문서 | 역할 |
| --- | --- | --- |
| [roles/kafka/defaults/main.yml](../../srcs/ansible/roles/kafka/defaults/main.yml) | [roles/kafka/defaults/main.yml.md](kafka-routing/roles/kafka/defaults/main.yml.md) | Kafka 기본 변수 |
| [roles/kafka/meta/main.yml](../../srcs/ansible/roles/kafka/meta/main.yml) | [roles/kafka/meta/main.yml.md](kafka-routing/roles/kafka/meta/main.yml.md) | Java 의존성 |
| [roles/kafka/tasks/main.yml](../../srcs/ansible/roles/kafka/tasks/main.yml) | [roles/kafka/tasks/main.yml.md](kafka-routing/roles/kafka/tasks/main.yml.md) | Kafka 설치와 클러스터 구성 |
| [roles/kafka/tasks/verify.yml](../../srcs/ansible/roles/kafka/tasks/verify.yml) | [roles/kafka/tasks/verify.yml.md](kafka-routing/roles/kafka/tasks/verify.yml.md) | Kafka 설치 후 동작 검사 |
| [roles/kafka/templates/server.properties.j2](../../srcs/ansible/roles/kafka/templates/server.properties.j2) | [roles/kafka/templates/server.properties.j2.md](kafka-routing/roles/kafka/templates/server.properties.j2.md) | Kafka 서버 설정 템플릿 |
| [roles/kafka/templates/kafka.service.j2](../../srcs/ansible/roles/kafka/templates/kafka.service.j2) | [roles/kafka/templates/kafka.service.j2.md](kafka-routing/roles/kafka/templates/kafka.service.j2.md) | Kafka systemd unit |
| [roles/kafka/templates/log4j2.yaml.j2](../../srcs/ansible/roles/kafka/templates/log4j2.yaml.j2) | [roles/kafka/templates/log4j2.yaml.j2.md](kafka-routing/roles/kafka/templates/log4j2.yaml.j2.md) | Kafka 로그 설정 |

## Java 역할

| 소스 파일 | 1:1 대응 문서 | 역할 |
| --- | --- | --- |
| [roles/java/defaults/main.yml](../../srcs/ansible/roles/java/defaults/main.yml) | [roles/java/defaults/main.yml.md](kafka-routing/roles/java/defaults/main.yml.md) | Java 기본 경로 |
| [roles/java/tasks/main.yml](../../srcs/ansible/roles/java/tasks/main.yml) | [roles/java/tasks/main.yml.md](kafka-routing/roles/java/tasks/main.yml.md) | Java 설치 작업 |
| [roles/java/vars/ubuntu.yml](../../srcs/ansible/roles/java/vars/ubuntu.yml) | [roles/java/vars/ubuntu.yml.md](kafka-routing/roles/java/vars/ubuntu.yml.md) | Ubuntu Java 패키지 변수 |
| [roles/java/vars/amazon.yml](../../srcs/ansible/roles/java/vars/amazon.yml) | [roles/java/vars/amazon.yml.md](kafka-routing/roles/java/vars/amazon.yml.md) | Amazon Linux Java 패키지 변수 |

## 패키지 역할

| 소스 파일 | 1:1 대응 문서 | 역할 |
| --- | --- | --- |
| [roles/pkg/tasks/apt_repo.yml](../../srcs/ansible/roles/pkg/tasks/apt_repo.yml) | [roles/pkg/tasks/apt_repo.yml.md](kafka-routing/roles/pkg/tasks/apt_repo.yml.md) | APT 저장소 등록 작업 |
| [roles/pkg/tasks/install.yml](../../srcs/ansible/roles/pkg/tasks/install.yml) | [roles/pkg/tasks/install.yml.md](kafka-routing/roles/pkg/tasks/install.yml.md) | 공통 패키지 설치 작업 |

## 실행과 검증

[실행 안내](../../srcs/ansible/README.md) · [검증 기록](kafka-validation.md) · [통합 라우팅](../conf-routing/ROUTING-README.md)

파일 대응 및 링크 검사는 문서의 구조를 검증한다. 자연어 역할 설명이나 실제 클러스터 정상 동작을 자동으로 증명하지 않는다. 이번 문서 작업에서 Ansible 실행 파일과 설정은 수정하지 않았다.
