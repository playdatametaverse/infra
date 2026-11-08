#Requires -Version 5.1
# Local-only tests: no service/task changes, debugger attachment or network access.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'watch-iphelper.ps1') -FunctionsOnly
$passed = 0
function Assert-Equal {
    param($Actual, $Expected, [string]$Name)
    if ($Actual -ne $Expected) { throw "$Name expected '$Expected', got '$Actual'" }
    $script:passed++
}
Assert-Equal (Get-CaptureDecision 0 0 10GB 100MB @('iphlpsvc') $false) 'capture' 'Healthy target'
Assert-Equal (Get-CaptureDecision 3 3 10GB 100MB @('iphlpsvc') $false) 'dump-limit' 'No fourth dump'
Assert-Equal (Get-CaptureDecision 0 20 10GB 100MB @('iphlpsvc') $false) 'session-limit' 'Bound evidence growth'
Assert-Equal (Get-CaptureDecision 0 0 4GB 100MB @('iphlpsvc') $false) 'low-disk' 'Disk reserve'
Assert-Equal (Get-CaptureDecision 0 0 6GB 3GB @('iphlpsvc') $false) 'low-disk' 'Large process reserve'
Assert-Equal (Get-CaptureDecision 0 0 10GB 100MB @('iphlpsvc','OtherService') $false) 'shared-or-wrong-process' 'Shared host refusal'
Assert-Equal (Get-CaptureDecision 0 0 10GB 100MB @('OtherService') $false) 'shared-or-wrong-process' 'Wrong host refusal'
Assert-Equal (Get-CaptureDecision 0 0 10GB 100MB @() $false) 'shared-or-wrong-process' 'Service disappeared'
Assert-Equal (Get-CaptureDecision 0 0 10GB 100MB @('iphlpsvc') $true) 'stop-requested' 'Operator stop'

# Mock the service restarting to a new PID, then being stopped.
$script:testService = [pscustomobject]@{ State='Running'; ProcessId=1234 }
$script:processDisappeared = $false
function Get-CimInstance {
    param($ClassName, $Filter)
    if ($Filter -eq "Name='iphlpsvc'") { return $script:testService }
    [pscustomobject]@{ Name='iphlpsvc' }
}
function Get-Process {
    param($Id, $ErrorAction)
    if ($script:processDisappeared) { return $null }
    [pscustomobject]@{ ProcessName='svchost'; StartTime=[datetime]'2026-11-08T10:00:00'; PrivateMemorySize64=100MB }
}
Assert-Equal (Get-IPHelperTarget).Id 1234 'Initial service PID'
$script:testService.ProcessId = 2345
Assert-Equal (Get-IPHelperTarget).Id 2345 'Recovery PID rediscovery'
$script:processDisappeared = $true
Assert-Equal ($null -eq (Get-IPHelperTarget)) $true 'Process disappeared during recovery'
$script:processDisappeared = $false
$script:testService.State = 'Stopped'
Assert-Equal ($null -eq (Get-IPHelperTarget)) $true 'Wait while stopped'

$testFolder = Join-Path $PSScriptRoot ('.iphelper-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $testFolder | Out-Null
try {
    $file = Join-Path $testFolder 'status.json'
    Write-DiagnosticJson $file @{ state='first'; target=@{ Id=2345 } }
    Write-DiagnosticJson $file @{ state='second'; target=@{ Id=3456 } }
    $saved = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
    Assert-Equal $saved.state 'second' 'Status replacement'
    Assert-Equal $saved.target.Id 3456 'Nested metadata retained'
    Assert-Equal (Test-Path -LiteralPath "$file.tmp") $false 'No pending temporary file'
} finally {
    # Delete only the two known test files, never a recursive computed directory.
    foreach ($name in @('status.json','status.json.tmp')) {
        $file = Join-Path $testFolder $name
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    Remove-Item -LiteralPath $testFolder
}
Write-Output "$passed local checks passed. No live ProcDump/task/service test performed."
