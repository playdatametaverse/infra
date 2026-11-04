# SSH/SCP를 통한 WSL2 + Ubuntu 24.04 설치

코드의 파일·함수 위치는 [통합 라우팅 문서](../../../docs/conf-routing/ROUTING-README.md)를 참고한다.

대상은 `playdata@192.168.0.1`~`.254` 중 명시한 PC이다. 내 Windows PC의 PowerShell에서 실행한다. `-p`는 포트가 아니라 IP의 마지막 자리이며 SSH 포트는 기존 접속 설정을 사용한다.
Windows 10 21H2(build 19044) 이상, x86-64 CPU, BIOS 가상화, 원격 SSH 세션의 관리자 권한과 인터넷 연결이 필요하다.

## 사용법

현재 폴더에서 WSL 설치를 한 번에 시작하려면 다음 명령을 실행한다. 방화벽 설정은 포함하지 않는다.

```powershell
# 지정한 PC에 WSL2와 Ubuntu 24.04 설치 (기본 모드: Install)
.\set-up.ps1 -p 201 202 203 204

# 설치 없이 점검만 실행
.\set-up.ps1 -p 201 202 203 204 -Mode Check
```

SSH 키가 없으면 자동 생성하고, 공개키 최초 등록 시 PC별 SCP 전송과 SSH 실행에서 비밀번호를 각각 한 번 입력한다. Ubuntu 설치 후 Linux 사용자 `playdata`와 호스트 이름 `node<IP 끝자리>`도 자동 설정한다. Windows 재부팅이 필요하면 해당 PC를 직접 재부팅하고 내 PC의 실행 창을 유지한다. 기본 15분 동안 부팅 시각 변경을 기다린 뒤 설치를 자동으로 이어간다. 자동 재부팅 명령이나 예약 작업은 만들지 않는다.

호스트 키는 먼저 각 PC에서 확인한 지문과 비교하여 신뢰 등록한다. 예: `ssh playdata@192.168.0.201`.
호스트 키 검증을 끄거나 변경된 키를 자동 승인하지 않는다.

```powershell
# 먼저 한 대의 설치 조건만 조회한다. 원격 홈 폴더로 점검 스크립트는 전송된다.
C:\database\srcs\set-up\windows-wsl\deploy-wsl.ps1 -p 201

# 점검 결과를 확인한 뒤 한 대에 설치한다.
C:\database\srcs\set-up\windows-wsl\deploy-wsl.ps1 -Mode Install -p 201

# 첫 PC 검증 후 나머지 세 대에 설치한다.
C:\database\srcs\set-up\windows-wsl\deploy-wsl.ps1 -Mode Install -p 202 203 204

# 네 대 전체를 실행하거나 재부팅 후 이어서 진행한다.
C:\database\srcs\set-up\windows-wsl\deploy-wsl.ps1 -Mode Install -p 201 202 203 204

# SSH 키가 있다면 지정한다. 키를 자동 생성하거나 원격 계정에 등록하지 않는다.
C:\database\srcs\set-up\windows-wsl\deploy-wsl.ps1 -Mode Install -p 201 202 203 204 -IdentityFile C:\Users\Playdata\.ssh\my_key
```

키를 지정하지 않으면 Windows 기본 `ssh-keygen`으로 전용 Ed25519 키를 최초 한 번 만든다.
개인키 위치는 `%LOCALAPPDATA%\WslDeploy\keys\id_ed25519`이다. 암호 문구 없는 무인 배포용 키이며 폴더 접근을 현재 사용자와 SYSTEM으로 제한한다. 개인키는 원격 PC로 보내지 않는다.

각 대상에서 키 인증을 먼저 확인하고, 이미 되면 등록을 건너뛴다. 처음 등록하는 PC는 등록 스크립트의 SCP 전송과 SSH 실행에서 `playdata` 비밀번호를 각각 한 번 직접 입력해야 한다. 등록 본문을 파일로 전송하고 해시를 확인한 뒤 짧은 명령으로 실행하므로 CMD 명령줄 길이 제한을 피한다. 등록 후 키 인증을 다시 확인한 뒤 SCP/설치를 진행한다.
`Check` 모드도 최초 키 생성/등록은 수행할 수 있지만 WSL 설치는 하지 않는다.

