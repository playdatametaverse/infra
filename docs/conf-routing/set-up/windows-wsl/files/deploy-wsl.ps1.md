# deploy-wsl.ps1

관리 PC에서 대상별 키 준비·전송·WSL 점검 및 설치·재부팅 후 재개를 조율한다.

## 파일

- 대응 소스: `srcs/set-up/windows-wsl/deploy-wsl.ps1`
- [원본 파일](../../../../../srcs/set-up/windows-wsl/deploy-wsl.ps1) · [사용 안내](../../../../../srcs/set-up/windows-wsl/README.md) · [묶음 README](../README.md)

직접 실행 기본 모드는 Check다. deployment-output.ps1과 ssh-key.ps1을 불러오고 install-wsl.ps1을 전송한다. Check도 최초 키 생성·등록은 수행할 수 있다. 첫 오류 후 남은 대상은 NotRun으로 표시한다.

## 함수

분석기에서 해당 선언을 찾지 못했다. 선언이 없다는 사실만으로 실행 시 입력이나 외부 의존성이 없다고 판단하지 않는다.

## 입력값

- `srcs/set-up/windows-wsl/deploy-wsl.ps1 :: <script> → $Mode, $LastOctet, $AdditionalOctets, $Targets, $IdentityFile, $LinuxPassword, $RebootWaitSeconds, $ResetPassword`

## 입력값 상세

- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$Mode` — 타입=string; 기본='Check'; 필수=false; 별칭=없음; 허용/검증=[ValidateSet('Check', 'Install')]
- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$LastOctet` — 타입=int[]; 기본=@(); 필수=false; 별칭='p'; 허용/검증=[ValidateRange(1, 254)]
- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$AdditionalOctets` — 타입=int[]; 기본=@(); 필수=false; 별칭=없음; 허용/검증=[ValidateRange(1, 254)]
- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$Targets` — 타입=string[]; 기본=@(); 필수=false; 별칭=없음; 허용/검증=[ValidatePattern('^192\.168\.0\.([1-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-4])$')]
- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$IdentityFile` — 타입=string; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$LinuxPassword` — 타입=Security.SecureString; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음
- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$RebootWaitSeconds` — 타입=int; 기본=900; 필수=false; 별칭=없음; 허용/검증=[ValidateRange(0, 3600)]
- `srcs/set-up/windows-wsl/deploy-wsl.ps1::<script>::$ResetPassword` — 타입=switch; 기본=미지정; 필수=false; 별칭=없음; 허용/검증=없음

## 선언 조건

- `srcs/set-up/windows-wsl/deploy-wsl.ps1 → PowerShell 5.1 이상`

## 참조 관계

- `srcs/set-up/windows-wsl/deploy-wsl.ps1 → 호출: Set-StrictMode; 호출: Select-Object; 호출: ForEach-Object; 스크립트 불러오기: (Join-Path $PSScriptRoot 'deployment-output.ps1'); 호출: Join-Path; 스크립트 불러오기: (Join-Path $PSScriptRoot 'ssh-key.ps1'); 호출: Get-Command; 호출: Out-Null; 호출: Test-Path; 호출: Write-DeployTrace; 호출: Initialize-WslDeploymentKey; 호출: Resolve-Path; 호출: Get-FileHash; 호출: New-Item; 호출: Get-Date; 호출: Add-Type; 호출: ConvertTo-SecureString; 호출: Read-Host; 호출: Format-Table; 호출: Register-WslDeploymentKey; 호출: Invoke-WslNativeCommand; 호출: New-Object; 호출: Where-Object; 호출: ConvertFrom-Json; 호출: Wait-WslReboot; 호출: Out-String`

## 문서 대조

routing-doc-sync의 sync-powershell.ps1 출력 중 파일·함수·입력값·입력값 상세·선언 조건·참조 관계를 근거로 작성했다. 백틱 안의 명시 파일·함수·입력값 참조는 최종 문서 대조 대상으로 사용한다. 타입·기본값 표현식은 선언을 기록한 것이며 실행해 계산하지 않았다.

동적 호출 대상, 자연어 역할 설명, 서비스 설치·접속 성공은 이 정적 검사만으로 검증되지 않는다. 프로젝트 코드를 실행하거나 서버에 접속하지 않았다.
