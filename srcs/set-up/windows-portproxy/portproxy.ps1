#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Show', 'Check', 'Apply')][string]$Mode = 'Show',
    [string]$ConfigPath,
    [string]$Node
)

function Assert-ProxyIPv4 {
    param([string]$Address)
    $parsed = $null
    if ($Address -notmatch '^\d{1,3}(\.\d{1,3}){3}$' -or
        -not [Net.IPAddress]::TryParse($Address, [ref]$parsed) -or
        $parsed.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork -or
        $parsed.ToString() -ne $Address -or $Address -eq '0.0.0.0' -or
        $Address.StartsWith('127.') -or [int]$Address.Split('.')[0] -ge 224) {
        throw "사용 가능한 단일 IPv4 주소가 아닙니다: $Address"
    }
}

function Assert-ProxyFields {
    param($Value, [string[]]$Fields)
    if ($null -eq $Value) { throw '설정 항목이 비어 있습니다.' }
    $actual = @($Value.PSObject.Properties.Name)
    if (@(Compare-Object $actual $Fields).Count) {
        throw "설정 필드가 맞지 않습니다. 필요한 필드: $($Fields -join ', ')"
    }
}

function Read-ProxyConfig {
    param([string]$Path, [string]$NodeId)
    if (-not $Path -or -not $NodeId) { throw 'Check/Apply에는 -ConfigPath와 -Node가 필요합니다.' }
    $config = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    Assert-ProxyFields $config @('schemaVersion', 'services', 'nodes')
    if ($config.schemaVersion -ne 1) { throw '지원하는 schemaVersion은 1입니다.' }
    if ($config.services -isnot [array] -or $config.nodes -isnot [array] -or
        $config.services.Count -eq 0 -or $config.nodes.Count -eq 0) { throw 'services와 nodes는 비어 있지 않은 배열이어야 합니다.' }
    $services = @{}
    foreach ($service in $config.services) {
        Assert-ProxyFields $service @('name', 'listenPort', 'connectPort')
        if ($service.name -isnot [string] -or $service.name -notmatch '^[a-z][a-z0-9-]*$' -or $services.ContainsKey($service.name)) {
            throw "서비스 이름이 잘못되었거나 중복됩니다: $($service.name)"
        }
        foreach ($port in @($service.listenPort, $service.connectPort)) {
            if (($port -isnot [int] -and $port -isnot [long]) -or $port -lt 1 -or $port -gt 65535) {
                throw "포트는 1~65535 정수여야 합니다: $port"
            }
        }
        $services[$service.name] = $service
    }
    $ids = @{}; $addresses = @{}; $selected = $null
    foreach ($item in $config.nodes) {
        Assert-ProxyFields $item @('id', 'listenAddress', 'distribution', 'services')
        if ($item.id -isnot [string] -or $item.id -notmatch '^[a-zA-Z0-9_-]+$' -or $ids.ContainsKey($item.id)) {
            throw "노드 ID가 잘못되었거나 중복됩니다: $($item.id)"
        }
        $ids[$item.id] = $true
        Assert-ProxyIPv4 $item.listenAddress
        if ($addresses.ContainsKey($item.listenAddress)) { throw '노드의 Windows IP가 중복됩니다.' }
        $addresses[$item.listenAddress] = $true
        if ($item.distribution -isnot [string] -or $item.distribution -notmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]*$') {
            throw 'WSL 배포판 이름이 잘못되었습니다.'
        }
        if ($item.services -isnot [array] -or $item.services.Count -eq 0) { throw '노드의 services는 비어 있지 않은 배열이어야 합니다.' }
        $ports = @{}
        foreach ($name in $item.services) {
            if ($name -isnot [string] -or -not $services.ContainsKey($name)) { throw "정의되지 않은 서비스: $name" }
            $port = [string]$services[$name].listenPort
            if ($ports.ContainsKey($port)) { throw "노드 $($item.id)의 수신 포트가 중복됩니다: $port" }
            $ports[$port] = $true
        }
        if ($item.id -eq $NodeId) { $selected = $item }
    }
    if ($null -eq $selected) { throw "설정에 노드가 없습니다: $NodeId" }
    [pscustomobject]@{ Node = $selected; Rules = @($selected.services | ForEach-Object { $services[$_] }) }
}

