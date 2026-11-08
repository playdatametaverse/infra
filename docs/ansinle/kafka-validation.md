# Kafka Ansible 가져오기 검증

확인일: 2026-11-04. 대상은 `srcs/ansible`이며 실제 서버 배포는 수행하지 않았다.

| 검사 | 결과 |
| --- | --- |
| 원본 파일 SHA256 | 역할 13개 파일 + requirements.txt, 총 14개 일치 |
| 실행 환경 | 기존 WSL 가상환경의 Ansible 14.4.0 / ansible-core 2.21.5 |
| 인벤토리 | kafka-1·kafka-2·kafka-3의 3노드 그룹 확인 |
| kafka.yml syntax-check | 통과 |
| list-tasks | Java 의존성과 Kafka 설치·검증 작업 연결 확인 |
| Jinja 템플릿 | 세 노드 각각 node.id·voters·advertised.listeners·systemd 명령·로그 파일 렌더링 검사 통과 |
| 사전검사 — 정상 3노드 | 통과 |
| 사전검사 — 2노드 | 의도대로 거부 |
| 사전검사 — 일부 노드만 limit | 의도대로 거부 |
| 사전검사 — 문서용 주소 | 의도대로 거부 |

템플릿 검사는 localhost에서 문자열만 생성했다(changed=0). 사전검사는 임시 인벤토리에서 gather_facts와 역할 실행 없이 assert 작업만 실행했다. 임시 검사 파일은 검사 후 정리했다. 첫 템플릿 검사에서 검사 자체는 모두 통과했지만 Windows 파이프의 마지막 CR 문자로 셸 종료 줄에 오류가 발생했으며, 후속 검사는 줄 끝 처리를 보정해 종료 코드 0으로 완료했다.

원본 버전·URL·해시는 보존했다. 실제 다운로드, 원격 SSH·sudo, Java/Kafka 설치, 서비스 기동, 메시지 송수신, 장애 복구, WSL 네트워크와 방화벽 적용은 이번 검증 범위가 아니다. Python·PowerShell 소스 파일을 추가·수정하지 않았다.

작업 전후 C:/database에 Git 저장소가 없으므로 HEAD·Git diff·untracked 판정·스테이징·커밋을 수행할 수 없다. 기존 Windows 설치 소스는 변경하지 않았고, 통합 라우팅과 AGENTS.md의 빈 폴더 안내만 현재 상태에 맞췄다.

## 후속 작업: 파일별 라우팅 문서 1:1 대응

2026-11-04에 Kafka Ansible 파일별 문서를 작성했다. 소스의 상대경로와 확장자를 유지하고 `.md`를 덧붙여 docs/ansinle/kafka-routing 아래에 배치했다. 파일 지도와 통합 라우팅도 연결했다.

| 검사 | 결과 |
| --- | --- |
| 실제 소스 파일 ↔ 대응 문서 | 20개 ↔ 20개 |
| 누락·대응 소스 없는 문서 | 각각 0개 |
| 각 대응 문서의 파일 지도 등록 | 정확히 한 번씩 등록 |
| 각 문서의 소스 표기와 설명 항목 | 소스 표기 1개, 역할·입력·흐름·조건 항목 확인 |
| 파일별 문서·파일 지도·통합 라우팅의 상대 링크 | 113개 확인, 깨진 링크 0개 |
| 문서 작업 전후 소스 SHA256 | 20개 전부 동일 |

후속 작업은 문서만 변경했다. 위 가져오기 당시의 Ansible 실행 검사를 이번 문서 작업에서 다시 실행한 것은 아니다. 구조·링크 검사는 자연어 설명의 의미 전체를 자동 증명하지 않는다. Git 저장소가 없는 상태도 동일하다.

## 후속 구현: 홈서버 동적 KRaft

확인일: 2026-11-04. 동적 KRaft combined 3노드, Kafka 4.3.1, Java 21, TLS·SASL 없는 PLAINTEXT를 구현 기준으로 삼았다. 홈서버 진입점과 공통 역할을 분리하고 수신·광고 주소를 구분했다. 이 절은 위의 가져오기 당시 검사와 별도다.

작업 시작 기준은 브랜치 `infra;#1`, HEAD `d72b0c10b4a63061c33d8521eeccf1c5a9eb52e3`다. 기존 스테이징 문서 변경을 유지하면서 Kafka 소스와 관련 문서를 수정했다. Python·PowerShell 소스 파일은 추가·수정하지 않았다. YAML/Jinja는 실제 Ansible 실행과 템플릿 렌더링으로 검사했다.

