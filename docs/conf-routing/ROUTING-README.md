# 코드 탐색 라우팅

Windows SSH·방화벽·WSL 설치 코드, Kafka·PostgreSQL Ansible과 AWS 인프라 재사용 파일을 찾기 위한 문서다. 명시 참조의 경로는 프로젝트 루트 기준이며, Ansible 갱신 확인일은 2026-11-08이다.

## 파일별 라우팅 문서

각 소스 묶음의 기준 폴더 아래 구조와 파일명을 그대로 유지하고, 대응하는 `files/` 아래에 원래 확장자를 포함한 이름으로 `.md`를 덧붙인다. 소스 파일 하나에 대응 문서 하나를 둔다. 묶음 README와 이 통합 문서는 별도 탐색 문서다.

| 소스 기준 폴더 | 묶음 README | 파일별 문서 기준 폴더 | 대응 수 |
| --- | --- | --- | ---: |
| `srcs/ansible/` | [Kafka·PostgreSQL](ansibel/kafka/README.md) | `docs/conf-routing/ansibel/kafka/files/` | 120 |
| `srcs/set-up/windows-ssh/` | [Windows SSH](set-up/windows-ssh/README.md) | `docs/conf-routing/set-up/windows-ssh/files/` | 5 |
| `srcs/set-up/windows-wsl/` | [Windows WSL](set-up/windows-wsl/README.md) | `docs/conf-routing/set-up/windows-wsl/files/` | 16 |
| `srcs/set-up/windows-portproxy/` | [Windows 포트 프록시](set-up/windows-portproxy/README.md) | `docs/conf-routing/set-up/windows-portproxy/files/` | 4 |
| `srcs/aws/` | [AWS 인프라](aws/README.md) | `docs/conf-routing/aws/files/` | 109 |
| `srcs/set-up/aws/` | [독립 PostgreSQL](set-up/aws/README.md) | `docs/conf-routing/set-up/aws/files/` | 82 |
| `srcs/monitoring/` | [홈서버 모니터링](monitoring/README.md) | `docs/conf-routing/monitoring/files/` | 22 |
| **합계** | | | **358** |

예: `srcs/ansible/roles/java/tasks/main.yml`의 대응 문서는 [main.yml.md](ansibel/kafka/files/roles/java/tasks/main.yml.md)다. `srcs/set-up/windows-wsl/set-up.ps1`은 [set-up.ps1.md](set-up/windows-wsl/files/set-up.ps1.md)에 대응한다.

`ansibel`은 지정한 라우팅 경로 표기다. 소스의 `srcs/ansible/`과 기존 요청 자료의 `docs/ansinle/` 폴더 이름은 변경하지 않는다. PostgreSQL 공통 역할과 AWS 실행 파일도 이 묶음에 문서를 둔다. 미구현 Connect·Spark·운영 서비스의 파일별 문서는 만들지 않는다.

[정적 검증 기록](VALIDATION.md)에서 분석기 적용 범위와 조건부 선언의 확인 한계를 구분한다.

## 먼저 볼 곳

| 찾는 작업 | 시작 파일 | 사용 안내 |
| --- | --- | --- |
| SSH 서버 최초 설치 | `srcs/set-up/windows-ssh/install-sshd.ps1` | [SSH README](../../srcs/set-up/windows-ssh/README.md) |
| 원격 방화벽 설정 | `srcs/set-up/windows-ssh/firewall.ps1` | [SSH README](../../srcs/set-up/windows-ssh/README.md) |
| WSL 설치 시작 | `srcs/set-up/windows-wsl/set-up.ps1` | [WSL README](../../srcs/set-up/windows-wsl/README.md) |
| WSL 인증·전송·결과·실패 처리 | `srcs/set-up/windows-wsl/deploy-wsl.ps1` | [WSL README](../../srcs/set-up/windows-wsl/README.md) |
| 대상 PC의 상세 상태 조회 | `srcs/set-up/windows-wsl/inspect-wsl.ps1` | 해당 PC에서 별도로 실행하는 진단 파일 |
| Windows → WSL 포트 전달 | `srcs/set-up/windows-portproxy/portproxy.ps1` | [실행 안내](../../srcs/set-up/windows-portproxy/README.md) · [파일 지도](set-up/windows-portproxy/README.md) |
| Kafka 동적 KRaft 3노드 Ansible | `srcs/ansible/home-server/kafka.yml` | [실행 안내](../../srcs/ansible/README.md) · [파일 지도](../ansinle/kafka-files.md) |
| PostgreSQL·Patroni·etcd·HAProxy | `srcs/ansible/home-server/postgresql.yml` | [홈서버](../../srcs/ansible/home-server/README.md) · [AWS](../../srcs/ansible/aws/README.md) |

