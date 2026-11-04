#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

# 설치 스크립트의 진입점은 실행하지 않고 함수 정의만 가져온다.
$installer = Join-Path $PSScriptRoot 'install-wsl.ps1'
$trees = @{}
foreach ($name in @('install-wsl.ps1', 'deploy-wsl.ps1', 'set-up.ps1', 'test-linux-initialization.ps1')) {
    $tokens = $null
    $errors = $null
    $tree = [Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot $name), [ref]$tokens, [ref]$errors)
    Assert-True ($errors.Count -eq 0) "PowerShell parse failed: $name"
    $trees[$name] = $tree
}
$functions = $trees['install-wsl.ps1'].FindAll({ param($node) $node -is [Management.Automation.Language.FunctionDefinitionAst] }, $true)
foreach ($function in $functions) { . ([scriptblock]::Create($function.Extent.Text)) }
$script:distribution = 'Ubuntu-24.04'
$script:wsl = 'Invoke-TestWsl'
$script:NeedsPassword = $true
$script:SupportsDefaultUser = $true
$script:PasswordFailure = $false
$script:Calls = [Collections.Generic.List[object]]::new()

# 외부 명령을 대체하므로 실제 WSL/계정/호스트 이름은 변경하지 않는다.
function Invoke-TestWsl {
    $global:LASTEXITCODE = 0
    if ($args[0] -eq '--help') {
        if ($script:SupportsDefaultUser) { '--manage --set-default-user' } else { '--install' }
    } elseif ($args -contains 'id') { 'playdata' }
    elseif ($args -contains 'hostname') { 'node202' }
    else { $script:Calls.Add([pscustomobject]@{ Kind = 'WSL'; Arguments = $args; InputText = '' }) }
}
function Invoke-LinuxProcess {
    param([string[]]$Arguments, [string]$InputText = '')
    $script:Calls.Add([pscustomobject]@{ Kind = 'Linux'; Arguments = $Arguments; InputText = $InputText })
    if ($Arguments[0] -eq '/usr/sbin/chpasswd' -and $script:PasswordFailure) { throw 'Simulated password failure' }
    if ($Arguments -notcontains 'node202' -and $Arguments[0] -eq '/bin/bash' -and $script:NeedsPassword) { "WSL_PASSWORD_REQUIRED`n" }
}
$secret = ConvertTo-SecureString 'test-only-value' -AsPlainText -Force
try {
    Initialize-LinuxUser -NodeName node202 -Password $secret
    $passwordCalls = @($script:Calls | Where-Object { $_.Arguments -contains '/usr/sbin/chpasswd' })
    Assert-True ($passwordCalls.Count -eq 1) 'New account did not receive exactly one password update.'
    Assert-True ($passwordCalls[0].InputText -ceq "playdata:test-only-value`n") 'Password stdin format is wrong.'
    $configure = @($script:Calls | Where-Object { $_.Kind -eq 'Linux' -and $_.Arguments -contains 'node202' })[0].InputText
    Assert-True (@($script:Calls | Where-Object { $_.Arguments -contains '--set-default-user' }).Count -eq 1) 'Default user was not applied.'

    $script:Calls.Clear()
    $script:NeedsPassword = $false
    Initialize-LinuxUser -NodeName node202
    Assert-True (@($script:Calls | Where-Object { $_.Arguments -contains '/usr/sbin/chpasswd' }).Count -eq 0) 'Repeat run resets the existing password.'

    $script:Calls.Clear()
    $script:NeedsPassword = $true
    $script:PasswordFailure = $true
    $failed = $false
    try { Initialize-LinuxUser -NodeName node202 -Password $secret } catch { $failed = $true }
    Assert-True $failed 'Password failure was ignored.'
    Assert-True (@($script:Calls | Where-Object { $_.Arguments -contains 'node202' -or $_.Arguments -contains '--set-default-user' }).Count -eq 0) 'Configuration continued after password failure.'

    $script:Calls.Clear()
    $script:SupportsDefaultUser = $false
    $failed = $false
    try { Initialize-LinuxUser -NodeName node202 -Password $secret } catch { $failed = $true }
    Assert-True ($failed -and $script:Calls.Count -eq 0) 'Unsupported WSL mutated Linux.'
} finally { $secret.Dispose() }