| 검사 | 결과와 범위 |
| --- | --- |
| YAML·Ansible 문법 | 구축·site·상태 검증·게임 접속 검증·기존 경로 진입점 5개 통과 |
| 입력·템플릿·기록 계약 | 17개 사례의 예상 성공·거부 확인. 정상/빈 메타데이터, 필수값 누락, ID 중복, Windows 경로, 포트·heap 소수값, manifest·메타데이터·완료 기록 불일치, 2노드·부분 limit 포함 |
| 수신·광고 주소 | WSL 9092·9093과 Windows 9097·9098, 명시적 node.id 및 동적 bootstrap 목록 렌더링 확인 |
| Java 역할 | Ubuntu amd64/arm64·Amazon amd64 경로 입력, 설치 없는 독립 검증과 버전 불일치 거부 확인 |
| Kafka 배포 파일 | 로컬 캐시 135852628바이트의 SHA512가 공식 배포 해시 및 코드 값과 일치 |
| 실제 저장소 초기화 | /tmp의 3개 데이터 경로에서 실제 Kafka CLI 포맷과 보존 기록 확인 |
| 최초 포맷 중단·재개 | 세 번째 노드의 format을 의도적으로 실패시킨 뒤 재실행. 처음 보존한 cluster/node/directory ID 그대로 재개 성공 |
| 저장소 재실행 | 초기화 완료 기록이 있는 세 노드 모두 changed=0, 식별자 보존 |
| 데이터 보호 | 빈 메타데이터, 관리 기록 없는 기존 데이터, 초기화 완료 이후 데이터 유실, 빈 완료 기록을 변경 없이 거부 |
| 실제 로컬 3노드 | 서로 다른 수신·광고 포트와 TCP 전달기로 quorum·광고 endpoint·복제 상태 확인 |
| 메시지 검증 | RF3·ISR3, acks=all 발행·수신, UUID 전용 토픽 삭제. Ansible ok=26 changed=3 failed=0 |
| 조회 전용 검증 | 메시지 검사 해제 시 ok=13 changed=0 failed=0. 설치·토픽 생성 없음 |
| 파일별 라우팅 | 소스 45개 ↔ 문서 45개, 누락·대응 소스 없는 문서 없음 |

로컬 동작 시험은 Ubuntu 26.04 WSL의 Java 17을 사용했다. 실제 Kafka 4.3.1 바이너리로 검사했지만 목표 환경의 Java 21 패키지 설치 검사는 아니다. 시험 프로세스는 systemd 서비스로 설치하지 않아 통합 검사에서는 health의 첫 systemd 상태 조회만 임시 복사본에서 제외했다. 실제 Windows portproxy를 대신한 로컬 TCP 전달기로 주소·포트 분리 동작을 확인했다.

시험용 Kafka 프로세스와 TCP 전달기는 종료했다. 로컬 기록은 WSL `/tmp/kafka-nat-integration-dxpc9t08/`, 저장소 검사는 `/tmp/kafka-bootstrap-check-d7sd5oso/`, 최초 포맷 중단·재개 검사는 `/tmp/kafka-first-format-resume-z8msd495/`에 있다. 계약 검사 소스는 `srcs/ansible/tests/`이며 시험용 값은 운영 설정이 아니다.

실제 `.199`·`.200`·`.201`·`.202`·`.203`에는 접속하거나 배포하지 않았다. 대상 Ubuntu 24.04의 패키지·Java 21 설치, systemd 등록·순차 재시작, Windows 전달·방화벽, 게임 접속, 운영 장애·복귀는 배포 환경에서 확인해야 한다. PostgreSQL·Connect·AWS 역할은 이번 Kafka 구현에 포함하지 않았다.

