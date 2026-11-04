#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Check', 'Install')][string]$Mode = 'Check',
    [Parameter(Mandatory)][string]$ExpectedIp,
    [Security.SecureString]$LinuxPassword
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$distribution = 'Ubuntu-24.04'

function Finish-Result {
    param([string]$Status, [string]$Detail)
    $bootTime = $null
    if ($Status -eq 'RebootRequired') {
        $bootTime = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToUniversalTime().ToString('o')
    }
    # SSH 종료 코드와 별개로 재부팅/초기화 대기를 구분해 배포 측에 전달한다.
    Write-Output ('WSL_RESULT:' + ([ordered]@{
        Computer = $env:COMPUTERNAME; Ip = $ExpectedIp; Mode = $Mode
        Status = $Status; Detail = $Detail; BootTime = $bootTime
    } | ConvertTo-Json -Compress))
}

function Get-UbuntuRegistration {
    $root = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
    if (Test-Path $root) {
        foreach ($key in Get-ChildItem $root) {
            $value = Get-ItemProperty $key.PSPath
            if ($value.PSObject.Properties['DistributionName'] -and $value.DistributionName -eq $distribution) {
                $value
            }
        }
    }
}

function Test-RebootPending {
    return ((Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or
        (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') -or
        [string](Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform).State -match 'Pending')
}

function Invoke-WslCommand {
    param([string[]]$Arguments)
    & $script:wsl @Arguments | Out-Host
    $script:commandNeedsReboot = $LASTEXITCODE -eq 3010
    if ($LASTEXITCODE -notin @(0, 3010)) {
        throw "wsl.exe 실패: 종료 코드 $LASTEXITCODE. 위의 원본 오류를 확인하세요."
    }
}

function Initialize-WslRuntime {
    param([switch]$NeedDistribution)
    $updated = $false
    $installed = $false
    # 업데이트와 기반 설치는 각각 한 번만 시도한다. 매번 실제 옵션과 기능 상태를 다시 읽는다.
    for ($step = 0; $step -lt 3; $step++) {
        $helpText = (& $script:wsl --help | Out-String) -replace "`0", ''
        & $script:wsl --version *> $null
        $runtimeReady = $LASTEXITCODE -eq 0
        $platformReady = [string](Get-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform).State -eq 'Enabled'
        $required = @('--manage', '--set-default-user')
        if ($NeedDistribution) { $required += @('--install', '--no-launch') }
        $missing = @($required | Where-Object { -not $helpText.Contains($_) })
        if ($runtimeReady -and $platformReady -and -not $missing.Count) {
            return [pscustomobject]@{ RebootRequired = $false; HelpText = $helpText }
        }

        if ((-not $runtimeReady -or $missing.Count) -and $helpText.Contains('--update') -and -not $updated) {
            # 구형 WSL의 설치 옵션 부족은 업데이트 뒤에 다시 판단한다.
            $arguments = @('--update')
            if ($helpText.Contains('--web-download')) { $arguments += '--web-download' }
            $updated = $true
            Write-Output ('WSL 업데이트: wsl ' + ($arguments -join ' ')) | Out-Host
        } elseif ((-not $runtimeReady -or -not $platformReady) -and
            $helpText.Contains('--install') -and $helpText.Contains('--no-distribution') -and -not $installed) {
            # WSL 기반이 없는 PC에서는 배포판 없이 기반만 설치한다.
            $arguments = @('--install', '--no-distribution')
            if ($helpText.Contains('--web-download')) { $arguments += '--web-download' }
            $installed = $true
            Write-Output ('WSL 기반 설치: wsl ' + ($arguments -join ' ')) | Out-Host
        } else {
            $missingText = if ($missing.Count) { $missing -join ', ' } else { '없음' }
            throw "WSL 준비 실패: 런타임=$runtimeReady, VirtualMachinePlatform=$platformReady, 미지원 옵션=$missingText. 지원되는 업데이트/설치 경로가 없거나 실행 후에도 준비되지 않았습니다. Windows/WSL 업데이트 상태를 확인하세요."
        }

        Invoke-WslCommand $arguments
        if ($script:commandNeedsReboot -or (Test-RebootPending)) {
            return [pscustomobject]@{ RebootRequired = $true; HelpText = '' }
        }
    }
    throw 'WSL 업데이트/기반 설치 후에도 필요한 기능을 확인하지 못했습니다.'
}

function Invoke-LinuxProcess {
    param([string[]]$Arguments, [string]$InputText = '')
    # 명령 인수에는 고정 명령/검증한 노드명만 넣고, 본문과 비밀번호는 표준입력으로 보낸다.
    foreach ($argument in $Arguments) {
        if ($argument -notmatch '^[a-zA-Z0-9_./=-]+$') { throw '허용하지 않는 Linux 명령 인수입니다.' }
    }
    $start = New-Object Diagnostics.ProcessStartInfo
    $start.FileName = $script:wsl
    $start.Arguments = '-d Ubuntu-24.04 -u root --exec ' + ($Arguments -join ' ')
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardInput = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $start.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
    $start.StandardErrorEncoding = [Text.UTF8Encoding]::new($false)
    $process = New-Object Diagnostics.Process
    $process.StartInfo = $start
    $bytes = $null
    try {
        [void]$process.Start()
        $stdout = $process.StandardOutput.ReadToEndAsync()
        $stderr = $process.StandardError.ReadToEndAsync()
        # PowerShell 5.1의 파이프가 덧붙이는 CRLF를 피한다. 비밀번호는 파일로 저장하지 않는다.
        $bytes = [Text.Encoding]::UTF8.GetBytes($InputText.Replace("`r`n", "`n"))
        $process.StandardInput.BaseStream.Write($bytes, 0, $bytes.Length)
        $process.StandardInput.Close()
        $process.WaitForExit()
        $output = $stdout.GetAwaiter().GetResult()
        $errorText = $stderr.GetAwaiter().GetResult()
        if ($process.ExitCode -ne 0) { throw "Linux 초기 설정 실패 ($($process.ExitCode)): $errorText" }
        return $output
    } finally {
        if ($bytes) { [Array]::Clear($bytes, 0, $bytes.Length) }
        $process.Dispose()
    }
}

function Initialize-LinuxUser {
    param([string]$NodeName, [Security.SecureString]$Password)
    if ($NodeName -notmatch '^node([1-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-4])$') { throw '잘못된 노드 이름입니다.' }
    $helpText = (& $script:wsl --help | Out-String) -replace "`0", ''
    if (-not $helpText.Contains('--set-default-user')) {
        throw '기본 사용자 자동 설정에는 --manage --set-default-user를 지원하는 WSL이 필요합니다. WSL 업데이트 후 다시 실행하세요.'
    }
    $prepare = @'
set -euo pipefail
export LC_ALL=C
# 생성 중 실패한 계정은 다음 실행에서 비밀번호 설정을 이어간다.
state=/var/lib/wsl-deploy
pending=$state/playdata-password.pending
for tool in python3 useradd usermod chpasswd passwd hostname; do command -v "$tool" >/dev/null; done
getent group sudo >/dev/null
if [ -L "$state" ] || [ -L "$pending" ]; then echo 'Initialization state is a symlink; stopped.' >&2; exit 1; fi
if id playdata >/dev/null 2>&1; then
    if [ "$(id -u playdata)" -lt 1000 ]; then echo 'playdata is a system account; stopped.' >&2; exit 1; fi
    if [ ! -f "$pending" ] && [ "$(passwd -S playdata | awk '{print $2}')" != P ]; then
        echo 'Existing playdata password is locked or empty; manual confirmation required.' >&2; exit 1
    fi
else
    if [ -e /home/playdata ] || [ -L /home/playdata ]; then echo 'Unowned existing /home/playdata; stopped.' >&2; exit 1; fi
    install -d -m 700 "$state"
    install -m 600 /dev/null "$pending"
    useradd --create-home --shell /bin/bash playdata
fi
if [ -f "$pending" ]; then printf 'WSL_PASSWORD_REQUIRED\n'; fi
'@
    $prepared = Invoke-LinuxProcess @('/bin/bash', '-s') ($prepare + "`n")
    if ($prepared -match '(?m)^WSL_PASSWORD_REQUIRED\r?$') {
        if (-not $Password -or $Password.Length -eq 0) { throw 'Linux 초기 비밀번호가 필요합니다. deploy-wsl.ps1로 실행하거나 -LinuxPassword에 SecureString을 지정하세요.' }
        $pointer = [IntPtr]::Zero
        $plain = $null
        try {
            $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Password)
            $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
            if ($plain -match '[\r\n\x00]') { throw '비밀번호에는 줄바꿈이나 NUL을 사용할 수 없습니다.' }
            Invoke-LinuxProcess @('/usr/sbin/chpasswd') ("playdata:" + $plain + "`n") | Out-Null
        } finally {
            $plain = $null
            if ($pointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
        }
    }
    $configure = @'
set -euo pipefail
export LC_ALL=C
node=$1
# Ubuntu의 기본 sudo 그룹을 사용한다. 비밀번호 없는 sudo 규칙은 만들지 않는다.
if ! id -nG playdata | tr ' ' '\n' | grep -qx sudo; then usermod -aG sudo playdata; fi
python3 - "$node" <<'PY'
from pathlib import Path
import re
import sys

def update_config(text, hostname):
    # 다른 섹션/주석은 보존하고 요청한 두 설정만 수정한다.
    wanted = {('network', 'hostname'): hostname, ('user', 'default'): 'playdata'}
    seen = set()
    section = ''
    result = []
    def finish_section():
        for (group, key), value in wanted.items():
            if group == section and (group, key) not in seen:
                result.append(f'{key}={value}\n')
                seen.add((group, key))
    for line in text.splitlines(keepends=True):
        header = re.match(r'^\s*\[([^]]+)\]\s*(?:[#;].*)?$', line.strip())
        if header:
            finish_section()
            section = header.group(1).lower()
        setting = re.match(r'^\s*([^#;=\s]+)\s*=', line)
        pair = (section, setting.group(1).lower()) if setting else None
        if pair in wanted:
            if pair not in seen:
                result.append(f'{pair[1]}={wanted[pair]}\n')
                seen.add(pair)
        else:
            result.append(line if line.endswith('\n') else line + '\n')
    finish_section()
    for (group, key), value in wanted.items():
        if (group, key) not in seen:
            result.append(f'\n[{group}]\n{key}={value}\n')
    return ''.join(result)

def save_if_changed(path, content):
    if path.is_symlink():
        raise RuntimeError(f'Refusing to replace symlink: {path}')
    previous = path.read_text() if path.exists() else None
    if previous != content:
        if previous is not None:
            backup = path.with_name(path.name + '.wsl-deploy.bak')
            if not backup.exists():
                with backup.open('x') as stream:
                    stream.write(previous)
        path.write_text(content)

def configure(etc, node):
    config = etc / 'wsl.conf'
    old = config.read_text() if config.exists() else ''
    save_if_changed(config, update_config(old, node))
    save_if_changed(etc / 'hostname', node + '\n')
    hosts = etc / 'hosts'
    old_hosts = hosts.read_text()
    # 기존 별명을 보존하고, 재시작 전에도 sudo가 새 호스트 이름을 찾도록 한다.
    aliases = [name for line in old_hosts.splitlines() for name in line.split('#', 1)[0].split()[1:]]
    if node not in aliases:
        save_if_changed(hosts, old_hosts.rstrip('\n') + f'\n127.0.1.1\t{node}\n')

if __name__ == '__main__':
    configure(Path('/etc'), sys.argv[1])
PY
hostname "$node"
rm -f /var/lib/wsl-deploy/playdata-password.pending
printf 'WSL_USER_CONFIGURED\n'
'@
    Invoke-LinuxProcess @('/bin/bash', '-s', '--', $NodeName) ($configure + "`n") | Out-Null
    Invoke-WslCommand @('--manage', $distribution, '--set-default-user', 'playdata')
    # 지정 사용자를 강제하지 않은 실행으로 기본 사용자와 현재 호스트 이름을 검증한다.
    $actualUser = (& $script:wsl -d $distribution --exec id -un | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $actualUser -ne 'playdata') { throw "기본 Linux 사용자 확인 실패: $actualUser" }
    $actualHost = (& $script:wsl -d $distribution --exec hostname | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $actualHost -ne $NodeName) { throw "Linux 호스트 이름 확인 실패: $actualHost" }
}

try {
    # 고정 접두사 아래 1~254번 호스트를 허용하고 실제 접속 PC의 주소와 대조한다.
    if ($ExpectedIp -notmatch '^192\.168\.0\.([1-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-4])$') {
        throw '대상 IP는 192.168.0.1~192.168.0.254 범위여야 합니다.'
    }
    $addresses = @(Get-NetIPAddress -AddressFamily IPv4 | Select-Object -ExpandProperty IPAddress)
    if ($ExpectedIp -notin $addresses) { throw '접속한 PC의 실제 IP가 배포 대상과 다릅니다.' }
    # 조회 모드는 기존 배포판을 시작하지 않는다. 설치 모드는 초기 설정까지 이어간다.
    $existing = @(Get-UbuntuRegistration)
    if ($existing.Count -gt 1) { throw '동일 이름의 배포판 등록이 여러 개입니다.' }
    if ($existing.Count -eq 1 -and $existing[0].Version -ne 2) { throw '기존 Ubuntu-24.04가 WSL2가 아닙니다. 자동 변환하지 않습니다.' }
    if ($existing.Count -eq 1 -and $Mode -eq 'Check') {
        if (-not $existing[0].PSObject.Properties['DefaultUid'] -or $existing[0].DefaultUid -eq 0) {
            Finish-Result 'InitializationRequired' 'Ubuntu-24.04 WSL2가 있습니다. Install 모드에서 playdata 사용자와 노드 이름을 설정합니다.'
        } else {
            Finish-Result 'Ready' 'Ubuntu-24.04 WSL2와 일반 사용자가 등록되어 있습니다. Install 모드에서 playdata 및 노드 이름을 확인합니다.'
        }
        exit 0
    }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw '원격 SSH 세션에 관리자 권한이 없습니다. UAC/보안 정책을 자동 변경하지 않습니다.'
    }
    $os = Get-CimInstance Win32_OperatingSystem
    if ([int]$os.BuildNumber -lt 19044) { throw '이 설치 스크립트는 Windows 10 21H2(build 19044) 이상을 대상으로 합니다.' }
    $cpus = @(Get-CimInstance Win32_Processor)
    if (@($cpus | Where-Object { $_.Architecture -ne 9 }).Count) { throw 'x86-64(amd64) CPU가 아닙니다.' }
    $system = Get-CimInstance Win32_ComputerSystem
    if (-not $system.HypervisorPresent -and @($cpus | Where-Object { -not $_.VirtualizationFirmwareEnabled }).Count) {
        throw 'BIOS 가상화가 활성화되어 있는지 확인해야 합니다.'
    }
    # SSH의 EncodedCommand에서는 Write-Host가 CLIXML로 중복 전달될 수 있어 일반 출력으로 보낸다.
    Write-Output "대상: $env:COMPUTERNAME / $ExpectedIp / $($os.Caption) build $($os.BuildNumber)"
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'"
    Write-Output ('시스템 드라이브 여유 공간: {0:N1} GB' -f ($disk.FreeSpace / 1GB))
    if (Test-RebootPending) {
        Finish-Result 'RebootRequired' '재부팅 대기 중입니다. 해당 PC를 수동 재부팅해야 설치를 이어갈 수 있습니다.'
        exit 0
    }
    $script:wsl = (Get-Command wsl.exe -ErrorAction Stop).Source
    if ($Mode -eq 'Check') {
        Finish-Result 'Ready' '기본 사전 점검 통과. Install에서 WSL 및 Ubuntu 설치를 진행합니다.'
        exit 0
    }
    $runtime = Initialize-WslRuntime -NeedDistribution:($existing.Count -eq 0)
    if ($runtime.RebootRequired) {
        Finish-Result 'RebootRequired' 'WSL 업데이트/기반 설치 후 수동 재부팅이 필요합니다. 배포 스크립트의 재개 안내를 확인하세요.'
        exit 0
    }
    if (-not $existing.Count) {
        # 기존 다른 배포판을 삭제하거나 기본 배포판을 변경하지 않는다.
        Invoke-WslCommand @('--set-default-version', '2')
        $installArgs = @('--install', '--distribution', $distribution, '--no-launch')
        if ($runtime.HelpText.Contains('--web-download')) { $installArgs += '--web-download' }
        Invoke-WslCommand $installArgs
        if ($script:commandNeedsReboot -or (Test-RebootPending)) {
            Finish-Result 'RebootRequired' '배포판 설치 후 재부팅이 필요합니다.'
            exit 0
        }
        $existing = @(Get-UbuntuRegistration)
    }
    if (-not $existing.Count) {
        Finish-Result 'InitializationRequired' '설치 명령 완료. playdata로 Windows에 로그인하여 Ubuntu 24.04를 처음 실행하고 Linux 계정을 만든 뒤 다시 실행하세요.'
        exit 0
    }
    if ($existing[0].Version -ne 2) { throw '설치된 배포판이 WSL2가 아닙니다. 자동 변환하지 않습니다.' }
    $architecture = (& $script:wsl -d $distribution --exec uname -m | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $architecture -ne 'x86_64') { throw "Linux 실행/아키텍처 확인 실패: $architecture" }
    $release = (& $script:wsl -d $distribution --exec cat /etc/os-release | Out-String)
    if ($LASTEXITCODE -ne 0 -or $release -notmatch '(?m)^ID=ubuntu\r?$' -or $release -notmatch '(?m)^VERSION_ID="24\.04"\r?$') {
        throw 'Ubuntu 24.04 실행 결과를 확인하지 못했습니다.'
    }
    $nodeName = 'node' + $ExpectedIp.Split('.')[-1]
    Initialize-LinuxUser -NodeName $nodeName -Password $LinuxPassword
    Finish-Result 'Complete' "WSL2 / Ubuntu 24.04 / x86_64 / playdata@$nodeName 설정 및 실행 확인 완료."
} catch {
    Finish-Result 'Failed' $_.Exception.Message
    # 오류 내용은 위 결과에 포함되어 있으므로 CLIXML 오류 스트림으로 중복 전송하지 않는다.
    exit 1
}
