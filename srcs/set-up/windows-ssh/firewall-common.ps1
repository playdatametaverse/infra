#Requires -Version 5.1
function Get-FirewallGroups {
    [ordered]@{ main = @(100); secondary = @(41,35,76,101); node = @(199,200,201,202,203,204) }
}
function Read-FirewallOptions {
    param([object[]]$Tokens)
    $known = @((Get-FirewallGroups).Values | ForEach-Object { $_ })
    # .206은 방화벽을 설정받는 대상에만 포함한다.
    $validAddresses = @{ ip = $known + @(206); Only = $known; rm = $known }
    $lists = @{ ip = @(); Only = @(); rm = @() }
    $seen = @{}
    $current = $null
    $preview = $false
    $key = Join-Path $env:LOCALAPPDATA 'WslDeploy\keys\id_ed25519'
    foreach ($token in $Tokens) {
        if ($token -is [array]) { throw '숫자는 쉼표 대신 공백으로 나열하세요.' }
        $value = [string]$token
        if ($current -eq 'IdentityFile') {
            if ($value.StartsWith('-') -or -not $value.Trim()) { throw '-IdentityFile 뒤에 키 경로가 필요합니다.' }
            $key = $value; $current = $null; continue
        }
        if ($value.StartsWith('-')) {
            if ($current -and $lists[$current].Count -eq 0) { throw "-$current 뒤에 숫자가 필요합니다." }
            if ($value -notmatch '^-(ip|Only|rm|Preview|IdentityFile)$') { throw "알 수 없는 옵션: $value" }
            $name = $value.Substring(1)
            if ($seen.ContainsKey($name)) { throw "중복 옵션: $value" }
            $seen[$name] = $true
            if ($name -eq 'Preview') { $preview = $true; $current = $null } else { $current = $name }
            continue
        }
        if (-not $current -or $value -notmatch '^[0-9]{1,3}$') { throw "옵션 뒤에 IP 끝자리 숫자를 공백으로 입력하세요: $value" }
        $number = [int]$value
        if ($number -lt 1 -or $number -gt 254 -or $number -notin $validAddresses[$current]) { throw "등록되지 않은 IP 끝자리: $value" }
        $lists[$current] += $number
    }
    if ($current -eq 'IdentityFile') { throw '-IdentityFile 뒤에 키 경로가 필요합니다.' }
    if ($current -and $lists[$current].Count -eq 0) { throw "-$current 뒤에 숫자가 필요합니다." }
    if (-not $lists.ip.Count) { throw '대상을 지정하세요: -ip 201 202 203 204 (내 PC에는 적용하지 않습니다.)' }
    $selected = if ($seen.ContainsKey('Only')) { $lists.Only } else { $known }
    $allowed = @($selected | Where-Object { $_ -notin $lists.rm } | Select-Object -Unique)
    if (-not $allowed.Count) { throw '허용 IP가 0개입니다. 변경하지 않습니다.' }
    $groups = Get-FirewallGroups
    $plan = @(foreach ($name in $groups.Keys) {
        [pscustomobject]@{ Name = $name; Addresses = @($groups[$name] | Where-Object { $_ -in $allowed } | ForEach-Object { "192.168.0.$_" }) }
    })
    [pscustomobject]@{ Targets = @($lists.ip | Select-Object -Unique | ForEach-Object { "192.168.0.$_" }); Plan = $plan; Preview = $preview; Key = $key }
}
function Assert-FirewallTarget {
    param([string]$ExpectedIp)
    # SSH 세션의 접속 주소와 실제 주소가 모두 맞아야 설정한다.
    $connection = @($env:SSH_CONNECTION -split ' ')
    if ($connection.Count -ne 4 -or $connection[2] -ne $ExpectedIp) { throw '대상 IP와 SSH 연결 주소가 일치하지 않습니다.' }
    if ($ExpectedIp -notin @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop | Select-Object -ExpandProperty IPAddress)) { throw '대상 IP가 이 PC에 없습니다.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    if ($identity.Name.Split('\')[-1] -ine 'playdata') { throw '예상한 playdata 계정이 아닙니다.' }
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw '관리자 권한 SSH 세션이 필요합니다.' }
    Get-Service -Name sshd -ErrorAction Stop | Out-Null
}
function Get-FirewallRuleDifference {
    param($Rule, [string[]]$Addresses)
    $differences = @()
    foreach ($field in @('Enabled','Direction','Action','Profile')) {
        $expected = @{ Enabled = 'True'; Direction = 'Inbound'; Action = 'Allow'; Profile = 'Any' }[$field]
        if ([string]$Rule.$field -ne $expected) { $differences += "$field=$($Rule.$field)" }
    }
    $address = $Rule | Get-NetFirewallAddressFilter -ErrorAction Stop
    if (@(Compare-Object @($Addresses | Sort-Object) @($address.RemoteAddress | Sort-Object)).Count) { $differences += "RemoteAddress=$($address.RemoteAddress -join ',')" }
    $port = $Rule | Get-NetFirewallPortFilter -ErrorAction Stop
    if ([string]$port.Protocol -notin @('Any','256') -or [string]$port.LocalPort -ne 'Any' -or [string]$port.RemotePort -ne 'Any') { $differences += 'Protocol/Port 제한' }
    $app = $Rule | Get-NetFirewallApplicationFilter -ErrorAction Stop
    $service = $Rule | Get-NetFirewallServiceFilter -ErrorAction Stop
    if ($app.Program -ne 'Any' -or $service.Service -ne 'Any') { $differences += 'Program/Service 제한' }
    $interface = $Rule | Get-NetFirewallInterfaceFilter -ErrorAction Stop
    $type = $Rule | Get-NetFirewallInterfaceTypeFilter -ErrorAction Stop
    if ([string]$address.LocalAddress -ne 'Any' -or [string]$interface.InterfaceAlias -ne 'Any' -or [string]$type.InterfaceType -ne 'Any') { $differences += 'LocalAddress/Interface 제한' }
    return $differences
}
function Invoke-RemoteFirewall {
    param([string]$ExpectedIp, [object[]]$Plan)
    Assert-FirewallTarget $ExpectedIp
    $profiles = @(Get-NetFirewallProfile -PolicyStore ActiveStore -ErrorAction Stop)
    if (-not $profiles.Count -or @($profiles | Where-Object { -not $_.Enabled -or [string]$_.DefaultInboundAction -eq 'Allow' }).Count) { throw '방화벽 비활성 또는 기본 인바운드 허용 프로필을 먼저 검토하세요.' }
    # 조회 실패는 없음으로 취급하지 않고, 다른 규칙은 자동 삭제하지 않는다.
    $active = @(Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction Stop)
    $local = @(Get-NetFirewallRule -PolicyStore PersistentStore -ErrorAction Stop)
    foreach ($rule in @($active | Where-Object { [string]$_.Enabled -eq 'True' -and [string]$_.Direction -eq 'Inbound' -and $_.Name -notin @('main','secondary','node') })) {
        $address = $rule | Get-NetFirewallAddressFilter -ErrorAction Stop
        Write-Warning "기존 규칙 별도 검토: $($rule.Name) / $($rule.Action) / 출발지 $($address.RemoteAddress -join ',')"
    }
    $ready = $true
    foreach ($group in $Plan) {
        if (-not $group.Addresses.Count) { Write-Host "EMPTY: $($group.Name)"; continue }
        $existing = @(@($active) + @($local) | Where-Object { $_.Name -eq $group.Name -or $_.DisplayName -eq $group.Name })
        if ($existing.Count) { Write-Host "PASS: $($group.Name) (기존 설정 유지)" }
        else {
            New-NetFirewallRule -PolicyStore PersistentStore -Name $group.Name -DisplayName $group.Name -Direction Inbound -Action Allow -Profile Any -Protocol Any -LocalPort Any -RemotePort Any -RemoteAddress $group.Addresses -Enabled True -ErrorAction Stop | Out-Null
            Write-Host "CREATED: $($group.Name)"
        }
        $effective = @(Get-NetFirewallRule -PolicyStore ActiveStore -ErrorAction Stop | Where-Object { $_.Name -eq $group.Name -or $_.DisplayName -eq $group.Name })
        if ($effective.Count -ne 1) { Write-Warning "$($group.Name): 실효 규칙 누락/중복"; $ready = $false; continue }
        $difference = @(Get-FirewallRuleDifference $effective[0] $group.Addresses)
        if ($difference.Count) { Write-Warning "$($group.Name): 요청과 다름: $($difference -join '; ')"; $ready = $false }
    }
    if (-not $ready) { throw '기존/실효 규칙이 요청과 다릅니다. 덮어쓰지 않았으며 SSH 설정을 진행하지 않습니다. 생성된 규칙은 유지됩니다.' }
    # 기존 SSH로 접속하므로 재설치하지 않고 기본 셸과 서비스 시작 상태만 설정한다.
    $shell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (-not (Test-Path -LiteralPath $shell -PathType Leaf)) { throw 'Windows PowerShell 실행 파일이 없습니다.' }
    $registry = 'HKLM:\SOFTWARE\OpenSSH'
    if (-not (Test-Path -LiteralPath $registry)) { New-Item -Path $registry -Force -ErrorAction Stop | Out-Null }
    $properties = Get-ItemProperty -Path $registry -ErrorAction Stop
    $current = $properties.PSObject.Properties['DefaultShell']
    if ($current -and $current.Value -ieq $shell) { Write-Host 'PASS: DefaultShell' }
    else { New-ItemProperty -Path $registry -Name DefaultShell -Value $shell -PropertyType String -Force -ErrorAction Stop | Out-Null; Write-Host 'SET: DefaultShell = Windows PowerShell' }
    Set-Service -Name sshd -StartupType Automatic -ErrorAction Stop
    if ((Get-Service -Name sshd -ErrorAction Stop).Status -ne 'Running') { Start-Service -Name sshd -ErrorAction Stop }
}
function Invoke-FirewallNative {
    param([string]$Program, [string[]]$Arguments)
    $previous = $ErrorActionPreference
    $encoding = [Console]::OutputEncoding
    $lines = [Collections.Generic.List[string]]::new()
    try {
        $ErrorActionPreference = 'Continue'
        $PSNativeCommandUseErrorActionPreference = $false
        [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
        & $Program @Arguments 2>&1 | ForEach-Object { $line = [string]$_; Write-Host $line; $lines.Add($line) }
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $previous; [Console]::OutputEncoding = $encoding }
    [pscustomobject]@{ Code = $code; Lines = $lines.ToArray() }
}
function ConvertTo-FirewallCommand {
    param([string]$Body)
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($Body))
    $command = "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -OutputFormat Text -EncodedCommand $encoded"
    if ($command.Length -ge 8000) { throw '원격 명령 길이 초과.' }
    return $command
}
function Get-FirewallLocalAddresses {
    # 로컬 설정은 변경하지 않고 현재 PC의 주소만 조회한다.
    foreach ($adapter in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
        foreach ($address in $adapter.GetIPProperties().UnicastAddresses) {
            if ($address.Address.AddressFamily -eq [Net.Sockets.AddressFamily]::InterNetwork) { $address.Address.ToString() }
        }
    }
}
function Invoke-FirewallDeployment {
    param($Options, [string]$SourceDirectory)
    foreach ($group in $Options.Plan) { Write-Host "$($group.Name): $($group.Addresses -join ', ') / 모든 프로토콜·포트" }
    Write-Host "대상: $($Options.Targets -join ', ')"
    if ($Options.Preview) { Write-Host 'PREVIEW: 접속/전송/설정 변경 없음. 기존 규칙 유무는 실행 시 조회합니다.'; return }
    $localTargets = @($Options.Targets | Where-Object { $_ -in @(Get-FirewallLocalAddresses) })
    if ($localTargets.Count) { throw "현재 PC는 배포 대상에서 제외하세요: $($localTargets -join ', ')" }
    foreach ($program in @('ssh.exe','scp.exe')) { Get-Command $program -ErrorAction Stop | Out-Null }
    $key = (Resolve-Path -LiteralPath $Options.Key -ErrorAction Stop).Path
    $sshOptions = @('-i',$key,'-o','IdentitiesOnly=yes','-o','BatchMode=yes','-o','StrictHostKeyChecking=yes','-o','ConnectTimeout=8','-o','ServerAliveInterval=10','-o','ServerAliveCountMax=2')
    $common = [IO.File]::ReadAllText((Join-Path $SourceDirectory 'firewall-common.ps1'))
    # 전체 대상이 준비되어야 첫 변경을 시작한다. 키/호스트 키는 자동 등록하지 않는다.
    $failures = @()
    foreach ($ip in $Options.Targets) {
        Write-Host "[$ip] 연결 및 권한 확인"
        $check = "`$ErrorActionPreference='Stop'; [Console]::OutputEncoding = New-Object Text.UTF8Encoding(`$false); function Assert-FirewallTarget { ${function:Assert-FirewallTarget} }; try { Assert-FirewallTarget '$ip'; Write-Output 'FIREWALL_READY:$ip' } catch { Write-Output (`$_.Exception.Message); exit 1 }"
        try {
            $result = Invoke-FirewallNative ssh.exe ($sshOptions + @("playdata@$ip", (ConvertTo-FirewallCommand $check)))
            if ($result.Code -ne 0 -or "FIREWALL_READY:$ip" -notin $result.Lines) {
                $detail = ($result.Lines | Select-Object -Last 6) -join ' | '
                throw "접속/인증/권한 확인 실패 (종료 코드 $($result.Code)): $detail"
            }
        } catch { $failures += $ip; Write-Host "[$ip] ERROR: $($_.Exception.Message)" }
    }
    if ($failures.Count) { throw "연결 점검 실패: $($failures -join ', '). 모든 대상의 설정 적용을 취소했습니다." }
    $json = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject @($Options.Plan) -Depth 4 -Compress)))
    foreach ($ip in $Options.Targets) {
        $name = 'firewall-' + [guid]::NewGuid().ToString('N') + '.ps1'
        $temporary = Join-Path ([IO.Path]::GetTempPath()) $name
        try {
            $body = $common + "`n`$ErrorActionPreference='Stop'; Set-StrictMode -Version Latest`n`$plan = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('$json')) | ConvertFrom-Json`nInvoke-RemoteFirewall -ExpectedIp '$ip' -Plan @(`$plan)`nWrite-Output 'FIREWALL_OK:$ip'"
            [IO.File]::WriteAllText($temporary, $body, [Text.UTF8Encoding]::new($true))
            $hash = (Get-FileHash -LiteralPath $temporary -Algorithm SHA256).Hash
            Write-Host "[$ip] SCP 전송"
            $copy = Invoke-FirewallNative scp.exe ($sshOptions + @($temporary,"playdata@${ip}:$name"))
            if ($copy.Code -ne 0) { throw "SCP 전송 실패 (종료 코드 $($copy.Code)); 원격에 부분 전송 파일 $name 이 남을 수 있습니다." }
            $launch = @"
`$ErrorActionPreference='Stop'
`$ProgressPreference='SilentlyContinue'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding(`$false)
`$path = Join-Path `$env:USERPROFILE '$name'
try {
    if ((Get-FileHash -LiteralPath `$path -Algorithm SHA256).Hash -ne '$hash') { throw 'Transferred script hash mismatch.' }
    & `$path
} catch { Write-Output ('ERROR: ' + `$_.Exception.Message); exit 1 }
finally { if (Test-Path -LiteralPath `$path) { Remove-Item -LiteralPath `$path -Force -ErrorAction Continue } }
"@
            $run = Invoke-FirewallNative ssh.exe ($sshOptions + @("playdata@$ip",(ConvertTo-FirewallCommand $launch)))
            if ($run.Code -ne 0 -or "FIREWALL_OK:$ip" -notin $run.Lines) { throw "원격 설정 실패 (종료 코드 $($run.Code)). 위 오류를 확인하세요." }
            Write-Host "[$ip] COMPLETE: 방화벽 및 SSH 기본 셸 설정. 새 SSH 연결부터 PowerShell이 열립니다."
        } catch {
            $position = [array]::IndexOf([string[]]$Options.Targets, $ip)
            foreach ($pending in @($Options.Targets | Select-Object -Skip ($position + 1))) { Write-Host "[$pending] NOT RUN" }
            throw "[$ip] ERROR: $($_.Exception.Message) 이미 적용한 노드는 되돌리지 않습니다."
        } finally { if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force } }
    }
}

