#Requires -Version 5.1
[CmdletBinding()]
param([switch]$FunctionsOnly)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-CaptureDecision {
    param([int]$DumpCount, [int]$SessionCount, [long]$FreeBytes, [long]$PrivateBytes,
        [string[]]$Services, [bool]$StopRequested)
    if ($StopRequested) { return 'stop-requested' }
    if ($DumpCount -ge 3) { return 'dump-limit' }
    if ($SessionCount -ge 20) { return 'session-limit' }
    if ($Services.Count -ne 1 -or $Services[0] -ne 'iphlpsvc') { return 'shared-or-wrong-process' }
    if ($FreeBytes -lt [Math]::Max(5GB, (2 * $PrivateBytes + 1GB))) { return 'low-disk' }
    return 'capture'
}

function Write-DiagnosticJson {
    param([string]$Path, [object]$Value)
    $json = $Value | ConvertTo-Json -Depth 6
    [IO.File]::WriteAllText("$Path.tmp", $json, [Text.UTF8Encoding]::new($false))
    if ([IO.File]::Exists($Path)) { [IO.File]::Replace("$Path.tmp", $Path, [NullString]::Value) }
    else { [IO.File]::Move("$Path.tmp", $Path) }
}

function Assert-ProcDump {
    param([string]$Path)
    $signature = Get-AuthenticodeSignature -LiteralPath $Path
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation(?:,|$)') {
        throw 'ProcDump must have a valid Microsoft signature.'
    }
    $info = (Get-Item -LiteralPath $Path).VersionInfo
    if ($info.OriginalFilename -notmatch '^procdump(64)?(\.exe)?$') { throw 'This is not a ProcDump executable.' }
}

function Get-IPHelperTarget {
    $service = Get-CimInstance Win32_Service -Filter "Name='iphlpsvc'"
    if ($service.State -ne 'Running' -or $service.ProcessId -eq 0) { return $null }
    $targetId = [int]$service.ProcessId
    $process = Get-Process -Id $targetId -ErrorAction SilentlyContinue
    if ($null -eq $process) { return $null } # Normal race while SCM is recovering the service.
    if ($process.ProcessName -ne 'svchost') { throw 'Unexpected IP Helper host process.' }
    $services = @(Get-CimInstance Win32_Service -Filter "ProcessId=$targetId" | Select-Object -ExpandProperty Name)
    if ('iphlpsvc' -notin $services) { return $null }
    [pscustomobject]@{
        Id = $targetId
        Started = $process.StartTime.ToUniversalTime().ToString('o')
        PrivateBytes = $process.PrivateMemorySize64
        Services = $services
    }
}

function Save-DiagnosticSnapshot {
    param([string]$Folder, [string]$Label, [object]$Target)
    $data = [ordered]@{ time = (Get-Date).ToString('o'); computer = $env:COMPUTERNAME; target = $Target }
    $queries = [ordered]@{
        service = { Get-CimInstance Win32_Service -Filter "Name='iphlpsvc'" | Select-Object Name,State,ProcessId,StartMode,ExitCode }
        networkProfiles = { Get-NetConnectionProfile | Select-Object InterfaceAlias,NetworkCategory,IPv4Connectivity }
        addresses = { Get-NetIPAddress -AddressFamily IPv4 | Select-Object InterfaceAlias,IPAddress,PrefixLength }
        portproxy = { @(& netsh.exe interface portproxy show all) }
        recovery = { @(& sc.exe qfailure iphlpsvc) }
        monitoringTask = { Get-ScheduledTaskInfo -TaskName 'Metaverse-Monitoring-PortProxy' | Select-Object LastRunTime,LastTaskResult,NextRunTime }
        schedulerLog = { Get-WinEvent -ListLog 'Microsoft-Windows-TaskScheduler/Operational' | Select-Object LogName,IsEnabled,RecordCount }
        lastPortproxyRun = {
            $last = Join-Path $env:ProgramData 'MetaverseMonitoring\last-run.json'
            if (Test-Path -LiteralPath $last) { [IO.File]::ReadAllText($last) }
        }
    }
    foreach ($key in $queries.Keys) {
        try { $data[$key] = @(& $queries[$key]) }
        catch { $data[$key] = @{ error = $_.Exception.Message } }
    }
    foreach ($log in @('Application','System','Microsoft-Windows-NetworkProfile/Operational',
        'Microsoft-Windows-WindowsUpdateClient/Operational','Microsoft-Windows-TaskScheduler/Operational')) {
        try {
            $data[$log] = @(Get-WinEvent -FilterHashtable @{ LogName=$log; StartTime=(Get-Date).AddMinutes(-15) } -MaxEvents 200 -ErrorAction Stop |
                Select-Object TimeCreated,Id,ProviderName,LevelDisplayName,Message)
        } catch { $data[$log] = @{ error = $_.Exception.Message } }
    }
    Write-DiagnosticJson (Join-Path $Folder "$Label.json") $data
}

function Stop-OurCapture {
    param([Diagnostics.Process]$Capture, [int]$TargetId, [string]$ProcDump)
    if ($null -eq $Capture -or $Capture.HasExited) { return }
    # Microsoft-documented graceful detach. Never kill svchost or the debugger.
    & $ProcDump -cancel $TargetId | Out-Null
    if (-not $Capture.WaitForExit(30000)) { throw 'ProcDump did not detach within 30 seconds. Do not force-stop the task; inspect it manually.' }
}

