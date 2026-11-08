# ssh-key.ps1

외부 프로그램 입출력 처리, 배포 전용 SSH 키 준비, 공개키 등록을 담당한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/ssh-key.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/ssh-key.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

전용 키를 생성·재사용하고 등록 후 인증을 확인한다. 기존 호스트 키 검증을 유지한다. Write-DeployTrace 등 호출 환경의 보조 기능을 사용하므로 독립 실행 파일로 취급하지 않는다.

## 함수

- `srcs/set-up/windows-wsl/ssh-key.ps1::Invoke-WslNativeCommand` — 2행
- `srcs/set-up/windows-wsl/ssh-key.ps1::Initialize-WslDeploymentKey` — 29행
- `srcs/set-up/windows-wsl/ssh-key.ps1::Register-WslDeploymentKey` — 74행

## 입력값

- `srcs/set-up/windows-wsl/ssh-key.ps1 :: Invoke-WslNativeCommand → $Program, $Arguments, $InputText, $SendInput`
- `srcs/set-up/windows-wsl/ssh-key.ps1 :: Register-WslDeploymentKey → $Ip, $Key, $Options`

## 입력값 상세

- `srcs/set-up/windows-wsl/ssh-key.ps1::Invoke-WslNativeCommand::$Program` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-key.ps1::Invoke-WslNativeCommand::$Arguments` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-key.ps1::Invoke-WslNativeCommand::$InputText` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-key.ps1::Invoke-WslNativeCommand::$SendInput` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-key.ps1::Register-WslDeploymentKey::$Ip` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-key.ps1::Register-WslDeploymentKey::$Key` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-key.ps1::Register-WslDeploymentKey::$Options` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/ssh-key.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/ssh-key.ps1 → 호출: Get-Command; 호출: Out-Null; 호출: Write-DeployTrace; 호출: Write-Host; 동적 호출(대상 미확정): $Program; 호출: ForEach-Object; 호출: Join-Path; 호출: Test-Path; 호출: New-Item; 호출: Get-Item; 호출: New-Object; 호출: Set-Acl; 호출: Get-Acl; 호출: Invoke-WslNativeCommand; 호출: Get-FileHash; 호출: Remove-Item`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
