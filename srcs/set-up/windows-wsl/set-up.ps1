#Requires -Version 5.1
[CmdletBinding(PositionalBinding = $false)]
param(
    [Alias('p')][ValidateRange(1, 254)][int[]]$LastOctet = @(),
    [Parameter(ValueFromRemainingArguments = $true)]
    [ValidateRange(1, 254)][int[]]$AdditionalOctets = @(),
    [ValidateSet('Check', 'Install')][string]$Mode = 'Install',
    [string]$IdentityFile,
    [Security.SecureString]$LinuxPassword,
    [ValidateRange(0, 3600)][int]$RebootWaitSeconds = 900,
    [switch]$ResetPassword
)
$ErrorActionPreference = 'Stop'
# 선택한 PC의 WSL 설치만 호출한다. 방화벽 스크립트는 실행하지 않는다.
if (-not $LastOctet.Count) { throw '대상을 지정하세요. 예: .\set-up.ps1 -p 201 202 203 204' }
$parameters = @{
    LastOctet = @($LastOctet) + @($AdditionalOctets)
    Mode = $Mode
    RebootWaitSeconds = $RebootWaitSeconds
}
if ($IdentityFile) { $parameters.IdentityFile = $IdentityFile }
if ($LinuxPassword) { $parameters.LinuxPassword = $LinuxPassword }
if ($ResetPassword) { $parameters.ResetPassword = $true }
& (Join-Path $PSScriptRoot 'deploy-wsl.ps1') @parameters
# 하위 배포 실패를 작업 스케줄러 등 최상위 호출자에게 그대로 전달한다.
exit $LASTEXITCODE