Ansible은 소스 파일 120개와 `docs/conf-routing/ansibel/kafka/files/` 아래 문서 120개가 1:1로 대응한다. [Ansible 묶음 README](ansibel/kafka/README.md)와 [파일 지도](../ansinle/kafka-files.md)에서 각 소스와 대응 문서로 이동한다. 홈서버의 관측한 PostgreSQL 복제 출발지는 `home-server/inventory/host_vars/home-node-201.yml`·`home-node-202.yml`·`home-node-203.yml`에 각각 둔다.

초기 구성 자료는 [set-up.md](../set-up/set-up.md), Windows + WSL 인프라 요청은 [ansible.md](../ansinle/ansible.md)를 참고한다. 요청 자료는 구현 완료 목록이 아니다. Kafka·Java·패키지 역할에 더해 홈서버·AWS PostgreSQL·Patroni·etcd·HAProxy 구성과 검증 진입점을 작성했다. [PostgreSQL 검증](../ansinle/postgresql-validation.md)은 임시 로컬 실행과 실제 배포를 구분한다. 대상 홈서버·AWS 클러스터 배포는 이번 작업에서 하지 않았다. portproxy의 기존 기록은 별도 Windows 스크립트에서 2026-11-04 노드 1~4 규칙 적용·WSL SSH 확인이며 노드 5~6과 클러스터 통신 검증은 남아 있다. 이번 PostgreSQL 작업은 portproxy 소스를 변경하지 않았다. send.zip은 참고 자료로만 읽었으며 Mac 관리 스크립트를 실행하지 않았다.

후속 확인에서는 홈서버 세 노드의 Windows 5437 → WSL 5432 경로를 다른 두 노드에서 각각 접속하는 6방향 임시 TCP 검사를 수행하고 수신 측 출발지를 기록했다. 이 관측에 따라 host_vars를 추가했으며 PostgreSQL 서비스 배포·인증·복제 완료로 표시하지 않는다.

## 호출 흐름

```text
SSH 최초 준비: 대상 PC에서 install-sshd.ps1
  → 최초 접속용 방화벽 허용·서비스 시작은 현지에서 별도 준비

관리 PC의 firewall.ps1
  → firewall-common.ps1 불러오기
  → Read-FirewallOptions → Invoke-FirewallDeployment
  → 전체 대상 연결·권한 점검 → 대상별 SCP 전송·해시 확인
  → 원격 Invoke-RemoteFirewall → 실효 규칙 검증 → SSH 셸·서비스 설정

관리 PC의 set-up.ps1 (기본 Install)
  → deploy-wsl.ps1 (직접 실행 기본 Check)
  → deployment-output.ps1 + ssh-key.ps1 불러오기
  → 키 준비·등록 → install-wsl.ps1 전송·해시 확인·원격 실행
  → RebootRequired이면 Wait-WslReboot → 부팅 시각 변경 후 재전송·재실행
  → 결과 표·종료 코드 → set-up.ps1이 종료 코드 전달
```

방화벽 진입점은 기존 SSH 연결과 등록된 키를 요구한다. WSL 진입점은 방화벽 스크립트를 호출하지 않는다. WSL의 Check 모드도 최초 SSH 키 생성·등록 및 점검 파일 전송은 수행할 수 있다.

