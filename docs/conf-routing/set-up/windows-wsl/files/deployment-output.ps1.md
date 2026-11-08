# deployment-output.ps1

진행 로그와 수동 재부팅 후 복귀 대기를 담당한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/deployment-output.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/deployment-output.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

Write-DeployTrace는 활성 로그와 화면에 기록한다. Wait-WslReboot는 SSH 응답과 실제 부팅 시각 변경을 확인하며 원격 재부팅 명령을 보내지 않는다.

## 함수

- `srcs/set-up/windows-wsl/deployment-output.ps1::Write-DeployTrace` — 3행
- `srcs/set-up/windows-wsl/deployment-output.ps1::Wait-WslReboot` — 11행

## 입력값

- `srcs/set-up/windows-wsl/deployment-output.ps1 :: Write-DeployTrace → $Message`
- `srcs/set-up/windows-wsl/deployment-output.ps1 :: Wait-WslReboot → $Ip, $Options, $PreviousBootTime, $TimeoutSeconds`

## 입력값 상세

- `srcs/set-up/windows-wsl/deployment-output.ps1::Write-DeployTrace::$Message` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/deployment-output.ps1::Wait-WslReboot::$Ip` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/deployment-output.ps1::Wait-WslReboot::$Options` — 타입=string[]; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/deployment-output.ps1::Wait-WslReboot::$PreviousBootTime` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/deployment-output.ps1::Wait-WslReboot::$TimeoutSeconds` — 타입=int; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 참조 관계

- `srcs/set-up/windows-wsl/deployment-output.ps1 → 호출: Write-Host; 호출: Get-Date; 호출: Write-DeployTrace; 호출: ssh.exe; 호출: Where-Object; 호출: Start-Sleep`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
