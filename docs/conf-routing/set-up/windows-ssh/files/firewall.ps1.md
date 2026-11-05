# firewall.ps1

관리 PC에서 원격 방화벽 작업을 시작하는 진입점이다.

## 파일

- 대응 소스: `srcs/set-up/windows-ssh/firewall.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-ssh/firewall.ps1) · [사용 안내](../../../../../srcs/set-up/windows-ssh/README.md) · [묶음 README](../README.md)

param 선언 대신 $args를 Read-FirewallOptions에 전달한다. -ip, -Only, -rm, -Preview, -IdentityFile의 의미는 사용 안내를 참고한다. -Preview는 연결 없이 목록만 확인한다.

## 함수

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 입력값

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 입력값 상세

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 선언 조건

- `srcs/set-up/windows-ssh/firewall.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-ssh/firewall.ps1 → 호출: Set-StrictMode; 스크립트 불러오기: (Join-Path $PSScriptRoot 'firewall-common.ps1'); 호출: Join-Path; 호출: Read-FirewallOptions; 호출: Invoke-FirewallDeployment`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
