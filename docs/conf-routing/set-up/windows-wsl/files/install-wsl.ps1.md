# install-wsl.ps1

대상 Windows PC에서 WSL 기반·Ubuntu 등록·Linux 사용자 및 호스트 이름을 점검하거나 설정한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/install-wsl.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/install-wsl.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

Check/Install을 구분한다. 지원 옵션에 따라 런타임 준비 후 초기 설정을 수행한다. 결과의 Ready·Complete·RebootRequired·InitializationRequired와 종료 코드는 구분한다. 기존 배포판을 삭제하거나 초기화하지 않는다.

## 함수

- `srcs/set-up/windows-wsl/install-wsl.ps1::Finish-Result` — 12행
- `srcs/set-up/windows-wsl/install-wsl.ps1::Get-UbuntuRegistration` — 25행
- `srcs/set-up/windows-wsl/install-wsl.ps1::Test-RebootPending` — 37행
- `srcs/set-up/windows-wsl/install-wsl.ps1::Invoke-WslCommand` — 43행
- `srcs/set-up/windows-wsl/install-wsl.ps1::Initialize-WslRuntime` — 52행
- `srcs/set-up/windows-wsl/install-wsl.ps1::Invoke-LinuxProcess` — 95행
- `srcs/set-up/windows-wsl/install-wsl.ps1::Initialize-LinuxUser` — 133행

## 입력값

- `srcs/set-up/windows-wsl/install-wsl.ps1 :: <script> → $Mode, $ExpectedIp, $LinuxPassword`
- `srcs/set-up/windows-wsl/install-wsl.ps1 :: Finish-Result → $Status, $Detail`
- `srcs/set-up/windows-wsl/install-wsl.ps1 :: Invoke-WslCommand → $Arguments`
- `srcs/set-up/windows-wsl/install-wsl.ps1 :: Initialize-WslRuntime → $NeedDistribution`
- `srcs/set-up/windows-wsl/install-wsl.ps1 :: Invoke-LinuxProcess → $Arguments, $InputText`
- `srcs/set-up/windows-wsl/install-wsl.ps1 :: Initialize-LinuxUser → $NodeName, $Password`

## 입력값 상세

- `srcs/set-up/windows-wsl/install-wsl.ps1::<script>::$Mode` — 타입=string; 기본='Check'; 필수=false; 별칭=없음; 허용/검증=[ValidateSet('Check', 'Install')]
- `srcs/set-up/windows-wsl/install-wsl.ps1::<script>::$ExpectedIp` — 타입=string; 기본=미지정; 필수=true; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::<script>::$LinuxPassword` — 타입=Security.SecureString; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Finish-Result::$Status` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Finish-Result::$Detail` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Invoke-WslCommand::$Arguments` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Initialize-WslRuntime::$NeedDistribution` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Invoke-LinuxProcess::$Arguments` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Invoke-LinuxProcess::$InputText` — 타입=string; 기본=''; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Initialize-LinuxUser::$NodeName` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/install-wsl.ps1::Initialize-LinuxUser::$Password` — 타입=Security.SecureString; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/install-wsl.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/install-wsl.ps1 → 호출: Set-StrictMode; 호출: Get-CimInstance; 호출: Write-Output; 호출: ConvertTo-Json; 호출: Test-Path; 호출: Get-ChildItem; 호출: Get-ItemProperty; 호출: Get-WindowsOptionalFeature; 동적 호출(대상 미확정): $script:wsl; 호출: Out-Host; 호출: Out-String; 호출: Where-Object; 호출: Invoke-WslCommand; 호출: Test-RebootPending; 호출: New-Object; 호출: Invoke-LinuxProcess; 호출: Out-Null; 호출: Get-NetIPAddress; 호출: Select-Object; 호출: Get-UbuntuRegistration; 호출: Finish-Result; 호출: Get-Command; 호출: Initialize-WslRuntime; 호출: Initialize-LinuxUser`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