function Invoke-ProxyNative {
    param([string]$Program, [string[]]$Arguments)
    # 셸 문자열을 조립하지 않고 검증한 인수를 네이티브 프로그램에 전달한다.
    $oldEncoding = [Console]::OutputEncoding
    $oldUtf8 = $env:WSL_UTF8
    try {
        [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
        $env:WSL_UTF8 = '1'
        $output = @(& $Program @Arguments 2>&1)
        $code = $LASTEXITCODE
        $message = ($output | Out-String) -replace "`0", ''
        if ($code -ne 0) { throw "$Program 실패($code): $message" }
        $message.Trim()
    } finally {
        [Console]::OutputEncoding = $oldEncoding
        $env:WSL_UTF8 = $oldUtf8
    }
}

function Get-ProxyRules {
    # 표시 언어에 영향을 받지 않도록 netsh의 영속 규칙 저장소를 읽기만 한다.
    foreach ($type in @('v4tov4', 'v4tov6', 'v6tov4', 'v6tov6')) {
        $path = "HKLM:\SYSTEM\CurrentControlSet\Services\PortProxy\$type\tcp"
        if (-not (Test-Path -LiteralPath $path)) { continue }
        $key = Get-Item -LiteralPath $path -ErrorAction Stop
        try {
            foreach ($name in $key.GetValueNames()) {
                $listen = $name -split '/'; $connect = ([string]$key.GetValue($name)) -split '/'
                if ($listen.Count -ne 2 -or $connect.Count -ne 2) { throw "알 수 없는 기존 portproxy 규칙: $name" }
                [pscustomobject]@{ Type = $type; ListenAddress = $listen[0]; ListenPort = [int]$listen[1]; ConnectAddress = $connect[0]; ConnectPort = [int]$connect[1] }
            }
        } finally { $key.Close() }
    }
}

function Assert-ProxyHost {
    param($Target)
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not ([Security.Principal.WindowsPrincipal]$identity).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw '대상 Windows에서 WSL 소유 사용자의 관리자 PowerShell로 실행하세요.'
    }
    $local = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop | Where-Object AddressState -eq 'Preferred')
    if ($Target.listenAddress -notin $local.IPAddress) { throw '선택한 노드의 IP가 이 Windows PC에 없습니다. 다른 PC에는 적용하지 않습니다.' }
    if ((Get-Service iphlpsvc -ErrorAction Stop).Status -ne 'Running') { throw 'IP Helper 서비스가 실행 중이어야 합니다. 서비스 설정은 별도로 준비하세요.' }
    $registered = @(Get-ChildItem 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss' -ErrorAction Stop |
        ForEach-Object { Get-ItemProperty $_.PSPath } | Where-Object DistributionName -eq $Target.distribution)
    if ($registered.Count -ne 1 -or $registered[0].Version -ne 2) { throw '현재 Windows 사용자에게 해당 WSL2 배포판이 등록되어 있지 않습니다.' }
}

function Get-ProxyWslAddress {
    param($Target)
    $running = Invoke-ProxyNative wsl.exe @('--list', '--running', '--quiet')
    if ($Target.distribution -notin @($running -split '\r?\n' | ForEach-Object { $_.Trim() })) {
        throw "WSL이 중지되어 있습니다. 먼저 시작하세요: wsl -d $($Target.distribution)"
    }
    # Docker 등의 다른 인터페이스 대신 Windows LAN 주소로 향하는 경로의 출발지 IP를 사용한다.
    $json = Invoke-ProxyNative wsl.exe @('-d', $Target.distribution, '--exec', 'ip', '-j', '-4', 'route', 'get', $Target.listenAddress)
    # PowerShell 5.1은 JSON 배열을 파이프라인에서 한 객체로 반환할 수 있다.
    $decoded = $json | ConvertFrom-Json -ErrorAction Stop
    $routes = @($decoded)
    if ($routes.Count -ne 1 -or -not $routes[0].PSObject.Properties['prefsrc']) { throw 'WSL 전달 주소를 하나로 확정할 수 없습니다.' }
    $address = [string]$routes[0].prefsrc
    Assert-ProxyIPv4 $address
    if ($address -eq $Target.listenAddress) { throw 'Windows와 WSL 주소가 같습니다. 이 스크립트는 WSL2 NAT용입니다.' }
    $address
}

function Get-ProxyListeners {
    @(Get-NetTCPConnection -ErrorAction Stop | Where-Object State -eq 'Listen')
}

function Get-ProxyPlan {
    param($Selection, [string]$WslAddress, [object[]]$Existing, [object[]]$Listeners)
    foreach ($rule in $Selection.Rules) {
        $address = $Selection.Node.listenAddress
        $overlap = @($Existing | Where-Object { $_.ListenPort -eq $rule.listenPort -and ($_.ListenAddress -in @($address, '0.0.0.0', '::')) })
        $exact = @($overlap | Where-Object { $_.Type -eq 'v4tov4' -and $_.ListenAddress -eq $address })
        $state = 'Add'; $reason = ''; $before = $null
        if ($exact.Count -eq 1) { $before = $exact[0] }
        if ($overlap.Count -ne $exact.Count -or $exact.Count -gt 1) {
            $state = 'Conflict'; $reason = '전체 주소 또는 다른 유형의 기존 전달 규칙과 충돌'
        } elseif ($exact.Count -eq 1) {
            if ($before.ConnectPort -ne $rule.connectPort) { $state = 'Conflict'; $reason = '기존 규칙의 목적지 포트가 다름' }
            elseif ($before.ConnectAddress -eq $WslAddress) { $state = 'Unchanged' }
            else { $state = 'Update' }
        } elseif (@($Listeners | Where-Object { $_.LocalPort -eq $rule.listenPort -and $_.LocalAddress -in @($address, '0.0.0.0', '::') }).Count) {
            $state = 'Conflict'; $reason = '다른 TCP 수신자가 포트를 사용 중'
        }
        [pscustomobject]@{ Service = $rule.name; Action = $state; ListenAddress = $address; ListenPort = $rule.listenPort;
            ConnectAddress = $WslAddress; ConnectPort = $rule.connectPort; Previous = $before; Reason = $reason }
    }
}

