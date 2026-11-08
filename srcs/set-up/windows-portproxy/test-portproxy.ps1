#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'portproxy.ps1')
$script:passed = 0

function Assert-ProxyTest {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
    $script:passed++
}

function Assert-ProxyThrows {
    param([scriptblock]$Action, [string]$Pattern)
    $message = ''
    try { & $Action | Out-Null } catch { $message = $_.Exception.Message }
    Assert-ProxyTest ($message -match $Pattern) "오류 예상 실패: $Pattern / $message"
}

$configPath = Join-Path $PSScriptRoot 'ports.example.json'
$selection = Read-ProxyConfig $configPath '1'
Assert-ProxyTest ($selection.Rules.Count -eq 11) '노드 1의 규칙 수'
foreach ($id in 1..6) {
    $s = Read-ProxyConfig $configPath ([string]$id)
    Assert-ProxyTest ($s.Node.listenAddress -eq "192.168.0.$(200+$id)") '노드/IP 대응'
    Assert-ProxyTest ($s.Rules.Count -eq $(if ($id -le 3) {11} else {1})) '노드별 규칙 분리'
}
Assert-ProxyThrows { Read-ProxyConfig $configPath '99' } '설정에 노드가 없습니다'
Assert-ProxyThrows { Read-ProxyConfig '' '1' } 'ConfigPath'
Assert-ProxyThrows { Assert-ProxyIPv4 '0.0.0.0' } 'IPv4'
Assert-ProxyThrows { Assert-ProxyIPv4 '192.168.0.201;whoami' } 'IPv4'

# 잘못된 설정은 Windows나 WSL을 조회하기 전에 거부한다.
$tempFile = Join-Path ([IO.Path]::GetTempPath()) ("portproxy-test-$([guid]::NewGuid().ToString('N')).json")
try {
    $bad = Get-Content $configPath -Raw | ConvertFrom-Json
    $bad.nodes[0].services += 'ssh'
    $bad | ConvertTo-Json -Depth 6 | Set-Content $tempFile -Encoding UTF8
    Assert-ProxyThrows { Read-ProxyConfig $tempFile '1' } '수신 포트가 중복'
    $bad.nodes[0].services = @('missing')
    $bad | ConvertTo-Json -Depth 6 | Set-Content $tempFile -Encoding UTF8
    Assert-ProxyThrows { Read-ProxyConfig $tempFile '1' } '정의되지 않은 서비스'
    $bad = Get-Content $configPath -Raw | ConvertFrom-Json
    $bad.services[0].listenPort = '27'
    $bad | ConvertTo-Json -Depth 6 | Set-Content $tempFile -Encoding UTF8
    Assert-ProxyThrows { Read-ProxyConfig $tempFile '1' } '정수'
    # 새 노드와 HTTP/HTTPS를 추가해도 실행 코드 수정이나 포트 재계산이 없다.
    $expanded = Get-Content $configPath -Raw | ConvertFrom-Json
    $expanded.services += [pscustomobject]@{name='http';listenPort=80;connectPort=80}
    $expanded.services += [pscustomobject]@{name='https';listenPort=443;connectPort=443}
    $expanded.nodes += [pscustomobject]@{id='extra';listenAddress='192.168.10.9';distribution='Ubuntu-24.04';services=@('ssh','http','https')}
    $expanded | ConvertTo-Json -Depth 6 | Set-Content $tempFile -Encoding UTF8
    $added = Read-ProxyConfig $tempFile 'extra'
    Assert-ProxyTest ($added.Node.listenAddress -eq '192.168.10.9' -and $added.Rules.Count -eq 3) '설정만으로 노드와 서비스 확장'
    Assert-ProxyTest ($added.Rules[1].listenPort -eq 80 -and $added.Rules[2].listenPort -eq 443) '80/443 최종값 유지'
} finally { Remove-Item -LiteralPath $tempFile -ErrorAction SilentlyContinue }

$single = Read-ProxyConfig $configPath '4'
$old = [pscustomobject]@{Type='v4tov4';ListenAddress='192.168.0.204';ListenPort=27;ConnectAddress='172.20.0.2';ConnectPort=22}
$plan = @(Get-ProxyPlan $single '172.20.0.3' @() @())
Assert-ProxyTest ($plan[0].Action -eq 'Add') '신규 규칙'
Assert-ProxyTest ((Get-ProxyPlan $single '172.20.0.2' @($old) @()).Action -eq 'Unchanged') '동일 규칙 재실행'
Assert-ProxyTest ((Get-ProxyPlan $single '172.20.0.3' @($old) @()).Action -eq 'Update') 'WSL IP 갱신'
$old.ConnectPort = 2222
Assert-ProxyTest ((Get-ProxyPlan $single '172.20.0.3' @($old) @()).Action -eq 'Conflict') '다른 목적지 포트 보존'
$old.ConnectPort = 22; $old.ListenAddress = '0.0.0.0'
Assert-ProxyTest ((Get-ProxyPlan $single '172.20.0.3' @($old) @()).Action -eq 'Conflict') '와일드카드 기존 규칙 충돌'
$listener = [pscustomobject]@{ LocalAddress='::'; LocalPort=27 }
Assert-ProxyTest ((Get-ProxyPlan $single '172.20.0.3' @() @($listener)).Action -eq 'Conflict') 'IPv6 전체 주소 수신자 충돌'