공식 [여러 초기 컨트롤러 구성](https://kafka.apache.org/43/operations/kraft/#bootstrap-with-multiple-controllers), [Kafka 4.3.1 광고 컨트롤러 주소 처리](https://github.com/apache/kafka/blob/4.3.1/core/src/main/scala/kafka/server/KafkaConfig.scala), [배포 SHA512](https://archive.apache.org/dist/kafka/4.3.1/kafka_2.13-4.3.1.tgz.sha512)를 대조했다.

## 후속 정리: 준비·검증·서비스 관리 중복 호출 제거

확인일: 2026-11-04. 같은 브랜치·HEAD에서 작업 시작 당시 스테이징된 구현을 비교 기준으로 삼았다. 기존 스테이징 내용을 유지하고, 요청한 네 군데의 중복 호출과 관련 문서만 변경했다.

입력 검사·준비를 포함하는 기존 Java main·verify 및 Kafka main·prepare 진입점은 유지했다. 상위 실행 파일은 이미 준비된 내부 작업을 직접 연결하며, 기존 데이터 검사는 Java 설치보다 먼저 수행한다. 순차 재시작 뒤에는 서비스 시작을 다시 요청하지 않고 포트 응답을 기다린다. 재시작 전후 컨트롤러·복제 검사와 초기화·데이터 보호 조건은 그대로다.

아래 횟수는 실제 서버 실행 횟수가 아니라 동일한 인벤토리로 생성한 Ansible `--list-tasks`의 변경 전후 비교다. 전체 실행에는 마지막 독립 검증도 포함한다.

| 전체 실행의 작업 | 변경 전 | 변경 후 |
| --- | ---: | ---: |
| Kafka 입력 검사 | 5 | 2 |
| Kafka 실행 환경 준비 | 3 | 2 |
| Kafka 기존 상태 검사 | 3 | 2 |
| Java 준비 | 4 | 2 |
| Java 실행 파일·버전 검증 | 2 | 2 |
| Java 패키지 설치 호출 | 1 | 1 |
| Kafka 설치 단계 호출 | 1 | 1 |

독립 `verify-kafka.yml`의 Kafka 입력 검사는 2회에서 1회로 줄었고, Java 준비·Kafka 환경 준비·기존 상태 검사는 각각 1회다. 설치 전 검사와 설치 후 검증은 서로 다른 시점이므로 유지한다.

| 검사 | 결과와 범위 |
| --- | --- |
| Ansible 문법 | 기존 경로·홈서버 구축·site·상태 검증·게임 접속 검증의 5개 진입점 통과 |
| 추출한 작업 보존 | Java 설치·실행 파일 검증, Kafka 환경 준비·구축 순서·포트 대기의 YAML 작업 내용 비교 일치. apply는 service → wait 참조 이외의 조건·작업 동일 |
| 기존 계약 검사 7개 | valid·fresh 성공. 사용자·heap 누락, meta cluster·초기화 완료 기록 불일치, 부분 limit는 의도한 assert에서 거부. 모두 changed=0 |
| Java main의 verify 태그·독립 verify | 각각 준비 1회, 설치 없이 성공, changed=0 |
| Java 버전 불일치 | 실제 Java 17에 예상 버전 21을 지정하면 버전 검사에서 거부, changed=0 |
| Java 설치 태그 | 실제 설치된 Java 17 패키지를 조회해 pkg_missing=[] 확인. APT·DNF 설치 작업 없이 changed=0 |
| 홈서버 구축 파일의 verify 태그 | 명시한 테스트 facts로 Java 준비·실행 파일 검사 성공, changed=0. Kafka 전체 검증을 뜻하지 않음 |
| 파일별 라우팅 | 소스 50개 ↔ 문서 50개, 두 파일 지도에 각각 한 번 등록. 상대 링크 400개 확인, 누락·고아 문서·깨진 링크 없음 |

초기 호출 목록 비교 스크립트는 동적 역할 호출의 작업 이름에 역할 접두사가 붙는다고 가정해 중단됐다. 실제 출력의 작업 이름으로 수정한 뒤 모든 비교와 문법 검사를 완료했다. 코드 실행 오류는 아니며 이 과정에서 설치·서비스 작업은 수행하지 않았다.

검증 기록은 WSL `/tmp/kafka-dedup-check-j8fhmqtx/`와 `/tmp/java-refactor-review-vjruil68/`에 있다. Java 실행 검사는 Ubuntu 26.04의 Java 17에서 목표 Ubuntu 24.04 facts와 Java 경로·예상 버전을 테스트 입력으로 지정했다. 실제 Java 21 설치 검사가 아니다. 홈서버 `--tags verify`는 Java 검사만 선택하며 `setup`을 실행하지 않으므로, facts가 없는 새 실행에 대한 검증 결과로 해석하지 않는다. 전체 상태 검증은 `verify-kafka.yml`을 사용한다.

이번 정리에서는 실제 홈서버 접속·배포, systemd 기동·재시작, Kafka 메시지 송수신을 수행하지 않았다. 위의 이전 구현 단계에서 기록한 3노드 동작 시험도 다시 실행하지 않았다. Python·PowerShell 소스는 추가·수정하지 않았다.

## 홈서버 Kafka 기본 힙 적용

확인일: 2026-11-05. 사용자 요청에 따라 홈서버 인벤토리의 kafka_heap_mb를 null에서 1024로 변경했다. [Kafka 4.3.1 공식 실행 스크립트](https://github.com/apache/kafka/blob/4.3.1/bin/kafka-server-start.sh)의 기본값은 -Xmx1G·-Xms1G이며, 현재 서비스 템플릿의 -Xms1024m·-Xmx1024m과 같은 크기다. 공통 역할·예시 인벤토리의 필수 입력 정책과 SSH 계정은 변경하지 않았다.

로컬 WSL에서 ansible-inventory로 home-node-201·202·203 모두 1024가 적용되는 것을 확인했다. home-server/kafka.yml의 syntax-check와 실제 서비스 템플릿을 렌더링한 힙 옵션 검사도 통과했다. 관련 실행 안내와 환경값 대응 문서를 갱신했다. 실제 서버 접속·배포·재시작은 수행하지 않았다.
