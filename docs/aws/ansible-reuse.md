# AWS Ansible 추가 재사용 검토

확인일: 2026-11-07. 작업 시작 브랜치 `infra;#3`, HEAD `74045ef`.

원본: [encore-ai-campus/mlo-01-p3-team2의 platform](https://github.com/encore-ai-campus/mlo-01-p3-team2/tree/82760620ae9c29a55f69aef3fd75f4fd9f4ba059/platform). 조회한 infra 브랜치 HEAD는 `82760620ae9c29a55f69aef3fd75f4fd9f4ba059`로 최초 가져오기와 같다. 기존 [import-manifest.json](../../srcs/aws/import-manifest.json)은 최초 가져오기 기록으로 보존한다. 이번 추가 파일은 아래처럼 원본 구조를 수정해 사용하므로 원본과 바이트가 동일하지 않다.

## 선별 결과

| 원본 | 처리 | 이유·수정 |
| --- | --- | --- |
| roles/common·pkg·firewall | 기존 18개 파일 유지 | 체크아웃 SHA256이 모두 동일해 중복 복사하지 않음. SSH 22·기존 사용자 키 교체·네트워크 정책은 여전히 수정 필요 |
| ansible.cfg | 재사용 | 기본 인벤토리를 Git 제외 hosts.local.yml로 변경, 호스트 키 검사·IdentitiesOnly 명시 |
| inventory/hosts.example.yml 및 group_vars/all/main.yml·bastion.yml | 예제 인벤토리 하나로 통합 | AWS 6대 그룹, Ubuntu, SSH 27, 배스천 직접 접속·나머지 ProxyCommand, 중계 프로세스에도 포트·개인키 전달 |
| site.yml의 배스천 우선 순서 | preflight.yml로 재사용 | 설치 역할은 호출하지 않고 SSH·Python·OS·sudo만 검사. 공유 작업은 YAML anchor로 중복 선언 제거 |
| roles/spark·zookeeper | 제외 | 원본은 systemd Spark Master/Worker·ZooKeeper HA. 목표는 Kubernetes Driver/Executor Pod |
| roles/mysql·mongodb·backend | 제외 | MySQL·MongoDB·MySQL Router 배포이며 목표 PostgreSQL 구성과 다름 |
| roles/kafka·java | 추가 복사하지 않음 | 현재 홈서버 Kafka·Java 역할이 있으며 AWS Kafka 신규 설치를 요청하지 않음 |
| roles/monitoring | 제외 | 원본은 자체 SSH 수집·파일 보관 방식. 후속 Prometheus·Grafana 구성과 다름 |
| tests/spark_integration.py | 제외 | 원본 standalone Spark·MySQL·MongoDB 대상 검증. 현재 파이프라인 검증으로 사용하지 않음 |
| 기존 inventory·Vault·개인키·계정별 설정 | 제외 | 예제만 준비하며 실제 값·비밀은 복사하지 않음 |

원본의 배포·버전·성능 검증 주장을 이 저장소의 검증 결과로 취급하지 않는다. Kubernetes·WireGuard·Nginx 설치 역할은 원본에 없으며 이번 가져오기로 구현된 것이 아니다.

## 검사와 한계

기존 변경은 Terraform 실행 스크립트·관련 문서 수정, docs/ansinle/requirements.txt 및 send.zip 삭제였다. 이를 되돌리거나 스테이징하지 않는다. 통합 AWS 색인에는 이번 파일 목록·개수 변경만 추가한다.

지정된 PowerShell 분석기 `C:/Users/Playdata/.agents/skills/routing-doc-sync/scripts/sync-powershell.ps1`와 스킬 파일을 찾지 못했다. 기존 run-platform.ps1은 소스와 현재 문서를 수동 대조했으나 지정 분석기의 검증을 완료했다고 판단하지 않는다. 이번 변경에는 Python·PowerShell 소스 추가·수정이 없다.

실제 서버 접속·설정 적용, Terraform apply, 홈서버 변경은 수행하지 않았다. 검사는 로컬 예제와 임시 플레이북만 대상으로 했다.

| 검사 | 결과·범위 |
| --- | --- |
| 기존 역할 원본 대조 | 18개 파일 SHA256 일치 |
| 새 YAML | 2개 파싱·중복 키 검사 통과 |
| Ansible 구문 | 임시 ansible-core 2.19.3, preflight --syntax-check 통과 |
| 대상·작업 목록 | 배스천 1대 → 나머지 5대, 각 4개 점검 작업 확인 |
| 접속 변수 | 로컬 debug/assert로 6대 해석 통과. 직접/중계 구분·SSH 27·배스천 주소 확인. 실제 SSH 실행 없음 |
| Ansible 설정 | ANSIBLE_CONFIG 명시 후 config dump로 실제 설정 파일·인벤토리·역할·Python·호스트 키 검사 확인 |
| 파일별 라우팅 | 작업 디렉터리 68:68 일치. 기존 미커밋 run-platform.ps1 대응 1쌍을 포함하며 이번 추가는 3쌍 |
| 관련 문서 링크 | 변경 관련 문서 9개에서 로컬 링크 174개 존재 확인 |

첫 검사에서 WSL /mnt/c의 쓰기 권한 때문에 ansible.cfg 자동 탐색이 생략됐다. 실행 안내에 ANSIBLE_CONFIG 명시를 추가하고 해당 설정으로 구문·작업 목록·접속 변수 검사를 다시 통과했다. 검사 도구 설치는 임시 환경에만 수행했으며 원본 requirements.txt의 버전 선언은 바꾸지 않았다.

[실행 안내](../../srcs/aws/ansible/README.md) · [AWS 파일 목록](../conf-routing/aws/README.md)
