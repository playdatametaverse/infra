# save-ssh-password.ps1

현재 Windows 사용자의 DPAPI 비밀번호 저장 파일과 이전 askpass 실행 파일을 준비한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/save-ssh-password.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/save-ssh-password.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

ssh-askpass.cs를 컴파일할 수 있다. 현재 키 기반 배포의 SSH 인증 경로는 아니며, 저장값은 Linux 초기 비밀번호로 재사용될 수 있다. 이 파일의 ResetPassword와 배포 진입점의 사용 거부 옵션을 구분한다.

## 함수

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 입력값

- `srcs/set-up/windows-wsl/save-ssh-password.ps1 :: <script> → $ResetPassword`

## 입력값 상세

- `srcs/set-up/windows-wsl/save-ssh-password.ps1::<script>::$ResetPassword` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/save-ssh-password.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/save-ssh-password.ps1 → 호출: Set-StrictMode; 호출: Join-Path; 호출: Test-Path; 호출: Write-Host; 호출: Get-Item; 호출: New-Item; 호출: Out-Null; 호출: New-Object; 호출: Set-Acl; 동적 호출(대상 미확정): $compiler; 호출: Read-Host; 호출: Add-Type`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
