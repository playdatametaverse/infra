# inspect-wsl.ps1

현재 Windows PC의 WSL·배포판·네트워크·시스템 상태를 조회한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/inspect-wsl.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/inspect-wsl.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

진단 과정의 Linux 조회가 배포판을 시작할 수 있다. deploy-wsl의 Check 모드와 같은 무기동 조회로 취급하지 않는다.

## 함수

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 입력값

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 입력값 상세

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 선언 조건

- `srcs/set-up/windows-wsl/inspect-wsl.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/inspect-wsl.ps1 → 호출: New-Object; 호출: Test-Path; 호출: Get-ChildItem; 호출: Get-ItemProperty; 호출: wsl.exe; 호출: Out-String; 호출: Get-WindowsOptionalFeature; 호출: Get-AppxPackage; 호출: Select-Object; 호출: Get-NetIPAddress; 호출: Get-CimInstance; 호출: ConvertTo-Json`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