function Start-IPHelperWatch {
    $runtime = $PSScriptRoot
    $exe = Join-Path $runtime 'procdump64.exe'
    $stopFile = Join-Path $runtime 'stop.request'
    $statusFile = Join-Path $runtime 'status.json'
    $captures = Join-Path $runtime 'captures'
    $mutex = [Threading.Mutex]::new($false, 'Global\Metaverse-IPHelper-Diagnostics')
    $owned = $false
    $capture = $null
    $targetId = 0
    try {
        try { $owned = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $owned = $true }
        if (-not $owned) { return }
        if (Test-Path -LiteralPath $stopFile) { return }
        Assert-ProcDump $exe
        $config = Get-Content -LiteralPath (Join-Path $runtime 'config.json') -Raw | ConvertFrom-Json
        if ($config.node -notin @(201,202,203)) { throw 'Unexpected node configuration.' }
        if (-not (Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -eq "192.168.0.$($config.node)")) {
            throw 'The configured node LAN address is not present.'
        }
        if (-not (Test-Path -LiteralPath $captures)) { New-Item -ItemType Directory -Path $captures | Out-Null }
        $state = 'waiting-for-service'
        while (-not (Test-Path -LiteralPath $stopFile)) {
            $target = Get-IPHelperTarget
            if ($null -eq $target) {
                Write-DiagnosticJson $statusFile @{ state='waiting-for-service'; time=(Get-Date).ToString('o') }
                Start-Sleep -Seconds 5
                continue
            }
            $dumpCount = @(Get-ChildItem -LiteralPath $captures -Filter '*.dmp' -File -Recurse).Count
            $sessionCount = @(Get-ChildItem -LiteralPath $captures -Directory).Count
            $drive = [IO.DriveInfo]::new([IO.Path]::GetPathRoot($runtime))
            $state = Get-CaptureDecision $dumpCount $sessionCount $drive.AvailableFreeSpace $target.PrivateBytes $target.Services (Test-Path -LiteralPath $stopFile)
            if ($state -ne 'capture') { break }
            # Refuse to share a target with another ProcDump debugger; cancellation affects all monitors of that PID.
            if (@(Get-Process -Name procdump,procdump64 -ErrorAction SilentlyContinue).Count) { throw 'Another ProcDump instance is running; stop and inspect it first.' }
            $folder = Join-Path $captures ((Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '-' + $target.Id)
            New-Item -ItemType Directory -Path $folder | Out-Null
            Save-DiagnosticSnapshot $folder 'before' $target
            $check = Get-IPHelperTarget
            if ($null -eq $check -or $check.Id -ne $target.Id -or $check.Started -ne $target.Started) { continue }
            if ($check.Services.Count -ne 1 -or $check.Services[0] -ne 'iphlpsvc') { throw 'Service host membership changed before attachment.' }
            $targetId = $target.Id
            $captureArguments = "-accepteula -ma -e -n 1 $targetId `"$folder`""
            $capture = Start-Process -FilePath $exe -ArgumentList $captureArguments -WindowStyle Hidden -PassThru `
                -RedirectStandardOutput (Join-Path $folder 'procdump.stdout.log') -RedirectStandardError (Join-Path $folder 'procdump.stderr.log')
            while (-not $capture.WaitForExit(5000)) {
                $state = 'monitor-running-check-procdump-log'
                if (Test-Path -LiteralPath $stopFile) { $state = 'stop-requested' }
                elseif ($drive.AvailableFreeSpace -lt 2GB) { $state = 'low-disk-during-capture' }
                if ($state -ne 'monitor-running-check-procdump-log') {
                    Stop-OurCapture $capture $targetId $exe
                    break
                }
                Write-DiagnosticJson $statusFile @{ state=$state; time=(Get-Date).ToString('o'); target=$target; monitorPid=$capture.Id; folder=$folder }
            }
            $capture.WaitForExit()
            $exitCode = $capture.ExitCode
            $capture.Dispose()
            $capture = $null
            Start-Sleep -Seconds 5 # Allow SCM/WER events to arrive after the crash.
            Save-DiagnosticSnapshot $folder 'after' $target
            if ($state -in @('stop-requested','low-disk-during-capture')) { break }
            if ($exitCode -ne 0) { throw "ProcDump exited with code $exitCode; inspect $folder. Compatibility/attachment is not confirmed." }
            $after = Get-IPHelperTarget
            if ($null -ne $after -and $after.Id -eq $target.Id -and $after.Started -eq $target.Started -and
                @(Get-ChildItem -LiteralPath $folder -Filter '*.dmp' -File).Count -eq 0) {
                throw 'ProcDump exited without a dump while the same service process is alive. Inspect logs before retrying.'
            }
        }
        if (Test-Path -LiteralPath $stopFile) { $state = 'stop-requested' }
        [IO.File]::WriteAllText($stopFile, $state)
        Write-DiagnosticJson $statusFile @{ state=$state; time=(Get-Date).ToString('o') }
    } catch {
        [IO.File]::WriteAllText($stopFile, 'error')
        Write-DiagnosticJson $statusFile @{ state='error'; time=(Get-Date).ToString('o'); error=$_.Exception.Message }
        throw
    } finally {
        try { Stop-OurCapture $capture $targetId $exe }
        finally { if ($owned) { $mutex.ReleaseMutex() }; $mutex.Dispose() }
    }
}

if (-not $FunctionsOnly) { Start-IPHelperWatch }