# SSH로 전달하는 PowerShell 명령은 CMD 제한보다 짧고, 암호 변수를 인수에 삽입하지 않는다.
$assignment = $trees['deploy-wsl.ps1'].FindAll({ param($node)
    $node -is [Management.Automation.Language.AssignmentStatementAst] -and $node.Left.Extent.Text -eq '$command'
}, $true)[0]
$remoteName = 'codex-wsl-' + ('a' * 32) + '.ps1'
$hash = 'A' * 64
$Mode = 'Install'
$ip = '192.168.0.202'
. ([scriptblock]::Create($assignment.Extent.Text))
$remoteLength = 120 + [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command)).Length
Assert-True ($remoteLength -lt 8000) "Remote command exceeds CMD limit: $remoteLength"
$tokens = $null
$errors = $null
[Management.Automation.Language.Parser]::ParseInput($command, [ref]$tokens, [ref]$errors) | Out-Null
Assert-True ($errors.Count -eq 0) 'Remote wrapper has a syntax error.'
Assert-True (-not $command.Contains('test-only-value')) 'Password leaked into remote command.'

# 실제 설정 갱신 코드를 임시 /etc 모형에서 실행해 기존 설정과 재실행 동작을 검사한다.
$match = [regex]::Match($configure, '(?s)python3 - "\$node" <<''PY''\r?\n(.*?)\r?\nPY')
Assert-True $match.Success 'Embedded config updater not found.'
$pythonTests = @'
def run_tests():
    original = '# retain comment\n[boot]\nsystemd=true\n[network]\ngenerateHosts=false\nhostname=old\n[user]\ndefault=olduser\n[automount]\nroot=/drive/\n'
    changed = update_config(original, 'node202')
    assert '# retain comment' in changed and 'systemd=true' in changed
    assert 'generateHosts=false' in changed and 'root=/drive/' in changed
    assert 'hostname=node202' in changed and 'default=playdata' in changed
    assert update_config(changed, 'node202') == changed
    for original in ('', '[boot]\nsystemd=true', '[network]\nhostname=old\nhostname=other\n'):
        changed = update_config(original, 'node202')
        assert changed.count('hostname=node202') == 1
        assert changed.count('default=playdata') == 1
        assert update_config(changed, 'node202') == changed
    etc = Path(sys.argv[1])
    (etc / 'wsl.conf').write_text('[boot]\nsystemd=true\n')
    (etc / 'hostname').write_text('old\n')
    (etc / 'hosts').write_text('127.0.0.1 localhost\n127.0.1.1 old old.localdomain\n')
    configure(etc, 'node202')
    first = {p.name: (p.read_bytes(), p.stat().st_mtime_ns) for p in etc.iterdir()}
    configure(etc, 'node202')
    assert first == {p.name: (p.read_bytes(), p.stat().st_mtime_ns) for p in etc.iterdir()}
    assert (etc / 'hostname').read_text() == 'node202\n'
    assert 'old old.localdomain' in (etc / 'hosts').read_text()
    assert (etc / 'hosts').read_text().count('node202') == 1
    assert (etc / 'wsl.conf.wsl-deploy.bak').read_text() == '[boot]\nsystemd=true\n'
    print('PASS: config preservation, backups, hostname, idempotency')

run_tests()
'@
$temporary = Join-Path ([IO.Path]::GetTempPath()) ('wsl-config-test-' + [guid]::NewGuid().ToString('N') + '.py')
$testDirectory = Join-Path ([IO.Path]::GetTempPath()) ('wsl-config-test-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $testDirectory | Out-Null
try {
    $python = $match.Groups[1].Value.Replace("if __name__ == '__main__':", "if False:")
    [IO.File]::WriteAllText($temporary, $python + "`n" + $pythonTests, [Text.UTF8Encoding]::new($false))
    & python.exe $temporary $testDirectory
    Assert-True ($LASTEXITCODE -eq 0) 'Config updater tests failed.'
} finally {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary }
    # 이번 테스트가 만든 파일과 빈 폴더만 제거한다. 재귀 삭제하지 않는다.
    Get-ChildItem -LiteralPath $testDirectory -File | ForEach-Object { Remove-Item -LiteralPath $_.FullName }
    Remove-Item -LiteralPath $testDirectory
}
Write-Output "PASS: PowerShell $($PSVersionTable.PSVersion), initialization/retry/failure flow, remote wrapper ($remoteLength chars)"
