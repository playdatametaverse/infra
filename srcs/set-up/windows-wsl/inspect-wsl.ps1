#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)

# 설치/이름 변경 없이 로그인 계정의 배포판 등록과 실제 Linux 실행 결과를 조회한다.
$distros = @()
$root = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
if (Test-Path $root) {
    foreach ($key in Get-ChildItem $root) {
        $d = Get-ItemProperty $key.PSPath
        if (-not $d.PSObject.Properties['DistributionName']) { continue }
        $item = [ordered]@{ Name = $d.DistributionName; Version = $d.Version; DefaultUid = $d.DefaultUid }
        # -u root로 최초 사용자 생성 대화상자를 피하고 계정 정보만 읽는다.
        foreach ($query in @(
            @{ Key = 'Hostname'; Args = @('hostname') },
            @{ Key = 'Architecture'; Args = @('uname', '-m') },
            @{ Key = 'Release'; Args = @('cat', '/etc/os-release') },
            @{ Key = 'DefaultUserEntry'; Args = @('getent', 'passwd', [string]$d.DefaultUid) }
        )) {
            $linuxArgs = @('-d', $d.DistributionName, '-u', 'root', '--exec') + $query.Args
            $value = (& wsl.exe @linuxArgs 2>&1 | Out-String) -replace "`0", ''
            $item[$query.Key] = $value.Trim()
            $item[$query.Key + 'ExitCode'] = $LASTEXITCODE
        }
        $distros += [pscustomobject]$item
    }
}
$features = @{}
foreach ($name in @('VirtualMachinePlatform', 'Microsoft-Windows-Subsystem-Linux')) {
    try { $features[$name] = [string](Get-WindowsOptionalFeature -Online -FeatureName $name).State }
    catch { $features[$name] = $_.Exception.Message }
}
$wslPackage = @(Get-AppxPackage -Name MicrosoftCorporationII.WindowsSubsystemForLinux | Select-Object -ExpandProperty Version)
$reboot = @()
if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') { $reboot += 'CBS' }
if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') { $reboot += 'WindowsUpdate' }
[ordered]@{
    WindowsComputer = $env:COMPUTERNAME
    WindowsUser = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    IPv4 = @(Get-NetIPAddress -AddressFamily IPv4 | Select-Object -ExpandProperty IPAddress)
    BootTime = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToString('o')
    WslPackageVersions = $wslPackage
    Features = $features
    RebootPending = $reboot
    Distributions = $distros
} | ConvertTo-Json -Depth 6 -Compress