원격 sshd의 실제 공개키 설정을 조회한다. 기본 관리자 공유 키 파일 또는 해당 사용자의 기본 authorized_keys만 지원하며, 다른 경로/사용자 정의 설정이면 중단한다.
관리자 공유 파일 등록은 사용자 승인을 받은 범위이며 다른 관리자 계정에도 같은 키가 사용될 수 있다. 기존 키 내용은 보존하고 변경 전 백업하며, 같은 키가 있으면 추가하지 않는다.
SSH 호스트 키 검증은 그대로 유지한다. 처음 보는 서버의 지문은 사용자가 별도로 확인하여 등록해야 한다.

`-IdentityFile`을 지정하면 그 키를 그대로 사용하고 자동 생성/등록은 하지 않는다. `-ResetPassword`는 더 이상 사용하지 않는다.
SSH 인증에는 이전 ssh-askpass 도우미를 사용하지 않는다. 기존 DPAPI 암호화 파일 `%LOCALAPPDATA%\WslDeploy\playdata.dpapi`는 승인한 Linux 초기 비밀번호를 전달하는 용도로 재사용한다. Windows Application Control/Defender 정책도 변경하지 않는다.
이미 열려 있는 SSH 탭의 인증 상태를 재사용하지 않는다. 로컬 PowerShell은 배포 스크립트 실행을 허용해야 한다. 원격 실행은 승인된 `-ExecutionPolicy RemoteSigned`를 해당 프로세스에만 적용한다.
정책으로 차단되면 오류를 확인하고 중단한다. 영구 실행 정책과 UAC 설정은 변경하지 않으며, 그룹 정책 제한을 우회하지 않는다.

## 동작과 제한

