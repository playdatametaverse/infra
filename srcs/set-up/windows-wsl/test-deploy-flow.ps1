#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

$temporary = Join-Path ([IO.Path]::GetTempPath()) ('wsl-flow-test-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $temporary | Out-Null
try {
    # 원본 진입점을 복사하고 SSH/SCP만 함수로 대체한다. 실제 원격 접속은 없다.
    foreach ($name in @('set-up.ps1', 'deploy-wsl.ps1', 'ssh-key.ps1', 'install-wsl.ps1', 'deployment-output.ps1')) {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $temporary
        $tokens = $null; $errors = $null
        [Management.Automation.Language.Parser]::ParseFile((Join-Path $temporary $name), [ref]$tokens, [ref]$errors) | Out-Null
        Assert-True ($errors.Count -eq 0) "Syntax error: $name"
    }
    $runner = @'
param([string]$Scenario)
$ErrorActionPreference = 'Stop'
$env:LOCALAPPDATA = Join-Path $PSScriptRoot 'appdata'
$global:Scenario = $Scenario
$global:ProbeCount = 0
$global:RemoteCount = @{}
function scp.exe {
    $global:LASTEXITCODE = 0
    if ($global:Scenario -in @('scp-failure', 'registration-transfer')) {
        Write-Output 'mock-scp-denied'
        $global:LASTEXITCODE = 1
    }
}
function ssh.exe {
    $global:LASTEXITCODE = 0
    if ($args -contains 'echo WSL_KEY_OK') {
        $global:ProbeCount++
        if ($global:Scenario -like 'registration-*' -and $global:ProbeCount -eq 1) {
            'mock-publickey-denied'
            $global:LASTEXITCODE = 255
        } else { 'WSL_KEY_OK' }
        return
    }
    $remote = [string]$args[-1]
    $encoded = $remote.Substring($remote.LastIndexOf(' ') + 1)
    $command = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($encoded))
    if ($command.Contains('WSL_BOOT:')) { 'WSL_BOOT:2026-11-03T21:01:00.0000000Z'; return }
    if ($command -match 'wsl-register-key-') {
        if ($global:Scenario -eq 'registration-execute') { 'KEY_ERROR: mock-registration-denied'; $global:LASTEXITCODE = 1 }
        else { 'WSL_KEY_REGISTERED' }
        return
    }
    $destination = @($args | Where-Object { $_ -like 'playdata@*' })[0]
    $ip = $destination.Substring('playdata@'.Length)
    if (-not $global:RemoteCount.ContainsKey($ip)) { $global:RemoteCount[$ip] = 0 }
    $global:RemoteCount[$ip]++
    "MOCK_REMOTE=$ip"
    if ($global:Scenario -eq 'missing-result') { 'mock-no-result'; return }
    if ($global:Scenario -eq 'invalid-json') { 'WSL_RESULT:invalid-json'; return }
    if ($global:Scenario -in @('install-input', 'resume-install', 'resume-timeout', 'reboot-limit')) {
        $received = @($input) -join ''
        if ($received -cne 'fixture-secret-한글' -or $command.Contains('fixture-secret')) { throw 'Password transport failure' }
        'PASSWORD_STDIN_OK'
    }
    $status = switch ($global:Scenario) {
        'remote-failed' { 'Failed' }
        'reboot' { 'RebootRequired' }
        'initialization' { 'InitializationRequired' }
        'install-input' { 'Complete' }
        'resume-install' { if ($global:RemoteCount[$ip] -eq 1) { 'RebootRequired' } else { 'Complete' } }
        'resume-timeout' { 'RebootRequired' }
        'reboot-limit' { 'RebootRequired' }
        default { 'Ready' }
    }
    'WSL_RESULT:' + (@{ Ip = $ip; Status = $status; Detail = 'mock-detail'; BootTime = '2026-11-03T21:00:00.0000000Z' } | ConvertTo-Json -Compress)
    if ($global:Scenario -eq 'disconnect') { 'mock-connection-lost'; $global:LASTEXITCODE = 255 }
}
if ($Scenario -eq 'local-key-failure') {
    # 키 준비 오류는 원격 명령 호출 전에 모든 대상을 미실행으로 남겨야 한다.
    New-Item -ItemType Directory -Path $env:LOCALAPPDATA -Force | Out-Null
    New-Item -ItemType File -Path (Join-Path $env:LOCALAPPDATA 'WslDeploy') | Out-Null
}
if ($Scenario -in @('install-input', 'resume-install', 'resume-timeout', 'reboot-limit')) {
    $secret = ConvertTo-SecureString 'fixture-secret-한글' -AsPlainText -Force
    $waitSeconds = if ($Scenario -eq 'resume-timeout') { 0 } else { 5 }
    & (Join-Path $PSScriptRoot 'set-up.ps1') -p 201 202 -Mode Install -LinuxPassword $secret -RebootWaitSeconds $waitSeconds
} else {
    & (Join-Path $PSScriptRoot 'set-up.ps1') -p 201 202 -Mode Check
}
exit $LASTEXITCODE
'@
    $runnerPath = Join-Path $temporary 'runner.ps1'
    [IO.File]::WriteAllText($runnerPath, $runner, [Text.UTF8Encoding]::new($true))
    # 첫 시나리오 이후에는 같은 테스트 전용 키를 재사용한다.
    foreach ($scenario in @('local-key-failure', 'success', 'disconnect', 'scp-failure', 'registration-transfer',
        'registration-execute', 'registration-success', 'missing-result', 'invalid-json', 'remote-failed', 'reboot', 'initialization', 'install-input',
        'resume-install', 'resume-timeout', 'reboot-limit')) {
        $output = (& powershell.exe -NoProfile -File $runnerPath $scenario | Out-String)
        $code = $LASTEXITCODE
        $success = $scenario -in @('success', 'registration-success', 'reboot', 'initialization', 'install-input', 'resume-install', 'resume-timeout', 'reboot-limit')
        Assert-True ($code -eq $(if ($success) { 0 } else { 1 })) "$scenario : wrong process exit code $code. $output"
        Assert-True (-not $output.Contains('fixture-secret')) "$scenario : password leaked."
        if ($success) {
            Assert-True ($output.Contains('MOCK_REMOTE=192.168.0.202') -and -not $output.Contains('NotRun')) "$scenario : second PC was not processed. $output"
        } else {
            Assert-True ($output.Contains('NotRun') -and -not $output.Contains('MOCK_REMOTE=192.168.0.202')) "$scenario : later PC was executed or omitted. $output"
            if ($scenario -ne 'local-key-failure') { Assert-True ($output.Contains('Failed')) "$scenario : failure not recorded. $output" }
        }
        $expected = switch ($scenario) {
            'local-key-failure' { '로컬 SSH 키 준비' }
            'disconnect' { '255' }
            'scp-failure' { 'mock-scp-denied' }
            'registration-transfer' { '공개키 등록 파일 전송 실패' }
            'registration-execute' { 'mock-registration-denied' }
            'install-input' { 'PASSWORD_STDIN_OK' }
            'remote-failed' { 'mock-detail' }
            default { $null }
        }
        if ($expected) { Assert-True ($output.Contains($expected)) "$scenario : diagnostic missing. $output" }
        if ($scenario -in @('resume-install', 'resume-timeout', 'reboot-limit')) {
            $expectedCount = switch ($scenario) { 'resume-install' { 2 }; 'resume-timeout' { 1 }; 'reboot-limit' { 3 } }
            Assert-True ([regex]::Matches($output, 'MOCK_REMOTE=192\.168\.0\.201').Count -eq $expectedCount) "$scenario : unexpected replay count. $output"
            Assert-True ($output.Contains($(if ($scenario -eq 'resume-install') { 'Complete' } else { '미완료 PC' }))) "$scenario : final state missing. $output"
        }
        if ($scenario -eq 'local-key-failure') { Remove-Item -LiteralPath (Join-Path $temporary 'appdata\WslDeploy') }
        Write-Output "PASS: entry point / $scenario"
    }
    $logs = @(Get-ChildItem -LiteralPath (Join-Path $temporary 'appdata\WslDeploy\logs') -Filter '*.log')
    Assert-True ($logs.Count -gt 0) 'No deployment logs saved.'
    foreach ($log in $logs) { Assert-True (-not [IO.File]::ReadAllText($log.FullName).Contains('fixture-secret')) 'Password leaked into deployment log.' }

    # 실제 자식 프로세스가 종료되기 전에 출력 처리기가 실행되는지 확인한다.
    . (Join-Path $PSScriptRoot 'ssh-key.ps1')
    $ack = Join-Path $temporary 'stream-ack'
    function Write-Host {
        param([string]$Object)
        if ($Object -eq 'STREAM_STARTED') { [IO.File]::WriteAllText($ack, 'received') }
    }
    $native = @'
param([string]$Ack)
[Console]::Out.WriteLine('STREAM_STARTED')
$deadline = [DateTime]::UtcNow.AddSeconds(5)
while (-not (Test-Path -LiteralPath $Ack) -and [DateTime]::UtcNow -lt $deadline) { Start-Sleep -Milliseconds 50 }
if (-not (Test-Path -LiteralPath $Ack)) { exit 8 }
[Console]::Error.WriteLine('native-stderr-evidence')
[Console]::Out.WriteLine('WSL_RESULT:{"Status":"Ready"}')
exit 255
'@
    $nativePath = Join-Path $temporary 'native.ps1'
    [IO.File]::WriteAllText($nativePath, $native)
    $result = Invoke-WslNativeCommand -Program powershell.exe -Arguments @('-NoProfile', '-File', $nativePath, $ack)
    Assert-True ($result.ExitCode -eq 255) 'Live output was buffered or native exit code was lost.'
    Assert-True (($result.Tail -join ' ').Contains('native-stderr-evidence')) 'Native stderr was lost.'
    Assert-True ($result.Markers.Count -eq 1) 'Result marker was lost.'
    Remove-Item Function:\Write-Host
    Write-Output 'PASS: live output before native exit, stderr and exit code'
} finally {
    # 삭제 대상의 절대경로가 이번 검증용 임시 폴더인지 확인한다.
    $resolved = [IO.Path]::GetFullPath($temporary)
    $prefix = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\') + '\wsl-flow-test-'
    if (-not $resolved.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe cleanup path' }
    if (Test-Path -LiteralPath $resolved) { Remove-Item -LiteralPath $resolved -Recurse -Force }
}
