#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'deployment-output.ps1')
function Assert-True { param([bool]$Condition, [string]$Message); if (-not $Condition) { throw $Message } }
$oldBoot = '2026-11-03T21:00:00.0000000Z'
$newBoot = '2026-11-03T21:02:00.0000000Z'

# 가상 시계와 SSH 응답을 사용한다. 실제 접속이나 대기는 하지 않는다.
function Reset-Probe {
    param([string[]]$Responses)
    $script:Now = [datetime]'2026-11-03T21:10:00'
    $script:Responses = $Responses
    $script:Calls = 0
}
function Get-Date { return $script:Now }
function Start-Sleep { param([int]$Seconds); $script:Now = $script:Now.AddSeconds($Seconds) }
function ssh.exe {
    $line = $script:Responses[[Math]::Min($script:Calls, $script:Responses.Count - 1)]
    $script:Calls++
    $global:LASTEXITCODE = 0
    if ($line -eq 'DISCONNECTED') { $global:LASTEXITCODE = 255; return }
    $line
}

Reset-Probe @("WSL_BOOT:$oldBoot", 'DISCONNECTED', "WSL_BOOT:$newBoot")
$ready = Wait-WslReboot -Ip 192.168.0.201 -PreviousBootTime $oldBoot -TimeoutSeconds 40
Assert-True ($ready -and $script:Calls -eq 3) 'Resumed before boot time changed, or failed to reconnect.'

Reset-Probe @("WSL_BOOT:$oldBoot")
$ready = Wait-WslReboot -Ip 192.168.0.201 -PreviousBootTime $oldBoot -TimeoutSeconds 20
Assert-True (-not $ready -and $script:Calls -eq 2) 'Unchanged boot time was accepted or timeout ignored.'

Reset-Probe @('WSL_BOOT:invalid')
$ready = Wait-WslReboot -Ip 192.168.0.201 -PreviousBootTime $oldBoot -TimeoutSeconds 10
Assert-True (-not $ready) 'Malformed boot time was accepted.'

Reset-Probe @("WSL_BOOT:$newBoot")
$ready = Wait-WslReboot -Ip 192.168.0.201 -PreviousBootTime $oldBoot -TimeoutSeconds 0
Assert-True (-not $ready -and $script:Calls -eq 0) 'Disabled wait still connected.'

$failed = $false
try { Wait-WslReboot -Ip 192.168.0.201 -PreviousBootTime '' -TimeoutSeconds 5 | Out-Null } catch { $failed = $true }
Assert-True ($failed -and $script:Calls -eq 0) 'Missing baseline still resumed.'
Write-Output "PASS: five reboot detection scenarios, PowerShell $($PSVersionTable.PSVersion); no remote changes"
