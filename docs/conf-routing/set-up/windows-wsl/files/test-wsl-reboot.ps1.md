# test-wsl-reboot.ps1

재부팅 복귀 대기의 연결 단절·부팅 시각 변경·시간 초과를 검사한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/test-wsl-reboot.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/test-wsl-reboot.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

Get-Date·Start-Sleep·ssh.exe를 대체해 실제 대기와 원격 변경 없이 검사하는 테스트다. 이번 작업에서 실행하지 않았다.

## 함수

- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Assert-True` — 5행
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Reset-Probe` — 10행
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Get-Date` — 16행
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Start-Sleep` — 17행
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::ssh.exe` — 18행

## 입력값

- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1 :: Assert-True → $Condition, $Message`
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1 :: Reset-Probe → $Responses`
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1 :: Start-Sleep → $Seconds`

## 입력값 상세

- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Assert-True::$Condition` — 타입=bool; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Assert-True::$Message` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Reset-Probe::$Responses` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1::Start-Sleep::$Seconds` — 타입=int; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/test-wsl-reboot.ps1 → 호출: Set-StrictMode; 스크립트 불러오기: (Join-Path $PSScriptRoot 'deployment-output.ps1'); 호출: Join-Path; 호출: Reset-Probe; 호출: Wait-WslReboot; 호출: Assert-True; 호출: Out-Null; 호출: Write-Output`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
