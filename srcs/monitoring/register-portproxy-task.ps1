#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('201','202','203','204','205','206')][string]$Node,
    [string]$ProxyScript = (Join-Path $PSScriptRoot '..\set-up\windows-portproxy\portproxy.ps1')
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Set-StrictMode -Version Latest
. $ProxyScript -Node $Node
$configPath = Join-Path $PSScriptRoot 'ports.json'
$selection = Read-ProxyConfig $configPath $Node
Assert-ProxyHost $selection.Node
$plan = @(Invoke-PortProxy 'Check' $configPath $Node)
if (@($plan | Where-Object Action -eq 'Conflict').Count) { throw 'Resolve portproxy conflicts before registering the task.' }

$destination = Join-Path $env:ProgramData 'MetaverseMonitoring'
if (Test-Path -LiteralPath $destination) {
    if ((Get-Item -LiteralPath $destination).Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw 'Runtime directory must not be a reparse point.'
    }
} else { New-Item -ItemType Directory -Path $destination | Out-Null }
# Elevated tasks must load scripts from an administrator-controlled directory.
$acl = New-Object Security.AccessControl.DirectorySecurity
$acl.SetAccessRuleProtection($true, $false)
foreach ($sid in @('S-1-5-18', 'S-1-5-32-544')) {
    $identity = New-Object Security.Principal.SecurityIdentifier($sid)
    $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($identity, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'))
}
$acl.SetOwner([Security.Principal.SecurityIdentifier]::new('S-1-5-32-544'))
Set-Acl -LiteralPath $destination -AclObject $acl
foreach ($file in @('refresh-portproxy.ps1', 'ports.json')) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination (Join-Path $destination $file) -Force
}
Copy-Item -LiteralPath $ProxyScript -Destination (Join-Path $destination 'portproxy.ps1') -Force

$owner = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$taskName = 'Metaverse-Monitoring-PortProxy'
$action = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" `
    -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$destination\refresh-portproxy.ps1`" -Node $Node" `
    -WorkingDirectory $destination
$timer = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 1)
$boot = New-ScheduledTaskTrigger -AtStartup
$boot.Delay = 'PT45S'
$login = New-ScheduledTaskTrigger -AtLogOn -User $owner
# S4U uses the WSL owner's local identity without storing a password. No UNC/network credentials required.
$principal = New-ScheduledTaskPrincipal -UserId $owner -LogonType S4U -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 3) `
    -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
$existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
if ($existing -and $existing.Description -ne 'Metaverse monitoring-only WSL portproxy refresh') {
    throw 'A task with this name exists and is not managed by this script.'
}
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger @($timer,$boot,$login) -Principal $principal `
    -Settings $settings -Description 'Metaverse monitoring-only WSL portproxy refresh' -Force | Out-Null
Start-ScheduledTask -TaskName $taskName
Get-ScheduledTask -TaskName $taskName | Select-Object TaskName,State
