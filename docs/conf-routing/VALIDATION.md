# 라우팅 문서 정적 검증

확인일: 2026-11-04. 비교 기준 HEAD: `d72b0c10b4a63061c33d8521eeccf1c5a9eb52e3`, 작업 브랜치: `infra;#1`.

이번 작업은 현재 `srcs/` 파일과 1:1로 대응하는 문서를 정리했다. 시작 시 이미 스테이징된 구성 문서·README 변경은 유지했다. 실행 코드나 서버 설정은 변경하지 않았다.

## 파일 대응

| 소스 묶음 | 소스 파일 | 대응 문서 | 누락·초과 |
| --- | ---: | ---: | ---: |
| Kafka Ansible | 20 | 20 | 0 |
| Windows SSH | 5 | 5 | 0 |
| Windows WSL | 16 | 16 | 0 |
| 합계 | **41** | **41** | **0** |

README·숨김 설정·템플릿·테스트도 대응 수에 포함한다. 각 묶음의 목록 README, 통합 라우팅, 이 검증 기록은 1:1 문서 수에 포함하지 않는다.

기존 Kafka 파일별 문서 20개를 `docs/conf-routing/ansibel/kafka/files/`로 이동하고 상대 링크를 수정했다. Windows SSH·WSL 파일별 문서 21개를 추가했다. 파일별 대응 소스와 묶음 목록 및 상대 링크를 확인했다. 소스 41개는 작업 전후 SHA256이 모두 동일하다.

## 스킬 분석 결과

routing-doc-sync 스킬의 sync-powershell.ps1을 사용했다. 대상 프로젝트의 스크립트를 실행하지 않고 PowerShell AST를 조사했다. 분석 대상은 프로젝트 루트, 문서 대상은 conf-routing 아래 Markdown이다.

| 분석 항목 | 확인 범위 |
| --- | --- |
| 파일 | PowerShell 18개, 읽기·구문 분석 오류 없음 |
| 함수 | 선언된 함수 이름·위치와 조건부 선언 표시 |
| 입력값 | 스크립트 및 함수의 선언된 입력 이름 |
| 입력값 상세 | 타입·기본값 표현식·필수·별칭·검증 속성 |
| 선언 조건 | PowerShell 버전 요구 및 조건부 선언 |
| 참조 관계 | 문법상 호출 이름·스크립트 불러오기·동적 호출 표시 |
| 문서 대조 | 명시 참조 248개 중 243개 이름 일치, 조건부 선언 5개 확인 불가, 불일치 0개 |

타입·기본값은 분석기 출력의 선언을 기록했다. 문서 대조기는 이름 존재를 확인하며, 자연어로 쓴 타입·기본값 설명의 의미나 실제 실행 결과까지 자동 증명하지 않는다.

## 조건부 선언의 한계

아래 5개 참조는 코드에 조건부로 선언된 테스트 함수와 입력값이다. 분석기가 실행 시 선언 여부를 확정하지 못하므로 이름 일치 항목에 포함하지 않았다.

| 대응 문서 | 확인 불가 참조 |
| --- | --- |
| [test-deploy-flow.ps1](set-up/windows-wsl/files/test-deploy-flow.ps1.md) | Write-Host 함수, 해당 함수의 Object 입력값 |
| [test-password-auth.ps1](set-up/windows-wsl/files/test-password-auth.ps1.md) | Test-NativeChild 함수, 해당 함수의 Unused 입력값 |
| [test-ssh-key.ps1](set-up/windows-wsl/files/test-ssh-key.ps1.md) | ssh.exe 함수 |

동적 호출 대상과 런타임 동작도 정적 분석만으로 확정하지 않는다. 이 제한을 없애기 위해 테스트 코드를 수정하거나 실행하지 않았다.

## 그 밖의 확인 범위

- 현재 `srcs/`에 Python 파일이 없어 Python AST 분석 대상은 없다.
- YAML·Jinja·일반 설정은 기존 문서와 소스 내용을 대조했다. Ansible을 실행하거나 템플릿을 다시 렌더링한 검증은 아니다.
- C# askpass 파일은 소스를 읽어 문서화했다. C# 클래스·메서드 자동 대조, 컴파일·실행은 하지 않았다.
- README는 안내 역할과 연결을 확인했다. 이전 배포·시험 기록을 이번 실행 결과로 취급하지 않았다.
- 문서 링크 검사는 로컬 대상의 존재를 확인한다. 외부 사이트 접근이나 Markdown 렌더링 결과를 검증한 것은 아니다.
- 실제 SSH 접속·방화벽 적용·WSL 설치·Kafka 구축·장애 시험은 수행하지 않았다.

