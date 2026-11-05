# firewall-common.ps1

방화벽 그룹·옵션 파싱, 대상 점검, 원격 규칙 적용, SSH/SCP 전송을 담당한다.

## 파일

- 대응 소스: `srcs/set-up/windows-ssh/firewall-common.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-ssh/firewall-common.ps1) · [사용 안내](../../../../../srcs/set-up/windows-ssh/README.md) · [묶음 README](../README.md)

진입점 firewall.ps1이 불러온다. 선택한 출발지에 모든 포트·프로토콜을 허용하는 기존 구현이며, 새 서비스별 보안 계획을 구현한 코드가 아니다. 기존 규칙 보존 후 실효 차이가 있으면 중단한다.

## 함수

Read-FirewallOptions는 -ip의 대상 목록에 .206을 추가한다. -Only·-rm과 기본 허용 출발지는 Get-FirewallGroups의 목록을 사용한다.

- `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallGroups` — 2행
- `srcs/set-up/windows-ssh/firewall-common.ps1::Read-FirewallOptions` — 5행
- `srcs/set-up/windows-ssh/firewall-common.ps1::Assert-FirewallTarget` — 46행
- `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallRuleDifference` — 58행
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-RemoteFirewall` — 77행
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallNative` — 116행
- `srcs/set-up/windows-ssh/firewall-common.ps1::ConvertTo-FirewallCommand` — 130행
- `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallLocalAddresses` — 137행
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallDeployment` — 145행

## 입력값

- `srcs/set-up/windows-ssh/firewall-common.ps1 :: Read-FirewallOptions → $Tokens`
- `srcs/set-up/windows-ssh/firewall-common.ps1 :: Assert-FirewallTarget → $ExpectedIp`
- `srcs/set-up/windows-ssh/firewall-common.ps1 :: Get-FirewallRuleDifference → $Rule, $Addresses`
- `srcs/set-up/windows-ssh/firewall-common.ps1 :: Invoke-RemoteFirewall → $ExpectedIp, $Plan`
- `srcs/set-up/windows-ssh/firewall-common.ps1 :: Invoke-FirewallNative → $Program, $Arguments`
- `srcs/set-up/windows-ssh/firewall-common.ps1 :: ConvertTo-FirewallCommand → $Body`
- `srcs/set-up/windows-ssh/firewall-common.ps1 :: Invoke-FirewallDeployment → $Options, $SourceDirectory`

## 입력값 상세

- `srcs/set-up/windows-ssh/firewall-common.ps1::Read-FirewallOptions::$Tokens` — 타입=object[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Assert-FirewallTarget::$ExpectedIp` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallRuleDifference::$Rule` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Get-FirewallRuleDifference::$Addresses` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-RemoteFirewall::$ExpectedIp` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-RemoteFirewall::$Plan` — 타입=object[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallNative::$Program` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallNative::$Arguments` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::ConvertTo-FirewallCommand::$Body` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallDeployment::$Options` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/firewall-common.ps1::Invoke-FirewallDeployment::$SourceDirectory` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-ssh/firewall-common.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-ssh/firewall-common.ps1 → 호출: Get-FirewallGroups; 호출: ForEach-Object; 호출: Join-Path; 호출: Where-Object; 호출: Select-Object; 호출: Get-NetIPAddress; 호출: New-Object; 호출: Get-Service; 호출: Out-Null; 호출: Get-NetFirewallAddressFilter; 호출: Compare-Object; 호출: Sort-Object; 호출: Get-NetFirewallPortFilter; 호출: Get-NetFirewallApplicationFilter; 호출: Get-NetFirewallServiceFilter; 호출: Get-NetFirewallInterfaceFilter; 호출: Get-NetFirewallInterfaceTypeFilter; 호출: Assert-FirewallTarget; 호출: Get-NetFirewallProfile; 호출: Get-NetFirewallRule; 호출: Write-Warning; 호출: Write-Host; 호출: New-NetFirewallRule; 호출: Get-FirewallRuleDifference; 호출: Test-Path; 호출: New-Item; 호출: Get-ItemProperty; 호출: New-ItemProperty; 호출: Set-Service; 호출: Start-Service; 동적 호출(대상 미확정): $Program; 호출: Get-FirewallLocalAddresses; 호출: Get-Command; 호출: Resolve-Path; 호출: Invoke-FirewallNative; 호출: ConvertTo-FirewallCommand; 호출: ConvertTo-Json; 호출: Get-FileHash; 호출: Remove-Item`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
