#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

# 함수만 읽고 WSL/Windows 기능 조회를 대체한다. 실제 설치와 업데이트는 하지 않는다.
$tokens = $null
$errors = $null
$tree = [Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'install-wsl.ps1'), [ref]$tokens, [ref]$errors)
Assert-True ($errors.Count -eq 0) 'Installer syntax error.'
foreach ($function in $tree.FindAll({ param($node)
    $node -is [Management.Automation.Language.FunctionDefinitionAst] -and
    $node.Name -in @('Invoke-WslCommand', 'Initialize-WslRuntime')
}, $true)) { . ([scriptblock]::Create($function.Extent.Text)) }

$script:wsl = 'Invoke-TestRuntimeWsl'
$modern = '--install --no-distribution --no-launch --update --web-download --manage --set-default-user'
$old = '--install --update --web-download'
function New-State {
    param([string]$HelpText, [int]$VersionExit = 0, [string]$Platform = 'Enabled')
    return [pscustomobject]@{ HelpText = $HelpText; VersionExit = $VersionExit; Platform = $Platform }
}
function Reset-Scenario {
    param([object[]]$States, [int[]]$ExitCodes = @(0), [switch]$Pending)
    $script:States = $States
    $script:StateIndex = 0
    $script:ExitCodes = $ExitCodes
    $script:Calls = [Collections.Generic.List[string]]::new()
    $script:Pending = [bool]$Pending
}
function Invoke-TestRuntimeWsl {
    $global:LASTEXITCODE = 0
    if ($args[0] -eq '--help') { return $script:States[$script:StateIndex].HelpText }
    if ($args[0] -eq '--version') { $global:LASTEXITCODE = $script:States[$script:StateIndex].VersionExit; return }
    $script:Calls.Add(($args -join ' '))
    $global:LASTEXITCODE = $script:ExitCodes[[Math]::Min($script:Calls.Count - 1, $script:ExitCodes.Count - 1)]
    $script:StateIndex = [Math]::Min($script:StateIndex + 1, $script:States.Count - 1)
}
function Get-WindowsOptionalFeature {
    param([switch]$Online, [string]$FeatureName)
    return [pscustomobject]@{ State = $script:States[$script:StateIndex].Platform }
}
function Test-RebootPending { return $script:Pending }

# .204에서 확인한 옵션 조합은 설치 옵션 검사 전에 업데이트로 복구해야 한다.
Reset-Scenario @((New-State $old -1), (New-State $modern))
$result = Initialize-WslRuntime -NeedDistribution
Assert-True (-not $result.RebootRequired -and $script:Calls.Count -eq 1 -and $script:Calls[0] -eq '--update --web-download') 'Old WSL was not updated first.'
Assert-True ($result.HelpText.Trim() -eq $modern) 'Capabilities were not refreshed after update.'

Reset-Scenario @((New-State $modern))
$result = Initialize-WslRuntime -NeedDistribution
Assert-True (-not $result.RebootRequired -and $script:Calls.Count -eq 0) 'Ready WSL was changed unnecessarily.'

# 배포판만 설치할 때는 사용하지 않는 --no-distribution 옵션을 필수로 요구하지 않는다.
Reset-Scenario @((New-State ($modern.Replace('--no-distribution', ''))))
$result = Initialize-WslRuntime -NeedDistribution
Assert-True ($script:Calls.Count -eq 0) 'Unused bootstrap flag prevented distro installation.'

# .201처럼 기반이 없는 PC와 재부팅 대기를 구분한다.
Reset-Scenario @((New-State '--install --no-distribution --no-launch --web-download' 1 'Disabled')) @(3010)
$result = Initialize-WslRuntime -NeedDistribution
Assert-True ($result.RebootRequired -and $script:Calls.Count -eq 1 -and $script:Calls[0] -eq '--install --no-distribution --web-download') 'Bootstrap reboot was ignored.'

Reset-Scenario @((New-State $old -1), (New-State $modern)) @(3010)
$result = Initialize-WslRuntime -NeedDistribution
Assert-True ($result.RebootRequired -and $script:Calls.Count -eq 1) 'Update reboot did not stop preparation.'

Reset-Scenario @((New-State $old -1), (New-State $modern)) @(0) -Pending
$result = Initialize-WslRuntime -NeedDistribution
Assert-True ($result.RebootRequired) 'Pending reboot was ignored after exit code 0.'

Reset-Scenario @((New-State $old -1)) @(5)
$failed = $false
try { Initialize-WslRuntime -NeedDistribution | Out-Null } catch { $failed = $true }
Assert-True ($failed -and $script:Calls.Count -eq 1) 'Update failure was ignored or retried.'

Reset-Scenario @((New-State $old -1))
$failed = $false
try { Initialize-WslRuntime -NeedDistribution | Out-Null } catch { $failed = $true }
Assert-True ($failed -and $script:Calls.Count -eq 1) 'Ineffective update was accepted or looped.'

Reset-Scenario @((New-State '--install --update' -1), (New-State $modern))
$result = Initialize-WslRuntime -NeedDistribution
Assert-True ($script:Calls[0] -eq '--update') 'Unsupported --web-download was used.'

# 기존 Ubuntu의 사용자 초기화에 필요한 옵션도 업데이트 후 다시 확인한다.
Reset-Scenario @((New-State ($modern.Replace('--set-default-user', ''))), (New-State $modern))
$result = Initialize-WslRuntime
Assert-True ($script:Calls.Count -eq 1 -and $script:Calls[0] -eq '--update --web-download') 'Existing distro did not get required runtime upgrade.'

Reset-Scenario @((New-State $modern 0 'Disabled'), (New-State $modern))
$result = Initialize-WslRuntime -NeedDistribution
Assert-True (-not $result.RebootRequired -and $script:Calls.Count -eq 1 -and $script:Calls[0] -eq '--install --no-distribution --web-download') 'Disabled platform was not enabled via bootstrap.'

Reset-Scenario @((New-State $old -1 'Disabled'), (New-State $modern 0 'Disabled'), (New-State $modern)) @(0, 0)
$result = Initialize-WslRuntime -NeedDistribution
Assert-True (-not $result.RebootRequired -and ($script:Calls -join '|') -eq '--update --web-download|--install --no-distribution --web-download') 'Update/bootstrap order is wrong.'

Reset-Scenario @((New-State '--install' -1))
$failed = $false
try { Initialize-WslRuntime -NeedDistribution | Out-Null } catch { $failed = $true }
Assert-True ($failed -and $script:Calls.Count -eq 0) 'Unsupported upgrade path was executed.'
Write-Output "PASS: 13 runtime scenarios, PowerShell $($PSVersionTable.PSVersion); no real WSL changes"
