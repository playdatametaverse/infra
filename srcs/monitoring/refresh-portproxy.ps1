#Requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('201','202','203','204','205','206')][string]$Node)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Set-StrictMode -Version Latest
$statusPath = Join-Path $PSScriptRoot 'last-run.json'
try {
    # Runtime copy of the existing, tested portproxy implementation.
    . (Join-Path $PSScriptRoot 'portproxy.ps1') -Node $Node
    $configPath = Join-Path $PSScriptRoot 'ports.json'
    $selection = Read-ProxyConfig $configPath $Node
    Assert-ProxyHost $selection.Node
    $running = Invoke-ProxyNative wsl.exe @('--list', '--running', '--quiet')
    if ($selection.Node.distribution -notin @($running -split '\r?\n' | ForEach-Object { $_.Trim() })) {
        $result = @{status='skipped-wsl-stopped'; node=$Node; utc=[DateTime]::UtcNow.ToString('o')}
    } else {
        $rows = @(Invoke-PortProxy 'Apply' $configPath $Node)
        if (@($rows | Where-Object { -not $_.BackendTcpReachable }).Count) {
            throw 'Portproxy saved, but the WSL service TCP port is not reachable.'
        }
        $result = @{status='ok'; node=$Node; utc=[DateTime]::UtcNow.ToString('o'); rules=$rows}
    }
    $result | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $statusPath -Encoding UTF8
    exit 0
} catch {
    @{status='error'; node=$Node; utc=[DateTime]::UtcNow.ToString('o'); error=$_.Exception.Message} |
        ConvertTo-Json | Set-Content -LiteralPath $statusPath -Encoding UTF8
    Write-Error -ErrorAction Continue $_
    exit 1
}
