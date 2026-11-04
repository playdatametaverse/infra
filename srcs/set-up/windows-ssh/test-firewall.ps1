#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'firewall-common.ps1')
$script:checks = 0
function Assert-Test { param($Condition, $Message) if (-not $Condition) { throw $Message }; $script:checks++ }
function Expect-Failure { param([scriptblock]$Body, [string]$Pattern) $caught = $false; try { & $Body } catch { $caught = $true; Assert-Test ($_.Exception.Message -match $Pattern) "Unexpected failure: $_" }; Assert-Test $caught 'Expected failure did not occur.' }
function Assert-Syntax { param([string]$Text) $t = $null; $e = $null; [void][Management.Automation.Language.Parser]::ParseInput($Text,[ref]$t,[ref]$e); Assert-Test ($e.Count -eq 0) "Syntax: $e" }
$root = $PSScriptRoot
foreach ($name in @('firewall.ps1','firewall-common.ps1')) { Assert-Syntax ([IO.File]::ReadAllText((Join-Path $root $name))) }
# 실제 로컬 하위 프로세스의 stderr와 비정상 종료 코드를 확인한다. 외부 연결은 없다.
$native = Invoke-FirewallNative powershell.exe @('-NoProfile','-Command',"Write-Output 'native-output'; [Console]::Error.WriteLine('native-error'); exit 17")
Assert-Test ($native.Code -eq 17 -and 'native-output' -in $native.Lines -and ($native.Lines -join '') -match 'native-error') 'Native stderr/exit code handling.'
$o = Read-FirewallOptions @('-ip',201,202,201,'-Only',100,201,202,'-rm',202,'-Preview')
Assert-Test (($o.Targets -join ',') -eq '192.168.0.201,192.168.0.202') 'Target parsing.'
Assert-Test (($o.Plan[2].Addresses -join ',') -eq '192.168.0.201') 'Option boundaries.'
Assert-Test ($o.Plan[1].Addresses.Count -eq 0 -and $o.Preview) 'Empty group/preview.'
foreach ($bad in @(@(),@('-ip'),@('-ip',0),@('-ip',255),@('-ip',205),@('-ip','192.168.0.201'),@('-ip',201,'-rm'),@('-ip',201,'-unknown'),@('-ip',201,'-Only',100,'-rm',100),@('-ip',201,'-Only','-rm',100),@('-ip',201,'-ip',202),@('-ip','201,202'),@('-ip',201,'-IdentityFile'))) {
    Expect-Failure { Read-FirewallOptions -Tokens $bad | Out-Null } '.'
}
# 실제 Windows 변경 명령은 모두 아래 모의 함수로 대체한다.
function Assert-FirewallTarget { param($ExpectedIp) if ($script:state.TargetError) { throw 'Target mismatch' } }
function Get-NetFirewallProfile { [CmdletBinding()]param($PolicyStore) [pscustomobject]@{Enabled = $true; DefaultInboundAction = 'Block'} }
function Get-NetFirewallRule { [CmdletBinding()]param($PolicyStore) if ($script:state.QueryError) { throw 'query failure' }; $script:state.Rules }
function New-NetFirewallRule {
    [CmdletBinding()]param($PolicyStore,$Name,$DisplayName,$Direction,$Action,$Profile,$Protocol,$LocalPort,$RemotePort,$RemoteAddress,$Enabled)
    $script:state.Creates++
    $script:state.Rules += [pscustomobject]@{Name=$Name;DisplayName=$DisplayName;Direction=$Direction;Action=$Action;Profile=$Profile;Protocol=$Protocol;LocalPort=$LocalPort;RemotePort=$RemotePort;RemoteAddress=$RemoteAddress;Enabled=$Enabled;Program='Any';Service='Any';LocalAddress='Any';InterfaceAlias='Any';InterfaceType='Any'}
}
function Get-NetFirewallAddressFilter { [CmdletBinding()]param([Parameter(ValueFromPipeline)]$InputObject) process { $InputObject } }
function Get-NetFirewallPortFilter { [CmdletBinding()]param([Parameter(ValueFromPipeline)]$InputObject) process { $InputObject } }
function Get-NetFirewallApplicationFilter { [CmdletBinding()]param([Parameter(ValueFromPipeline)]$InputObject) process { $InputObject } }
function Get-NetFirewallServiceFilter { [CmdletBinding()]param([Parameter(ValueFromPipeline)]$InputObject) process { $InputObject } }
function Get-NetFirewallInterfaceFilter { [CmdletBinding()]param([Parameter(ValueFromPipeline)]$InputObject) process { $InputObject } }
function Get-NetFirewallInterfaceTypeFilter { [CmdletBinding()]param([Parameter(ValueFromPipeline)]$InputObject) process { $InputObject } }
function Get-ItemProperty { [CmdletBinding()]param($Path) if ($script:state.ShellSet) { [pscustomobject]@{DefaultShell=(Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe')} } else { [pscustomobject]@{} } }
function New-ItemProperty { [CmdletBinding()]param($Path,$Name,$Value,$PropertyType,[switch]$Force) $script:state.ShellWrites++; $script:state.ShellSet=$true }
function Set-Service { [CmdletBinding()]param($Name,$StartupType) $script:state.ServiceWrites++ }
function Get-Service { [CmdletBinding()]param($Name) [pscustomobject]@{Status='Running'} }
function Start-Service { [CmdletBinding()]param($Name) throw 'Running service must not restart.' }
function Test-Path { [CmdletBinding()]param($LiteralPath,$Path,$PathType,[switch]$IsValid) if ($LiteralPath -eq 'HKLM:\SOFTWARE\OpenSSH') { return $true }; Microsoft.PowerShell.Management\Test-Path @PSBoundParameters }
function Reset-State { $script:state = @{Rules=@();Creates=0;ShellWrites=0;ShellSet=$false;ServiceWrites=0;TargetError=$false;QueryError=$false} }
$plan = (Read-FirewallOptions @('-ip',201)).Plan
Reset-State
Invoke-RemoteFirewall -ExpectedIp '192.168.0.201' -Plan $plan
Assert-Test ($state.Creates -eq 3 -and $state.ShellWrites -eq 1) 'New rules/shell.'
Assert-Test (($state.Rules[1].RemoteAddress -join ',') -eq '192.168.0.41,192.168.0.35,192.168.0.76,192.168.0.101') 'Secondary scope.'
Assert-Test ($state.Rules[2].RemoteAddress.Count -eq 6) 'Node scope.'
Assert-Test (@($state.Rules | Where-Object {$_.Protocol -ne 'Any' -or $_.LocalPort -ne 'Any'}).Count -eq 0) 'All protocols/ports.'
Invoke-RemoteFirewall -ExpectedIp '192.168.0.201' -Plan $plan
Assert-Test ($state.Creates -eq 3 -and $state.ShellWrites -eq 1) 'Repeat must not recreate rules/shell.'
$state.Rules[0].Enabled = 'False'
$writes = $state.ServiceWrites
Expect-Failure { Invoke-RemoteFirewall '192.168.0.201' $plan } '요청과 다릅니다'
Assert-Test ($state.Creates -eq 3 -and $state.ServiceWrites -eq $writes -and $state.Rules[0].Enabled -eq 'False') 'Preserve disabled rule; no service change.'
$state.Rules[0].Enabled = 'True'
$state.Rules[0].LocalPort = '22'
Expect-Failure { Invoke-RemoteFirewall '192.168.0.201' $plan } '요청과 다릅니다'
$state.Rules[0].LocalPort = 'Any'
$state.Rules[0].RemoteAddress = @('Any')
Expect-Failure { Invoke-RemoteFirewall '192.168.0.201' $plan } '요청과 다릅니다'
Reset-State; $state.QueryError=$true
Expect-Failure { Invoke-RemoteFirewall '192.168.0.201' $plan } 'query failure'
Assert-Test ($state.Creates -eq 0 -and $state.ShellWrites -eq 0) 'Query failure must not create.'
Reset-State; $state.TargetError=$true
Expect-Failure { Invoke-RemoteFirewall '192.168.0.201' $plan } 'Target mismatch'
Assert-Test ($state.Creates -eq 0) 'Wrong host changed.'
Reset-State
Invoke-RemoteFirewall '192.168.0.201' (Read-FirewallOptions @('-ip',201,'-Only',100)).Plan
Assert-Test ($state.Creates -eq 1 -and $state.Rules[0].Name -eq 'main') 'Empty groups created.'

# 배포는 SSH/SCP 대신 모의 응답을 사용한다. 전송 본문도 실행하지 않고 구문/해시만 확인한다.
function Get-FirewallLocalAddresses { '192.168.0.100' }
function Invoke-FirewallNative {
    param($Program,$Arguments)
    $script:calls.Add([pscustomobject]@{Program=$Program;Arguments=$Arguments})
    if ($Program -eq 'scp.exe') {
        $payload = [IO.File]::ReadAllText($Arguments[-2]); Assert-Syntax $payload
        Assert-Test ($payload -match 'Invoke-RemoteFirewall -ExpectedIp') 'Wrong payload.'
        $script:payloadHash = (Get-FileHash -LiteralPath $Arguments[-2] -Algorithm SHA256).Hash
        return [pscustomobject]@{Code=$(if($script:mode -eq 'copyfail'){1}else{0});Lines=@()}
    }
    $ip = $Arguments[-2].Split('@')[-1]
    $command = $Arguments[-1]
    Assert-Test ($command.Length -lt 8000) 'CMD command too long.'
    $decoded = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String(($command -split ' ')[-1]))
    Assert-Syntax $decoded
    $isProbe = $decoded -match 'FIREWALL_READY:'
    if ($isProbe) {
        if ($script:mode -eq 'probethrow') { throw 'Mock SSH invocation failure' }
        if ($script:mode -eq 'offline' -and $ip -eq '192.168.0.202') { return [pscustomobject]@{Code=255;Lines=@('Connection refused')} }
        return [pscustomobject]@{Code=0;Lines=@("FIREWALL_READY:$ip")}
    }
    Assert-Test ($decoded.Contains($script:payloadHash)) 'Payload hash missing.'
    Assert-Test ($decoded -match 'Remove-Item -LiteralPath') 'Remote cleanup missing.'
    if ($script:mode -eq 'applyfail') { return [pscustomobject]@{Code=1;Lines=@("FIREWALL_OK:$ip")} }
    if ($script:mode -eq 'nomarker') { return [pscustomobject]@{Code=0;Lines=@()} }
    [pscustomobject]@{Code=0;Lines=@("FIREWALL_OK:$ip")}
}
$temporaryKey = Join-Path ([IO.Path]::GetTempPath()) ('fw-test-key-' + [guid]::NewGuid().ToString('N'))
[IO.File]::WriteAllText($temporaryKey, 'fixture; never used by SSH')
try {
    foreach ($script:mode in @('success','offline','probethrow','copyfail','applyfail','nomarker')) {
        $script:calls = [Collections.Generic.List[object]]::new()
        $opt = Read-FirewallOptions @('-ip',201,202,'-IdentityFile',$temporaryKey)
        if ($mode -eq 'success') {
            Invoke-FirewallDeployment $opt $root
            Assert-Test ($calls.Count -eq 6 -and $calls[0].Program -eq 'ssh.exe' -and $calls[1].Program -eq 'ssh.exe') 'Preflight order.'
        } else {
            Expect-Failure { Invoke-FirewallDeployment $opt $root } '192.168.0.20[12]'
            $copies = @($calls | Where-Object {$_.Program -eq 'scp.exe'}).Count
            Assert-Test ($copies -eq $(if($mode -in @('offline','probethrow')){0}else{1})) 'Failure did not stop writes.'
        }
    }
    $script:calls.Clear()
    Invoke-FirewallDeployment (Read-FirewallOptions @('-ip',201,'-Preview')) $root
    Assert-Test ($calls.Count -eq 0) 'Preview connected.'
    Expect-Failure { Invoke-FirewallDeployment (Read-FirewallOptions @('-ip',100)) $root } '현재 PC'
    Assert-Test ($calls.Count -eq 0) 'Local PC was contacted.'
    # 실제 스크립트 진입점의 공백 인수 전달도 실행하되 Preview로 변경을 막는다.
    & (Join-Path $root 'firewall.ps1') -ip 201 202 -Only 100 201 -rm 201 -Preview
} finally { Remove-Item -LiteralPath $temporaryKey -Force }
Write-Output "PASS: $script:checks assertions; no real network/firewall/registry/service changes."