## SSH·방화벽 함수와 옵션

공통 구현 파일은 `srcs/set-up/windows-ssh/firewall-common.ps1`이다.

| 명시 참조 | 역할 |
| --- | --- |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallGroups` | main·secondary·node 그룹의 IP 끝자리 정의 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Read-FirewallOptions` | 옵션 토큰 검증과 허용 목록 생성 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallLocalAddresses` | 관리 PC의 IPv4 주소 조회 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Assert-FirewallTarget` | SSH 주소·대상 IP·계정·관리자 권한·sshd 확인 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallDeployment` | 전체 대상 사전 점검, 대상별 전송·실행, 실패 후 미실행 대상 표시 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallNative` | SSH/SCP 출력 표시와 종료 코드 수집 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::ConvertTo-FirewallCommand` | 원격 PowerShell 명령 인코딩과 길이 확인 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-RemoteFirewall` | 없는 규칙 생성, 기존 규칙 보존, 검증 후 SSH 셸·서비스 설정 |
| `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallRuleDifference` | 실효 규칙의 주소·활성 상태·방향·포트·프로필·제한 조건 대조 |

방화벽 진입점은 param 선언 대신 $args를 Read-FirewallOptions에 전달한다. 분석기의 스크립트 입력값 목록만으로 CLI 옵션 전체를 판단하면 안 된다.

| 옵션 | 의미 |
| --- | --- |
| -ip | 설정할 대상 PC의 IP 끝자리. 생략 불가 |
| -Only | 새 규칙에서 허용할 출발지 IP 끝자리 선택 |
| -rm | 새 허용 목록에서 제외할 끝자리. -Only보다 우선 |
| -Preview | 목록만 표시. 접속·전송·설정 변경 없음 |
| -IdentityFile | 기존 개인키 경로. 기본 %LOCALAPPDATA%\WslDeploy\keys\id_ed25519 |

기존 규칙을 PASS로 표시해도 실효 규칙이 요청과 다르면 실패하며 SSH 셸 설정으로 진행하지 않는다. 최초 SSH 설치 도우미는 신규 기능 설치 중 자동 생성되는 OpenSSH-Server-In-TCP 규칙을 비활성화하므로, 도우미 실행만으로 최초 접속 준비가 끝나지는 않는다.

## WSL 파일·함수