- 기존 전용 SSH 키를 재사용하고, 키 인증이 되는 대상은 공개키 등록을 건너뛴다.
- `Check`는 기존 Ubuntu를 시작하거나 Linux 계정을 변경하지 않는다. 기본 사용자가 root이면 `InitializationRequired`, 일반 사용자가 등록되어 있으면 `Ready`로 안내한다. 이 결과만으로 호스트 이름/실제 실행까지 검증한 것은 아니다.
- `Install`은 이미 등록된 Ubuntu 24.04 WSL2의 재설치를 건너뛰고, Linux 실행 검증과 사용자/호스트 이름 설정은 이어서 수행한다.
- SSH/SCP 인증과 원격 상태 조회는 매번 필요하다. 테스트 스크립트는 배포 중 호출하지 않는다.
- `-p 201 202`처럼 IP 끝자리를 공백으로 나열한다. `192.168.0`은 고정이며 지정한 PC만 처리한다. 대상 생략은 오류로 중단한다. 기존 `-Targets`도 지원하지만 `-p`와 함께 사용할 수 없다.
- `deploy-wsl.ps1`의 기본 모드는 조회(`Check`)이고 `set-up.ps1`의 기본 모드는 설치(`Install`)이다. 설치 없이 확인하려면 두 진입점 모두 `-Mode Check`를 명시한다.
- SCP로 사용자 홈에 고유 이름의 설치 스크립트를 보내고 SHA256이 일치하는지 검증한 후 실행한다. 전송본은 감사/확인을 위해 남긴다.
- 실제 PC IP, 관리자 권한, Windows 빌드, CPU/가상화, 재부팅 대기를 먼저 확인한다. 디스크 여유 공간은 출력하며 설치 용량을 보장하지는 않는다.
- `Install`은 WSL 런타임과 실제 지원 옵션을 먼저 확인한다. 구형 WSL에 설치/기본 사용자 설정 옵션이 없으면, 지원되는 `wsl --update --web-download`로 업데이트한 뒤 다시 검사한다. `--web-download`가 없으면 지원되는 `wsl --update`를 사용한다. 이미 필요한 기능이 갖춰져 있으면 업데이트를 건너뛴다.
- WSL 기반 또는 VirtualMachinePlatform이 없으면 지원되는 `wsl --install --no-distribution`으로 기반만 설치한다. `--web-download`도 지원될 때만 사용한다. 업데이트와 기반 설치는 각각 한 번만 시도하며, 실패하거나 실행 후에도 준비되지 않으면 원인을 출력하고 중단한다. 배포판 설치에 사용하지 않는 `--no-distribution`은 그 단계의 필수 옵션으로 요구하지 않는다.
- 신규 배포판의 기본 버전을 WSL2로 설정한 뒤 Ubuntu 24.04를 `--no-launch`로 설치한다. 기존 배포판의 버전 변환, 삭제, 초기화는 하지 않는다.
- `Install`에서 `RebootRequired`를 받으면 원격 PC의 수동 재부팅을 기본 900초 기다린다. SSH 접속 성공뿐 아니라 실제 부팅 시각이 바뀐 것을 확인한 뒤 설치 스크립트를 다시 전송·실행한다. PC별 재개는 최대 두 번이며 현재 PC 처리를 마친 후 다음 PC로 진행한다. `Check`에서는 기다리거나 재개하지 않는다.
- 대기 시간을 바꾸려면 두 진입점에서 `-RebootWaitSeconds 1800`처럼 지정한다(0~3600초). `0`은 대기를 끈다. 대기 종료나 재개 횟수 초과 시 `RebootRequired`를 미완료 상태로 남기고 다음 대상으로 진행한다. 로컬 창을 닫은 경우 자동 재개하지 않으며 같은 명령을 다시 실행하면 된다. 원격 자동 재부팅, 예약 작업, 영구 재개 에이전트는 사용하지 않는다.
- 배포판은 SSH 로그인 사용자 `playdata` 소유로 설치한다. 배포판 등록 자체가 완료되지 않은 경우에는 `InitializationRequired`로 안내한다.
- Linux 초기 설정은 `install-wsl.ps1` 안에서 처리한다. `playdata`가 없으면 홈 디렉터리와 Bash 계정을 생성하고 초기 비밀번호를 설정한다. 일반 sudo 그룹에 추가하며 비밀번호 없는 sudo 규칙은 만들지 않는다. 기존 정상 계정의 비밀번호와 다른 사용자 계정은 유지한다. 기존 계정이 시스템 계정이거나 비밀번호가 잠김/비어 있음이면 자동 변경하지 않고 오류로 안내한다.
- `node201`처럼 대상 IP 끝자리로 Linux 호스트 이름을 정한다. `/etc/wsl.conf`의 `[user] default`와 `[network] hostname`, `/etc/hostname`, 현재 호스트 이름을 설정한다. `/etc/hosts`에는 필요한 별명만 추가한다. 나머지 설정을 보존하고, 변경 전 원본은 각 파일의 `.wsl-deploy.bak`으로 최초 한 번 보관한다. Windows PC 이름은 변경하지 않는다.
- 기본 사용자는 `wsl --manage Ubuntu-24.04 --set-default-user playdata`로 적용한다. 기존 Ubuntu가 있더라도 이 옵션이 없으면 먼저 런타임 업데이트를 시도한다. 업데이트 후에도 옵션이 없으면 계정 생성 전에 중단한다. 실행 중인 배포판을 스크립트에서 강제로 종료하지 않는다.
- `Complete`는 WSL2 등록, 실제 `uname -m`의 x86_64, Ubuntu 24.04, 기본 사용자 `playdata`, 현재 호스트 이름 `node<IP 끝자리>`를 확인한 상태다. 신규 계정 생성 중 중단되면 `/var/lib/wsl-deploy/playdata-password.pending`을 이용해 다음 실행에서 초기 비밀번호 설정을 이어간다.
- 로컬 키 준비, SSH 키 인증/등록, 설치 파일 전송, 원격 설치·점검 단계를 표시한다. SSH/SCP 출력은 수신한 줄부터 바로 보여주고, 결과 메시지와 마지막 진단 20줄만 별도로 보관한다. 원격 프로세스에는 `WSL_UTF8=1`을 설정하여 지원되는 WSL의 출력 인코딩을 맞춘다. 외부 프로그램 자체가 출력을 버퍼링하거나 출력하지 않는 구간은 즉시 표시할 수 없다.
- `deployment-output.ps1`은 재부팅 대기와 진행 기록을 담당한다. 로그는 내 PC의 `%LOCALAPPDATA%\WslDeploy\logs\deploy-*.log`에 저장하며 실행할 때 정확한 경로를 표시한다. 비밀번호 표준입력은 기록하지 않는다. 최종 표에는 미완료 PC와 다시 실행할 명령을 표시한다. 로컬 키 준비처럼 로그 준비 이전 단계의 실패는 화면에만 출력될 수 있다.
- 첫 실패에서 이후 PC 작업을 중단한다. 실패한 PC는 `Failed`, 남은 PC는 `NotRun`으로 표시하고 실패 단계와 원래 오류를 남긴다. 원격 작업 전 로컬 준비가 실패하면 모든 대상이 `NotRun`이다. 앞서 성공한 PC의 설치를 되돌리지는 않는다.
- 정상 결과 메시지를 받았더라도 SSH가 비정상 종료하면 실패로 처리한다. `deploy-wsl.ps1`은 실패 시 종료 코드 1, 오류 없이 종료하면 0을 반환하며 `set-up.ps1`이 그대로 전달한다. `RebootRequired`와 `InitializationRequired`는 오류와 구분하므로 종료 코드 0이어도 설치 완료를 뜻하지 않는다. 결과의 상태를 함께 확인한다.
- 방화벽, Defender, SSH, portproxy, WSL 자원 제한, DB/Kafka 설정은 변경하지 않는다.
- 패키지 설치/다운로드가 오래 걸릴 수 있다. 출력을 확인하고, 연결이 끊기면 상태부터 다시 조회한다.