function Set-ProxyRule {
    param($Plan)
    $verb = if ($Plan.Action -eq 'Add') { 'add' } else { 'set' }
    Invoke-ProxyNative netsh.exe @('interface', 'portproxy', $verb, 'v4tov4',
        "listenaddress=$($Plan.ListenAddress)", "listenport=$($Plan.ListenPort)",
        "connectaddress=$($Plan.ConnectAddress)", "connectport=$($Plan.ConnectPort)", 'protocol=tcp') | Out-Null
}

function Test-ProxyBackend {
    param([string]$Address, [int]$Port)
    $client = New-Object Net.Sockets.TcpClient
    $pending = $null
    try {
        $pending = $client.BeginConnect($Address, $Port, $null, $null)
        if (-not $pending.AsyncWaitHandle.WaitOne(1500)) { return $false }
        $client.EndConnect($pending)
        return $true
    } catch { return $false }
    finally { if ($pending) { $pending.AsyncWaitHandle.Close() }; $client.Close() }
}

function Invoke-PortProxy {
    param([string]$Operation, [string]$Path, [string]$NodeId)
    if ($Operation -eq 'Show') { Get-ProxyRules; return }
    $selection = Read-ProxyConfig $Path $NodeId
    Assert-ProxyHost $selection.Node
    $wslAddress = Get-ProxyWslAddress $selection.Node
    $plan = @(Get-ProxyPlan $selection $wslAddress @(Get-ProxyRules) @(Get-ProxyListeners))
    if ($Operation -eq 'Check') { $plan; return }
    # 한 규칙이라도 충돌하면 변경을 시작하지 않는다.
    if (@($plan | Where-Object Action -eq 'Conflict').Count) { $plan; throw '충돌을 해결한 뒤 다시 실행하세요. 적용하지 않았습니다.' }
    foreach ($entry in $plan) {
        # 검토 이후 다른 작업이 규칙이나 WSL IP를 바꿨으면 중단한다.
        if ((Get-ProxyWslAddress $selection.Node) -ne $wslAddress) { throw 'WSL IP가 변경되었습니다. 다시 Check를 실행하세요.' }
        $current = @(Get-ProxyPlan $selection $wslAddress @(Get-ProxyRules) @(Get-ProxyListeners) | Where-Object Service -eq $entry.Service)[0]
        if (($current | ConvertTo-Json -Depth 4 -Compress) -ne ($entry | ConvertTo-Json -Depth 4 -Compress)) {
            throw "적용 중 상태가 변경되었습니다: $($entry.Service). 앞서 적용한 규칙은 유지합니다."
        }
        if ($entry.Action -ne 'Unchanged') { Set-ProxyRule $entry }
        $saved = @(Get-ProxyRules | Where-Object { $_.Type -eq 'v4tov4' -and $_.ListenAddress -eq $entry.ListenAddress -and $_.ListenPort -eq $entry.ListenPort })
        if ($saved.Count -ne 1 -or $saved[0].ConnectAddress -ne $entry.ConnectAddress -or $saved[0].ConnectPort -ne $entry.ConnectPort) {
            throw "규칙 저장 검증 실패: $($entry.Service). 현재 규칙을 Show로 확인하세요."
        }
        [pscustomobject]@{ Service = $entry.Service; Result = $entry.Action; Windows = "$($entry.ListenAddress):$($entry.ListenPort)";
            WSL = "$($entry.ConnectAddress):$($entry.ConnectPort)"; RuleVerified = $true;
            BackendTcpReachable = (Test-ProxyBackend $entry.ConnectAddress $entry.ConnectPort) }
    }
}

# 테스트에서는 함수만 불러온다. 실제 실행은 오류 시 종료 코드 1을 반환한다.
if ($MyInvocation.InvocationName -ne '.') {
    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest
    try { Invoke-PortProxy $Mode $ConfigPath $Node }
    catch { Write-Error -ErrorAction Continue $_; exit 1 }
}