| 파일 또는 명시 참조 | 역할 |
| --- | --- |
| `srcs/set-up/windows-wsl/deployment-output.ps1` | 로그·재부팅 대기 보조 함수 |
| `srcs/set-up/windows-wsl/deployment-output.ps1::Write-DeployTrace` | 화면과 활성 로그 파일에 진행 메시지 기록 |
| `srcs/set-up/windows-wsl/deployment-output.ps1::Wait-WslReboot` | 실제 부팅 시각 변경 확인. 재부팅 명령은 보내지 않음 |
| `srcs/set-up/windows-wsl/ssh-key.ps1` | 현재 배포 경로의 키 인증 보조 함수 |
| `srcs/set-up/windows-wsl/ssh-key.ps1::Initialize-WslDeploymentKey` | 전용 Ed25519 키 생성·재사용과 로컬 권한 처리 |
| `srcs/set-up/windows-wsl/ssh-key.ps1::Register-WslDeploymentKey` | 키 인증 확인, 필요 시 공개키 등록, 등록 후 재확인 |
| `srcs/set-up/windows-wsl/ssh-key.ps1::Invoke-WslNativeCommand` | 외부 명령 출력 표시, 결과 표식·최근 진단·종료 코드 수집, 표준입력 전달 |
| `srcs/set-up/windows-wsl/install-wsl.ps1` | 대상 PC에서 실행되는 WSL 점검·설치 본체 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::Get-UbuntuRegistration` | 로그인 사용자의 Ubuntu-24.04 등록 조회 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::Test-RebootPending` | Windows와 VirtualMachinePlatform의 재부팅 대기 확인 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::Initialize-WslRuntime` | 지원 옵션 확인, 필요한 업데이트·기반 설치와 재확인 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::Invoke-WslCommand` | WSL 명령 실행 및 오류·재부팅 요구 코드 처리 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::Invoke-LinuxProcess` | Linux 명령 실행과 표준입력 전달 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::Initialize-LinuxUser` | Linux 계정·초기 비밀번호·호스트 이름·기본 사용자 설정 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::Finish-Result` | WSL_RESULT 결과 JSON과 필요한 부팅 시각 출력 |

### 주요 입력값

| 명시 참조 | 타입·기본값·의미 |
| --- | --- |
| `srcs/set-up/windows-wsl/set-up.ps1::<script>::$LastOctet` | int[], 기본 빈 배열, 별칭 -p. 범위 1~254; 실행 시 대상 생략 거부 |
| `srcs/set-up/windows-wsl/set-up.ps1::<script>::$AdditionalOctets` | int[], 나머지 공백 인수를 LastOctet에 병합 |
| `srcs/set-up/windows-wsl/set-up.ps1::<script>::$Mode` | string, Check 또는 Install, 기본 Install |
| `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$Mode` | string, Check 또는 Install, 직접 실행 기본 Check |
| `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$Targets` | string[], 192.168.0.1~254 전체 주소. -p와 동시 사용 불가; set-up에는 없음 |
| `srcs/set-up/windows-wsl/set-up.ps1::<script>::$IdentityFile` | string, 기존 개인키 경로. 지정하면 자동 생성·등록 생략 |
| `srcs/set-up/windows-wsl/set-up.ps1::<script>::$LinuxPassword` | SecureString, Install의 신규 Linux 계정 초기화용 |
| `srcs/set-up/windows-wsl/set-up.ps1::<script>::$RebootWaitSeconds` | int, 기본 900초, 범위 0~3600. 0은 대기 해제 |
| `srcs/set-up/windows-wsl/set-up.ps1::<script>::$ResetPassword` | switch 선언은 남아 있으나 배포 단계에서 사용 거부 |
| `srcs/set-up/windows-wsl/install-wsl.ps1::<script>::$ExpectedIp` | 필수 string, 실행 대상 PC 주소 검증 |

IdentityFile·LinuxPassword·RebootWaitSeconds·ResetPassword는 deploy-wsl에도 선언되어 있다. 설치 본체의 Mode 기본값은 Check이며 배포 측이 선택한 모드를 전달한다.

### 결과·진단

- Ready는 Check의 준비 상태, Complete는 설치 후 Linux 실행·배포판·사용자·호스트 이름 확인 결과다. Check는 기존 Ubuntu를 시작하지 않지만, 별도 inspect-wsl 진단은 Linux 조회 명령을 실행하므로 배포판을 시작할 수 있다.
- RebootRequired·InitializationRequired는 미완료 상태다. 종료 코드 0이 설치 완료를 뜻하지 않는다.
- 원격 오류 또는 SSH 비정상 종료는 Failed, 이후 미실행 대상은 NotRun으로 표시한다. 실패 종료 코드는 1이다.
- 수동 재부팅 대기 후 PC별 재개는 최대 두 번이다. 대기 종료 시 미완료 상태를 남긴다.
- 로그는 %LOCALAPPDATA%\WslDeploy\logs\deploy-*.log에 기록한다. 로그 준비 전 실패는 화면에만 남을 수 있다.

## 이전 비밀번호 인증 도우미

현재 deploy-wsl은 아래 askpass 인증 경로를 호출하지 않는다. 다만 기존 playdata.dpapi 저장값은 Install의 Linux 초기 비밀번호로 읽을 수 있다.

| 파일 또는 명시 참조 | 역할 |
| --- | --- |
| `srcs/set-up/windows-wsl/save-ssh-password.ps1` | DPAPI 비밀번호 저장 및 필요 시 C# askpass 도우미 컴파일 |
| `srcs/set-up/windows-wsl/ssh-password.ps1` | 이전 askpass 호출 보조 함수 보관 |
| `srcs/set-up/windows-wsl/ssh-password.ps1::Invoke-WslSshProgram` | askpass 환경변수 설정, 명령 실행, 환경변수 복원 |
| [ssh-askpass.cs](../../srcs/set-up/windows-wsl/ssh-askpass.cs) | 지정한 playdata 비밀번호 질문에만 복호화 값을 반환하는 C# 도우미 |

## 검증 코드 위치

아래는 테스트의 위치와 목적이다. 이 문서를 만들면서 테스트 스크립트를 실행한 것은 아니다.

| 파일 | 확인할 내용 |
| --- | --- |
| `srcs/set-up/windows-ssh/test-firewall.ps1` | 옵션, 기존 규칙 보존·실효 규칙 검사, 전송·실패 처리 |
| `srcs/set-up/windows-wsl/test-deploy-flow.ps1` | 기본 진입점의 인증·전송·결과·종료 코드·출력·재개 흐름 |
| `srcs/set-up/windows-wsl/test-linux-initialization.ps1` | Linux 초기 설정과 기존 설정 보존·재실행 |
| `srcs/set-up/windows-wsl/test-wsl-runtime.ps1` | 구형 WSL 업데이트·기반 설치·재부팅 요구 처리 |
| `srcs/set-up/windows-wsl/test-wsl-reboot.ps1` | 모의 시계·SSH 응답을 이용한 부팅 시각 변경과 대기 종료 |
| `srcs/set-up/windows-wsl/test-ssh-key.ps1` | 임시 키 생성·재사용, 등록 생략, 기존 키 보존·중복 방지 |
| `srcs/set-up/windows-wsl/test-password-auth.ps1` | 이전 C# askpass와 비밀번호 인증 보조 함수 |

## 갱신과 확인 범위

PowerShell 구조는 sync-powershell 분석기로 조사하고 이 문서의 명시 참조를 대조한다. 다음 명령은 설치 스크립트를 실행하지 않고 소스를 읽는다.

```powershell
# 파일·함수·입력값과 이 문서의 명시 참조를 대조한다.
& 'C:\Users\Playdata\.agents\skills\routing-doc-sync\scripts\sync-powershell.ps1' -Path 'C:\database' -Document 'C:\database\docs\conf-routing\ROUTING-README.md'
```

현재 독립된 .py·.psm1 파일은 없다. Python 소스가 추가되면 AGENTS.md에 따라 routing-doc-sync의 Python 분석기를 사용한다. C#과 PowerShell 문자열 안의 원격 스크립트·Linux 코드는 이 분석기의 별도 언어 구조 검사 대상이 아니다.

자동 대조는 명시한 파일·함수·입력값 이름의 존재를 확인한다. 기본값과 역할·호출 흐름 설명은 분석 결과 및 관련 소스를 함께 확인한 내용이며, 자동 대조만으로 의미나 실제 원격 성공이 증명되지는 않는다. #Requires는 선언된 조건만 나타내며 코드 내부의 관리자 권한 검사 등 실행 조건 전체를 대신하지 않는다.

AWS 가져오기(2026-11-07)는 Git 브랜치 `infra;#3`, HEAD `3f9214846f6102ad9d556c700a50a77346ada98a`의 깨끗한 작업 디렉터리에서 시작했다. AWS 묶음의 출처·해시·검증 범위는 [가져오기 검증](../aws/import-validation.md)에 별도 기록한다.

## 독립 PostgreSQL 추가 구축

`srcs/set-up/aws/`는 기존 platform 위에 계정 1 DB 2대·계정 2 DB 1대와 DB 서브넷을 추가하는 독립 Terraform·Ansible 실행 폴더다. [실행 안내](../../srcs/set-up/aws/README.md)와 [82개 파일별 라우팅](set-up/aws/README.md)을 따른다. 홈서버에서 대조한 역할을 복사하며, 기존 VPC·배스천을 재사용하고 데이터 이전·Tailscale 연결은 포함하지 않는다.