## Linux 초기 비밀번호

`Install`에서는 기존 DPAPI 저장값을 로컬 Windows 사용자로 복호화해 사용한다. 저장값이 없으면 선택한 PC들에 사용할 초기 비밀번호를 한 번 입력받는다. `Check`에서는 읽거나 묻지 않는다. 비밀번호는 SCP 전송 스크립트, 명령줄 인수, 결과 로그에 넣지 않으며 SSH와 Linux `chpasswd`의 표준입력으로 전달한다. SSH 로그인 비밀번호는 변경하지 않는다.

별도 초기 비밀번호가 필요하면 두 진입점 모두 SecureString을 받을 수 있다.

```powershell
# 입력값을 파일에 저장하지 않고 이번 신규 Linux 계정 생성에만 사용한다.
$linuxPassword = Read-Host 'Linux 초기 비밀번호' -AsSecureString
.\set-up.ps1 -p 201 202 203 204 -LinuxPassword $linuxPassword
```

재실행은 기존 계정의 비밀번호를 재설정하지 않는다. 자동 생성 중 실패해 초기 설정 표시가 남아 있는 계정만 이어서 설정한다.

로컬 검증: `powershell.exe -NoProfile -File .\test-linux-initialization.ps1`. 원격 설치나 계정 변경 없이 PowerShell 구문, 초기 설정 흐름, 설정 보존/재실행 동작을 검사한다. 설정 파일 검사에는 로컬 Python 3이 필요하다.

구형 WSL 대응 검증: `powershell.exe -NoProfile -File .\test-wsl-runtime.ps1`. 실제 WSL 명령과 Windows 기능 조회를 대체하여 업데이트 순서, 재부팅 대기, 반복 실행, 업데이트 실패 등 13개 시나리오를 검사한다.

배포 흐름 검증: `powershell.exe -NoProfile -File .\test-deploy-flow.ps1`. 임시 키와 모의 SSH/SCP를 사용해 `set-up.ps1 -p ...` 기본 인증 경로의 16개 시나리오를 확인한다. 로컬 준비 실패, 등록·전송·원격 오류, 미실행 대상 표시, 종료 코드 전달, 비밀번호 표준입력 전달, 재부팅 후 재개·대기 해제·재개 횟수 제한과 로그의 비밀번호 누락을 검사한다. 별도 자식 프로세스로 종료 전 출력 표시와 표준 오류 보존도 검증한다. 실제 원격 PC에는 접속하지 않는다.

재부팅 감지 검증: `powershell.exe -NoProfile -File .\test-wsl-reboot.ps1`. 가상 시계와 모의 SSH 응답으로 연결 끊김, 부팅 시각 변경, 제한 시간, 잘못된 응답을 검사한다. 실제 대기나 원격 변경은 하지 않는다.

공식 참고: https://learn.microsoft.com/en-us/windows/wsl/install

명령 옵션: https://learn.microsoft.com/en-us/windows/wsl/basic-commands

WSL 사용자/호스트 설정: https://learn.microsoft.com/en-us/windows/wsl/wsl-config
