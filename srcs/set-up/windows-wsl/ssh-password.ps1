# 저장된 비밀번호는 OpenSSH askpass 도우미가 필요할 때만 복호화한다.
function Invoke-WslSshProgram {
    param(
        [Parameter(Mandatory)][string]$Program,
        [Parameter(Mandatory)][string[]]$Arguments,
        [Parameter(Mandatory)][string]$TargetIp,
        [switch]$UseSavedPassword
    )
    $saved = @{}
    try {
        if ($UseSavedPassword) {
            $directory = Join-Path $env:LOCALAPPDATA 'WslDeploy'
            $helper = Join-Path $directory 'ssh-askpass.exe'
            if (-not (Test-Path -LiteralPath $helper)) { throw 'save-ssh-password.ps1을 먼저 실행하세요.' }
            $values = @{ SSH_ASKPASS = $helper; SSH_ASKPASS_REQUIRE = 'force'; WSL_DEPLOY_HOST = $TargetIp }
            foreach ($name in $values.Keys) {
                $saved[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
                [Environment]::SetEnvironmentVariable($name, $values[$name], 'Process')
            }
        }
        & $Program @Arguments
        $script:SshProgramExitCode = $LASTEXITCODE
    } finally {
        # 같은 PowerShell 창에서 실행하는 다른 SSH 명령에는 자동 비밀번호를 넘기지 않는다.
        foreach ($name in $saved.Keys) { [Environment]::SetEnvironmentVariable($name, $saved[$name], 'Process') }
    }
}
