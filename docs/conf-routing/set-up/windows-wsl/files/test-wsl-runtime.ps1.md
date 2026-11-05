# test-wsl-runtime.ps1

구형 WSL의 옵션 확인·업데이트·기반 설치·재부팅 요구 처리를 검사한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/test-wsl-runtime.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/test-wsl-runtime.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

WSL 명령과 Windows 기능 조회를 테스트 상태로 대체한다. 실제 시스템 업데이트 성공을 증명하지 않는다. 이번 작업에서 실행하지 않았다.

## 함수

- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Assert-True` — 5행
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::New-State` — 23행
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Reset-Scenario` — 27행
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Invoke-TestRuntimeWsl` — 35행
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Get-WindowsOptionalFeature` — 43행
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Test-RebootPending` — 47행

## 입력값

- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1 :: Assert-True → $Condition, $Message`
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1 :: New-State → $HelpText, $VersionExit, $Platform`
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1 :: Reset-Scenario → $States, $ExitCodes, $Pending`
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1 :: Get-WindowsOptionalFeature → $Online, $FeatureName`

## 입력값 상세

- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Assert-True::$Condition` — 타입=bool; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Assert-True::$Message` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::New-State::$HelpText` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::New-State::$VersionExit` — 타입=int; 기본=0; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::New-State::$Platform` — 타입=string; 기본='Enabled'; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Reset-Scenario::$States` — 타입=object[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Reset-Scenario::$ExitCodes` — 타입=int[]; 기본=@(0); 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Reset-Scenario::$Pending` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Get-WindowsOptionalFeature::$Online` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1::Get-WindowsOptionalFeature::$FeatureName` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/test-wsl-runtime.ps1 → 호출: Set-StrictMode; 호출: Join-Path; 호출: Assert-True; 스크립트 불러오기: ([scriptblock]::Create($function.Extent.Text)); 호출: Reset-Scenario; 호출: New-State; 호출: Initialize-WslRuntime; 호출: Out-Null; 호출: Write-Output`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
