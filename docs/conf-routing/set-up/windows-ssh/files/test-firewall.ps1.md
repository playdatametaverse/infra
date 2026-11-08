# test-firewall.ps1

옵션 파싱·규칙 보존·원격 적용 실패 처리를 검사하는 테스트다.

## 파일

- 대응 소스: `srcs/set-up/windows-ssh/test-firewall.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-ssh/test-firewall.ps1) · [사용 안내](../../../../../srcs/set-up/windows-ssh/README.md) · [묶음 README](../README.md)

방화벽·서비스·SSH/SCP를 모의 함수로 대체한다. 선언된 시스템 명령과 같은 이름의 함수는 테스트 대역이다. 문서 작성 과정에서 이 테스트를 실행하지 않았다.

## 함수

- `srcs/set-up/windows-ssh/test-firewall.ps1::Assert-Test` — 6행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Expect-Failure` — 7행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Assert-Syntax` — 8행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Assert-FirewallTarget` — 22행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallProfile` — 23행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallRule` — 24행
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule` — 25행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallAddressFilter` — 30행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallPortFilter` — 31행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallApplicationFilter` — 32행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallServiceFilter` — 33행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallInterfaceFilter` — 34행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallInterfaceTypeFilter` — 35행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-ItemProperty` — 36행
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-ItemProperty` — 37행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Set-Service` — 38행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-Service` — 39행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Start-Service` — 40행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Test-Path` — 41행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Reset-State` — 42행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-FirewallLocalAddresses` — 73행
- `srcs/set-up/windows-ssh/test-firewall.ps1::Invoke-FirewallNative` — 74행

## 입력값

- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Assert-Test → $Condition, $Message`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Expect-Failure → $Body, $Pattern`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Assert-Syntax → $Text`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Assert-FirewallTarget → $ExpectedIp`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallProfile → $PolicyStore`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallRule → $PolicyStore`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: New-NetFirewallRule → $PolicyStore, $Name, $DisplayName, $Direction, $Action, $Profile, $Protocol, $LocalPort, $RemotePort, $RemoteAddress, $Enabled`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallAddressFilter → $InputObject`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallPortFilter → $InputObject`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallApplicationFilter → $InputObject`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallServiceFilter → $InputObject`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallInterfaceFilter → $InputObject`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-NetFirewallInterfaceTypeFilter → $InputObject`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-ItemProperty → $Path`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: New-ItemProperty → $Path, $Name, $Value, $PropertyType, $Force`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Set-Service → $Name, $StartupType`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Get-Service → $Name`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Start-Service → $Name`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Test-Path → $LiteralPath, $Path, $PathType, $IsValid`
- `srcs/set-up/windows-ssh/test-firewall.ps1 :: Invoke-FirewallNative → $Program, $Arguments`

## 입력값 상세

- `srcs/set-up/windows-ssh/test-firewall.ps1::Assert-Test::$Condition` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Assert-Test::$Message` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Expect-Failure::$Body` — 타입=scriptblock; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Expect-Failure::$Pattern` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Assert-Syntax::$Text` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Assert-FirewallTarget::$ExpectedIp` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallProfile::$PolicyStore` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallRule::$PolicyStore` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$PolicyStore` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$Name` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$DisplayName` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$Direction` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$Action` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$Profile` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$Protocol` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$LocalPort` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$RemotePort` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$RemoteAddress` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-NetFirewallRule::$Enabled` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallAddressFilter::$InputObject` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallPortFilter::$InputObject` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallApplicationFilter::$InputObject` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallServiceFilter::$InputObject` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallInterfaceFilter::$InputObject` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-NetFirewallInterfaceTypeFilter::$InputObject` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-ItemProperty::$Path` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-ItemProperty::$Path` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-ItemProperty::$Name` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-ItemProperty::$Value` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-ItemProperty::$PropertyType` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::New-ItemProperty::$Force` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Set-Service::$Name` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Set-Service::$StartupType` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Get-Service::$Name` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Start-Service::$Name` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Test-Path::$LiteralPath` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Test-Path::$Path` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Test-Path::$PathType` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Test-Path::$IsValid` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Invoke-FirewallNative::$Program` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-ssh/test-firewall.ps1::Invoke-FirewallNative::$Arguments` — 타입=object; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-ssh/test-firewall.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-ssh/test-firewall.ps1 → 호출: Set-StrictMode; 스크립트 불러오기: (Join-Path $PSScriptRoot 'firewall-common.ps1'); 호출: Join-Path; 동적 호출(대상 미확정): $Body; 호출: Assert-Test; 호출: Assert-Syntax; 호출: Invoke-FirewallNative; 호출: Read-FirewallOptions; 호출: Expect-Failure; 호출: Out-Null; 호출: Microsoft.PowerShell.Management\Test-Path; 호출: Reset-State; 호출: Invoke-RemoteFirewall; 호출: Where-Object; 호출: Get-FileHash; 호출: Invoke-FirewallDeployment; 동적 호출(대상 미확정): (Join-Path $root 'firewall.ps1'); 호출: Remove-Item; 호출: Write-Output`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
