# test-password-auth.ps1

이전 askpass 인증 도우미를 임시 자격 증명으로 검사한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/test-password-auth.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/test-password-auth.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

임시 C# 실행 파일을 컴파일하고 저장 경로를 격리한다. 실제 계정·원격 서버를 사용하는 시험이 아니다. 이번 작업에서 실행하지 않았다.

## 함수

- `srcs/set-up/windows-wsl/test-password-auth.ps1::Test-NativeChild` — 40행 [조건부 선언]

## 입력값

- `srcs/set-up/windows-wsl/test-password-auth.ps1 :: Test-NativeChild → $Unused`

## 입력값 상세

- `srcs/set-up/windows-wsl/test-password-auth.ps1::Test-NativeChild::$Unused` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/test-password-auth.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/test-password-auth.ps1 → 호출: Join-Path; 호출: New-Item; 호출: Out-Null; 동적 호출(대상 미확정): "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"; 호출: Add-Type; 동적 호출(대상 미확정): $helper; 스크립트 불러오기: (Join-Path $PSScriptRoot 'ssh-password.ps1'); 호출: Copy-Item; 호출: Invoke-WslSshProgram; 호출: Write-Output; 호출: Test-Path; 호출: Remove-Item`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