# 네이티브 호출을 대체해서 중지된 WSL이 실행되지 않는지 확인한다.
$script:calls = @()
$script:running = ''
function Invoke-ProxyNative {
    param([string]$Program, [string[]]$Arguments)
    $script:calls += ($Arguments -join ' ')
    if ($Arguments[0] -eq '--list') { return $script:running }
    return '[{"prefsrc":"172.20.0.3"}]'
}
Assert-ProxyThrows { Get-ProxyWslAddress $single.Node } '먼저 시작'
Assert-ProxyTest ($script:calls.Count -eq 1 -and $script:calls[0] -eq '--list --running --quiet') '중지된 WSL에 Linux 명령 실행 금지'
$script:running = 'Ubuntu-24.04'
Assert-ProxyTest ((Get-ProxyWslAddress $single.Node) -eq '172.20.0.3') '경로 출발지 주소 선택'

# 적용 경로는 모두 메모리 모형으로 검사한다. 실제 netsh/레지스트리/네트워크는 사용하지 않는다.
$script:rules = @(); $script:writes = 0; $script:listeners = @(); $script:rejectSave = $false
function Assert-ProxyHost { param($Target) }
function Get-ProxyWslAddress { param($Target) '172.20.0.3' }
function Get-ProxyRules { $script:rules }
function Get-ProxyListeners { $script:listeners }
function Test-ProxyBackend { param($Address, $Port) $false }
function Set-ProxyRule {
    param($Plan)
    $script:writes++
    if ($script:rejectSave) { return }
    $script:rules = @($script:rules | Where-Object { -not ($_.ListenAddress -eq $Plan.ListenAddress -and $_.ListenPort -eq $Plan.ListenPort) })
    $script:rules += [pscustomobject]@{ Type='v4tov4'; ListenAddress=$Plan.ListenAddress; ListenPort=$Plan.ListenPort; ConnectAddress=$Plan.ConnectAddress; ConnectPort=$Plan.ConnectPort }
}
$null = Invoke-PortProxy Check $configPath '1'
Assert-ProxyTest ($script:writes -eq 0) 'Check 변경 금지'
$script:listeners = @([pscustomobject]@{LocalAddress='0.0.0.0';LocalPort=9097})
Assert-ProxyThrows { Invoke-PortProxy Apply $configPath '1' } '충돌'
Assert-ProxyTest ($script:writes -eq 0) '모든 규칙 사전검사 후 적용'
$script:listeners = @()
$result = @(Invoke-PortProxy Apply $configPath '1')
Assert-ProxyTest ($script:writes -eq 11 -and $result.Count -eq 11) '11개 규칙 등록'
Assert-ProxyTest ($result[0].RuleVerified -and -not $result[0].BackendTcpReachable) '규칙 등록과 서비스 연결 결과 분리'
$null = Invoke-PortProxy Apply $configPath '1'
Assert-ProxyTest ($script:writes -eq 11) '재실행 무변경'
$script:rules[0].ConnectAddress = '172.20.0.2'
$null = Invoke-PortProxy Apply $configPath '1'
Assert-ProxyTest ($script:writes -eq 12 -and $script:rules[-1].ConnectAddress -eq '172.20.0.3') 'IP가 바뀐 규칙만 갱신'
$script:rejectSave = $true
Assert-ProxyThrows { Invoke-PortProxy Apply $configPath '4' } '저장 검증 실패'
$script:wslQueries = 0
$beforeWrites = $script:writes
function Get-ProxyWslAddress {
    param($Target)
    $script:wslQueries++
    if ($script:wslQueries -eq 1) { '172.20.0.3' } else { '172.20.0.4' }
}
Assert-ProxyThrows { Invoke-PortProxy Apply $configPath '4' } 'WSL IP가 변경'
Assert-ProxyTest ($script:writes -eq $beforeWrites) '실행 중 IP 변경 시 적용 중단'
Write-Output "PASS: $script:passed checks (no server changes)"
