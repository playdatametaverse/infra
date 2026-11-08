# set-up.ps1

사용자가 IP 끝자리로 WSL 설치·점검을 시작하는 진입점이다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/set-up.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/set-up.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

기본 모드는 Install이다. 입력값을 deploy-wsl.ps1로 전달하고 종료 코드를 유지한다. -p는 SSH 포트가 아니라 대상 IP의 마지막 자리다.

## 함수

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 입력값

- `srcs/set-up/windows-wsl/set-up.ps1 :: <script> → $LastOctet, $AdditionalOctets, $Mode, $IdentityFile, $LinuxPassword, $RebootWaitSeconds, $ResetPassword`

## 입력값 상세

- `srcs/set-up/windows-wsl/set-up.ps1::<script>::$LastOctet` — 타입=int[]; 기본=@(); 필수=false; 별칭='p'; 허용/검증=[ValidateRange(1, 254)]
- `srcs/set-up/windows-wsl/set-up.ps1::<script>::$AdditionalOctets` — 타입=int[]; 기본=@(); 필수=false; 별칭=없음; 허용/검증=[ValidateRange(1, 254)]
- `srcs/set-up/windows-wsl/set-up.ps1::<script>::$Mode` — 타입=string; 기본='Install'; 필수=false; 별칭=없음; 허용/검증=[ValidateSet('Check', 'Install')]
- `srcs/set-up/windows-wsl/set-up.ps1::<script>::$IdentityFile` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/set-up.ps1::<script>::$LinuxPassword` — 타입=Security.SecureString; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/set-up.ps1::<script>::$RebootWaitSeconds` — 타입=int; 기본=900; 필수=false; 별칭=없음; 허용/검증=[ValidateRange(0, 3600)]
- `srcs/set-up/windows-wsl/set-up.ps1::<script>::$ResetPassword` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/set-up.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/set-up.ps1 → 동적 호출(대상 미확정): (Join-Path $PSScriptRoot 'deploy-wsl.ps1'); 호출: Join-Path`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
