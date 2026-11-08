# test-deploy-flow.ps1

WSL 배포의 인증·전송·결과·종료 코드·진행 출력·재개 흐름을 검사한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/test-deploy-flow.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/test-deploy-flow.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

임시 키·모의 SSH/SCP와 자식 프로세스를 사용하는 테스트다. 조건부 Write-Host는 출력 검사용 선언이다. 이번 문서 작업에서 실행하지 않았다.

## 함수

- `srcs/set-up/windows-wsl/test-deploy-flow.ps1::Assert-True` — 5행
- `srcs/set-up/windows-wsl/test-deploy-flow.ps1::Write-Host` — 135행 [조건부 선언]

## 입력값

- `srcs/set-up/windows-wsl/test-deploy-flow.ps1 :: Assert-True → $Condition, $Message`
- `srcs/set-up/windows-wsl/test-deploy-flow.ps1 :: Write-Host → $Object`

## 입력값 상세

- `srcs/set-up/windows-wsl/test-deploy-flow.ps1::Assert-True::$Condition` — 타입=bool; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-deploy-flow.ps1::Assert-True::$Message` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-deploy-flow.ps1::Write-Host::$Object` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/test-deploy-flow.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/test-deploy-flow.ps1 → 호출: Set-StrictMode; 호출: Join-Path; 호출: New-Item; 호출: Out-Null; 호출: Copy-Item; 호출: Assert-True; 호출: powershell.exe; 호출: Out-String; 호출: Remove-Item; 호출: Write-Output; 호출: Get-ChildItem; 스크립트 불러오기: (Join-Path $PSScriptRoot 'ssh-key.ps1'); 호출: Invoke-WslNativeCommand; 호출: Test-Path`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
