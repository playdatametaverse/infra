# ssh-password.ps1

이전 SSH askpass 인증을 위한 외부 프로그램 호출 보조 함수다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/ssh-password.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/ssh-password.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

현재 deploy-wsl.ps1에서는 호출하지 않는다. 저장 비밀번호 사용 시 askpass 환경을 준비하는 보관 코드이며 현재 배포 인증 흐름과 구분한다.

## 함수

- `srcs/set-up/windows-wsl/ssh-password.ps1::Invoke-WslSshProgram` — 2행

## 입력값

- `srcs/set-up/windows-wsl/ssh-password.ps1 :: Invoke-WslSshProgram → $Program, $Arguments, $TargetIp, $UseSavedPassword`

## 입력값 상세

- `srcs/set-up/windows-wsl/ssh-password.ps1::Invoke-WslSshProgram::$Program` — 타입=string; 기본=미지정; 필수=true; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-password.ps1::Invoke-WslSshProgram::$Arguments` — 타입=string[]; 기본=미지정; 필수=true; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-password.ps1::Invoke-WslSshProgram::$TargetIp` — 타입=string; 기본=미지정; 필수=true; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/ssh-password.ps1::Invoke-WslSshProgram::$UseSavedPassword` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 참조 관계

- `srcs/set-up/windows-wsl/ssh-password.ps1 → 호출: Join-Path; 호출: Test-Path; 동적 호출(대상 미확정): $Program`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