[통합 라우팅으로 이동](ROUTING-README.md)

## 2026-11-05 PostgreSQL 추가 확인

위 41개 수치는 최초 라우팅 정리 당시 기록이다. Kafka 후속 작업과 PostgreSQL 추가 당시에는 Ansible 소스 112개 ↔ 문서 112개였다. Windows SSH 5개, WSL 16개, 별도 portproxy 4개를 합한 137개는 그 시점의 기록이며 기존 Windows 소스는 해당 PostgreSQL 작업에서 변경하지 않았다.

후속 홈서버 복제 CIDR 반영으로 host_vars 3개와 대응 문서 3개를 추가했다. 현재 Ansible 대응 수는 115개, Windows 묶음을 포함한 전체 대응 수는 140개다. 관리 PC의 `ansible-inventory --list` 결과에서 세 노드의 승인된 /32가 각각 병합되고 클라이언트 CIDR은 빈 목록인 것을 확인했으며, `postgresql.yml`·`verify-postgresql.yml`의 문법 검사도 통과했다. 이 변경 단계에서는 서버에 접속하거나 서비스를 배포하지 않았다.

신규 PostgreSQL 작업은 YAML·Jinja·텍스트 의존성과 Markdown이다. Python·PowerShell 소스 변경은 없으므로 해당 언어 AST 검사를 새 구현의 검증으로 보고하지 않는다. Ansible 문법·실제 템플릿·패키지와 서비스별 로컬 검증 범위는 [PostgreSQL 검증 기록](../ansinle/postgresql-validation.md)에 구분했다. 원격 서버 배포는 수행하지 않았다.

기존 스테이징의 portproxy PowerShell 변경은 `routing-doc-sync`의 `sync-powershell.ps1`로 읽기 전용 대조했다. 파일·함수·입력값·입력값 상세·선언 조건·참조 관계·문서 대조 7개 출력을 확인했고, portproxy 묶음의 명시 참조 19개가 이름 일치했다. 구문/읽기 오류·명시 참조 불일치는 없었다. 자연어 의미 전체나 실제 Windows 실행을 검사한 것은 아니며 해당 소스·문서를 수정하지 않았다.

## PostgreSQL 내부 접속과 광고 주소 분리

기존 etcd·Patroni·HAProxy 역할과 공통 검증 파일에서 자기 노드의 접속 경로를 내부 주소·실제 수신 포트로 구분했다. 외부 광고 주소·멤버 식별값·기존 manifest 형식은 보존하고, 외부 경로는 다른 노드에서 확인한다. 소스 파일 추가 없이 기존 대응 문서를 갱신해 Ansible 115개·전체 140개의 대응 수는 유지한다.

홈서버 구축·조회·site와 AWS 구축·조회 5개 진입점의 문법 검사, 홈서버/AWS·분리/동일 호스트 배치·전체/특정 수신 주소의 8조합 계약 검사가 통과했다. Patroni 리더 API 분기는 원본 작업과 모의 HTTP 응답으로, HAProxy 외부 SQL 위임은 원본 작업과 psql 대역으로 확인했다. 이 결과는 실제 PostgreSQL 인증·복제나 운영 서버 재배포 검증을 뜻하지 않는다. 자세한 범위와 임시 자료 경로는 [PostgreSQL 검증 기록](../ansinle/postgresql-validation.md)에 구분했다. 이번 변경은 YAML·Jinja·Markdown이며 Python·PowerShell 소스 변경은 없다.

관리 PC WSL의 실제 임시 etcd 3멤버와 TCP 전달기로 수정 health 작업의 자기 로컬·타 노드 광고 조회, membership 광고 URL 대조와 cluster/member ID 보존을 확인했다. Patroni 4.1.5의 실제 읽기 클라이언트에서는 use_proxies=true가 로컬 접속 목록을 유지하고 false 대조는 광고 목록을 재검색함을 확인했다. etcd 키는 쓰지 않았고 임시 프로세스·전달기는 종료했다. 이 시험은 원격 홈서버 재배포가 아니며 결과는 `/tmp/etcd-query-health-wetbc5qx/results.json`에 있다.
