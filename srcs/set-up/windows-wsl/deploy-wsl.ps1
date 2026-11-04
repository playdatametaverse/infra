#Requires -Version 5.1
[CmdletBinding(PositionalBinding = $false)]
param(
    [ValidateSet('Check', 'Install')][string]$Mode = 'Check',
    [Alias('p')][ValidateRange(1, 254)][int[]]$LastOctet = @(),
    [Parameter(ValueFromRemainingArguments = $true)]
    [ValidateRange(1, 254)][int[]]$AdditionalOctets = @(),
    [ValidatePattern('^192\.168\.0\.([1-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-4])$')]
    [string[]]$Targets = @(),
    [string]$IdentityFile,
    [Security.SecureString]$LinuxPassword,
    [ValidateRange(0, 3600)][int]$RebootWaitSeconds = 900,
    [switch]$ResetPassword
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
# 끝자리는 공백으로 나열할 수 있으며, 지정하지 않은 PC는 처리하지 않는다.
if ($AdditionalOctets.Count -and -not $LastOctet.Count) { throw 'IP 끝자리는 -p 다음에 지정하세요.' }
$LastOctet = @($LastOctet) + @($AdditionalOctets)
if ($LastOctet.Count -and $Targets.Count) { throw '-p와 -Targets는 함께 사용할 수 없습니다.' }
if ($LastOctet.Count) { $Targets = @($LastOctet | Select-Object -Unique | ForEach-Object { "192.168.0.$_" }) }
if (-not $Targets.Count) { throw '대상을 지정하세요. 예: -p 201 202 203 204' }
$Targets = @($Targets | Select-Object -Unique)
if ($ResetPassword) { throw '이제 SSH 키 인증을 사용합니다. -ResetPassword 옵션은 사용하지 마세요.' }
$stage = '로컬 실행 준비'
. (Join-Path $PSScriptRoot 'deployment-output.ps1')
try {
    $installer = Join-Path $PSScriptRoot 'install-wsl.ps1'
    . (Join-Path $PSScriptRoot 'ssh-key.ps1')
    $managedKey = -not $IdentityFile
    foreach ($program in @('ssh.exe', 'scp.exe')) { Get-Command $program -ErrorAction Stop | Out-Null }
    if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) { throw "설치 스크립트가 없습니다: $installer" }
    $options = @('-o', 'StrictHostKeyChecking=yes', '-o', 'ConnectTimeout=10', '-o', 'ServerAliveInterval=30', '-o', 'ServerAliveCountMax=3')
    $stage = '로컬 SSH 키 준비'
    Write-DeployTrace "[로컬] $stage 시작"
    if ($managedKey) { $IdentityFile = Initialize-WslDeploymentKey }
    $key = (Resolve-Path -LiteralPath $IdentityFile -ErrorAction Stop).Path
    Write-DeployTrace "[로컬] $stage 완료"
    $options += @('-i', $key, '-o', 'IdentitiesOnly=yes', '-o', 'BatchMode=yes', '-o', 'PreferredAuthentications=publickey')
    $hash = (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash
    $stage = '진행 로그 준비'
    $logDirectory = Join-Path $env:LOCALAPPDATA 'WslDeploy\logs'
    if (-not (Test-Path -LiteralPath $logDirectory)) { New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null }
    $script:DeployLogPath = Join-Path $logDirectory ('deploy-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0, 8) + '.log')
    Write-DeployTrace "모드: $Mode / 대상: $($Targets -join ', ')"
    Write-DeployTrace "진행 로그: $script:DeployLogPath"
    # Linux 초기 암호는 승인된 기존 DPAPI 저장값을 재사용한다. SSH 인증은 계속 키를 사용한다.
    $stage = 'Linux 초기 비밀번호 준비'
    if ($Mode -eq 'Install' -and -not $LinuxPassword) {
        Write-DeployTrace "[로컬] $stage 시작"
        $credential = Join-Path $env:LOCALAPPDATA 'WslDeploy\playdata.dpapi'
        if (Test-Path -LiteralPath $credential -PathType Leaf) {
            Add-Type -AssemblyName System.Security
            $bytes = $null
            try {
                $context = [Text.Encoding]::UTF8.GetBytes('WslDeploy/playdata/v1')
                $bytes = [Security.Cryptography.ProtectedData]::Unprotect([IO.File]::ReadAllBytes($credential), $context, [Security.Cryptography.DataProtectionScope]::CurrentUser)
                $LinuxPassword = ConvertTo-SecureString ([Text.Encoding]::UTF8.GetString($bytes)) -AsPlainText -Force
            } finally {
                if ($bytes) { [Array]::Clear($bytes, 0, $bytes.Length) }
            }
        } else {
            $LinuxPassword = Read-Host '새 Linux playdata 계정의 초기 비밀번호 (선택한 PC 공통)' -AsSecureString
        }
    }
    if ($Mode -eq 'Install') {
        if (-not $LinuxPassword -or $LinuxPassword.Length -eq 0) { throw '빈 Linux 초기 비밀번호는 사용할 수 없습니다.' }
        Write-DeployTrace "[로컬] $stage 완료"
    }
} catch {
    $detail = $_.Exception.Message
    Write-DeployTrace "[로컬] $stage 실패: $detail"
    $Targets | ForEach-Object { [pscustomobject]@{ Ip = $_; Status = 'NotRun'; Stage = $stage; Detail = $detail } } |
        Format-Table -Wrap -AutoSize
    exit 1
}
$results = @()
foreach ($ip in $Targets) {
    Write-DeployTrace "`n[$ip] $Mode 시작 (접속 계정: playdata)"
    try {
        $stage = 'SSH 키 인증/등록'
        if ($managedKey) { Register-WslDeploymentKey -Ip $ip -Key $key -Options $options }
        else { Write-DeployTrace "[$ip] 지정한 SSH 키 사용: 다음 SCP/SSH 연결에서 인증합니다." }
        $resumed = 0
        do {
        # 충돌 없는 이름으로 홈 디렉터리에 전송하고, 실행 직전에 파일 해시를 확인한다.
        $remoteName = 'codex-wsl-' + [guid]::NewGuid().ToString('N') + '.ps1'
        $destination = 'playdata@' + $ip
        $stage = '설치 파일 전송'
        Write-DeployTrace "[$ip] $stage 시작"
        $transfer = Invoke-WslNativeCommand -Program scp.exe -Arguments ($options + @($installer, "${destination}:$remoteName"))
        if ($transfer.ExitCode -ne 0) { throw "SCP 종료 코드 $($transfer.ExitCode): $($transfer.Tail -join ' | ')" }
        Write-DeployTrace "[$ip] $stage 완료"
        $command = @"
`$ErrorActionPreference = 'Stop'
`$ProgressPreference = 'SilentlyContinue'
`$utf8 = New-Object System.Text.UTF8Encoding(`$false)
[Console]::OutputEncoding = `$utf8
[Console]::InputEncoding = `$utf8
`$OutputEncoding = `$utf8
`$env:WSL_UTF8 = '1'
`$remotePassword = `$null
try {
    `$path = Join-Path `$env:USERPROFILE '$remoteName'
    if ((Get-FileHash -LiteralPath `$path -Algorithm SHA256).Hash -ne '$hash') { throw 'Transferred script hash mismatch.' }
    if ('$Mode' -eq 'Install') {
        # 설치 명령이 표준입력을 소비하기 전에 암호 한 줄을 읽는다. 명령줄/전송 파일에는 넣지 않는다.
        `$secretLine = [Console]::ReadLine()
        if ([string]::IsNullOrEmpty(`$secretLine)) { throw 'Linux initialization password was not supplied over SSH stdin.' }
        `$remotePassword = ConvertTo-SecureString `$secretLine -AsPlainText -Force
        `$secretLine = `$null
    }
    & `$path -Mode '$Mode' -ExpectedIp '$ip' -LinuxPassword `$remotePassword
} catch {
    `$detail = `$_.Exception.Message
    if (`$_.Exception -is [System.Management.Automation.PSSecurityException]) {
        `$detail = 'Remote PowerShell blocked the script. Effective execution policy: ' + (Get-ExecutionPolicy) + '. Check Group Policy or file signing requirements. Persistent policy was not changed.'
    }
    Write-Output ('WSL_RESULT:' + ([ordered]@{ Ip = '$ip'; Status = 'Failed'; Detail = `$detail } | ConvertTo-Json -Compress))
    exit 1
} finally {
    if (`$remotePassword) { `$remotePassword.Dispose() }
}
"@
        $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
        # 인코딩은 인용 문제 방지용이다. 승인된 RemoteSigned는 원격 프로세스에만 적용한다.
        # Windows PowerShell 5.1의 CLIXML 출력과 한글 디코딩 불일치를 방지한다.
        $previousEncoding = [Console]::OutputEncoding
        $previousInputEncoding = $OutputEncoding
        $pointer = [IntPtr]::Zero
        $plain = $null
        $stage = if ($Mode -eq 'Install') { '원격 설치' } else { '원격 점검' }
        Write-DeployTrace "[$ip] $stage 시작"
        try {
            [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
            $OutputEncoding = [Console]::OutputEncoding
            $remoteCommand = "powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -OutputFormat Text -EncodedCommand $encoded"
            if ($Mode -eq 'Install') {
                $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($LinuxPassword)
                $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
                if ($plain -match '[\r\n\x00]') { throw '비밀번호에는 줄바꿈이나 NUL을 사용할 수 없습니다.' }
                $execution = Invoke-WslNativeCommand -Program ssh.exe -Arguments ($options + @($destination, $remoteCommand)) -SendInput -InputText $plain
            } else {
                $execution = Invoke-WslNativeCommand -Program ssh.exe -Arguments ($options + @($destination, $remoteCommand))
            }
            $sshExit = $execution.ExitCode
        } finally {
            $plain = $null
            if ($pointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
            $OutputEncoding = $previousInputEncoding
            [Console]::OutputEncoding = $previousEncoding
        }
        # 정상 결과가 먼저 왔더라도 SSH가 실패하면 성공으로 기록하지 않는다.
        if ($sshExit -ne 0) { throw "SSH 종료 코드 ${sshExit}: $($execution.Tail -join ' | ')" }
        $markers = @($execution.Markers | Where-Object { $_ -like 'WSL_RESULT:*' })
        if (-not $markers.Count) { throw "원격 결과를 받지 못했습니다 (SSH 종료 코드 $sshExit). 인증/실행 정책/연결 상태를 확인하세요." }
        $result = $markers[-1].Substring('WSL_RESULT:'.Length) | ConvertFrom-Json
        if ($result.Ip -ne $ip -or $result.Status -notin @('Ready', 'Complete', 'RebootRequired', 'InitializationRequired', 'Failed')) {
            throw '원격 결과의 대상 IP 또는 상태가 올바르지 않습니다.'
        }
        if ($result.Status -eq 'Failed') { throw $result.Detail }
        if ($Mode -eq 'Install' -and $result.Status -eq 'RebootRequired' -and $resumed -lt 2) {
            $stage = '재부팅 대기'
            if (Wait-WslReboot -Ip $ip -Options $options -PreviousBootTime $result.BootTime -TimeoutSeconds $RebootWaitSeconds) {
                $resumed++
                continue
            }
        }
        break
        } while ($true)
        $results += [pscustomobject]@{ Ip = $ip; Status = $result.Status; Stage = $stage; Detail = $result.Detail }
        Write-DeployTrace "[$ip] $stage 결과: $($result.Status)"
        # 첫 실패에서 중단한다. 재부팅/초기화 대기는 오류와 구분해서 나머지 대상으로 진행한다.
    } catch {
        $results += [pscustomobject]@{ Ip = $ip; Status = 'Failed'; Stage = $stage; Detail = $_.Exception.Message }
        Write-DeployTrace "[$ip] $stage 실패: $($_.Exception.Message)"
        break
    }
}
# 실패 뒤에 실행하지 않은 대상도 결과 표에서 빠지지 않도록 표시한다.
foreach ($ip in $Targets) {
    if ($ip -notin @($results | ForEach-Object { $_.Ip })) {
        $results += [pscustomobject]@{ Ip = $ip; Status = 'NotRun'; Stage = '실행 전'; Detail = '앞선 대상의 실패로 실행하지 않음' }
    }
}
Write-DeployTrace "`n처리 결과 (실패 이후 대상은 실행하지 않습니다)"
Write-DeployTrace (($results | Select-Object Ip, Status, Stage, Detail | Format-Table -Wrap -AutoSize | Out-String).TrimEnd())
$unfinished = @($results | Where-Object { $_.Status -in @('RebootRequired', 'InitializationRequired', 'Failed', 'NotRun') })
if ($Mode -eq 'Install' -and $unfinished.Count) {
    $suffixes = ($unfinished | ForEach-Object { $_.Ip.Split('.')[-1] }) -join ' '
    Write-DeployTrace "미완료 PC: 원인을 해결한 뒤 .\set-up.ps1 -p $suffixes 로 이어서 실행하세요."
}
if (@($results | Where-Object { $_.Status -eq 'Failed' }).Count) { exit 1 }
exit 0
