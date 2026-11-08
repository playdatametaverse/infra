#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('Register','Status','Remove')][string]$Action,
    [ValidateSet(201,202,203)][int]$Node,
    [string]$ProcDumpPath,
    [switch]$AcceptEula
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$runtime = Join-Path $env:ProgramData 'MetaverseDiagnostics\IPHelper'
$taskName = 'Metaverse-IPHelper-Diagnostics'
$description = 'Metaverse IP Helper crash diagnostics v1'
$stopFile = Join-Path $runtime 'stop.request'
$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($task -and $task.Description -ne $description) { throw 'An unrelated task uses this name.' }

if ($Action -eq 'Status') {
    if ($task) { $task | Select-Object TaskName,State; Get-ScheduledTaskInfo -TaskName $taskName }
    if (Test-Path -LiteralPath "$runtime\status.json") { Get-Content -LiteralPath "$runtime\status.json" -Raw }
    if (Test-Path -LiteralPath "$runtime\captures") { Get-ChildItem -LiteralPath "$runtime\captures" -Filter '*.dmp' -Recurse | Select-Object FullName,Length,LastWriteTime }
    return
}

if ($Action -eq 'Remove') {
    if (-not $task) { Write-Output 'Task is not registered. Evidence is unchanged.'; return }
    Disable-ScheduledTask -TaskName $taskName | Out-Null
    [IO.File]::WriteAllText($stopFile, 'operator-stop')
    $deadline = (Get-Date).AddSeconds(55)
    do {
        $current = Get-ScheduledTask -TaskName $taskName
        if ($current.State -ne 'Running') { break }
        Start-Sleep -Seconds 1
    } while ((Get-Date) -lt $deadline)
    if ((Get-ScheduledTask -TaskName $taskName).State -eq 'Running') {
        throw 'Graceful stop is still pending. Task remains disabled; do not force-stop it. Inspect ProcDump logs and retry Remove.'
    }
    $active = @(Get-CimInstance Win32_Process -Filter "Name='procdump64.exe'" | Where-Object ExecutablePath -eq "$runtime\procdump64.exe")
    if ($active.Count) { throw 'A diagnostic ProcDump process remains. Inspect it before removing the task.' }
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    Write-Output "Task removed. Evidence preserved at $runtime"
    return
}

if ($task) { throw 'Already registered. Use Status, or Remove before registering again.' }
if (-not $Node -or -not $ProcDumpPath -or -not $AcceptEula) {
    throw 'Register requires -Node 201/202/203, -ProcDumpPath and -AcceptEula (Microsoft Sysinternals license acceptance).'
}
if (-not (Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -eq "192.168.0.$Node")) {
    throw "This PC does not have 192.168.0.$Node."
}
. (Join-Path $PSScriptRoot 'watch-iphelper.ps1') -FunctionsOnly
Assert-ProcDump $ProcDumpPath
$target = Get-IPHelperTarget
if ($null -eq $target -or $target.Services.Count -ne 1 -or $target.Services[0] -ne 'iphlpsvc') {
    throw 'IP Helper must be running in its own svchost process. No service configuration will be changed.'
}
if (@(Get-Process -Name procdump,procdump64 -ErrorAction SilentlyContinue).Count) { throw 'Another ProcDump is running.' }
# Reject reparse points anywhere in the runtime path before copying elevated code.
$cursor = $runtime
while ($cursor) {
    if ((Test-Path -LiteralPath $cursor) -and ((Get-Item -LiteralPath $cursor -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Reparse point is not allowed: $cursor"
    }
    $cursor = Split-Path -Parent $cursor
}
if (Test-Path -LiteralPath $runtime) {
    $marker = Join-Path $runtime 'owner.txt'
    if (-not (Test-Path -LiteralPath $marker) -or [IO.File]::ReadAllText($marker) -ne $description) { throw 'Existing runtime is not managed by this script.' }
    if (@(Get-ChildItem -LiteralPath $runtime -Recurse -Force | Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint }).Count) {
        throw 'Runtime contains a reparse point.'
    }
} else { New-Item -ItemType Directory -Path $runtime -Force | Out-Null }
$acl = [Security.AccessControl.DirectorySecurity]::new()
$acl.SetAccessRuleProtection($true, $false)
$acl.SetOwner([Security.Principal.SecurityIdentifier]::new('S-1-5-32-544'))
foreach ($sid in @('S-1-5-18','S-1-5-32-544')) {
    $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new(
        [Security.Principal.SecurityIdentifier]::new($sid), 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'))
}
Set-Acl -LiteralPath $runtime -AclObject $acl
$binary = Join-Path $runtime 'procdump64.exe'
if ([IO.Path]::GetFullPath($ProcDumpPath) -ne $binary) { Copy-Item -LiteralPath $ProcDumpPath -Destination $binary -Force }
Assert-ProcDump $binary
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'watch-iphelper.ps1') -Destination "$runtime\watch-iphelper.ps1" -Force
[IO.File]::WriteAllText("$runtime\owner.txt", $description)
Write-DiagnosticJson "$runtime\config.json" @{ node=$Node; procDumpVersion=(Get-Item $binary).VersionInfo.FileVersion; procDumpSha256=(Get-FileHash $binary).Hash; registered=(Get-Date).ToString('o') }
if (Test-Path -LiteralPath $stopFile) { Remove-Item -LiteralPath $stopFile }
$powershell = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$taskAction = New-ScheduledTaskAction -Execute $powershell -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$runtime\watch-iphelper.ps1`"" -WorkingDirectory $runtime
$boot = New-ScheduledTaskTrigger -AtStartup
$boot.Delay = 'PT45S'
$timer = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 1)
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -ExecutionTimeLimit ([TimeSpan]::Zero) `
    -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName $taskName -Description $description -Action $taskAction -Trigger @($boot,$timer) -Principal $principal -Settings $settings | Out-Null
Start-ScheduledTask -TaskName $taskName
Write-Output "Registered on node $Node. Check Status and procdump.stdout.log; registration does not prove debugger attachment."
