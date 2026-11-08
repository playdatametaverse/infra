[CmdletBinding()]
param(
    [string]$TerraformPath,
    [switch]$PlanOnly
)

$ErrorActionPreference = 'Stop'

if (-not $TerraformPath) {
    $terraformCommand = Get-Command terraform -CommandType Application -ErrorAction SilentlyContinue
    if ($terraformCommand) {
        $TerraformPath = $terraformCommand.Source
    } else {
        $TerraformPath = Join-Path $env:LOCALAPPDATA 'Temp\codex-terraform-1.17.1\terraform.exe'
    }
}
if (-not (Test-Path -LiteralPath $TerraformPath -PathType Leaf)) {
    throw 'Terraform executable not found. Supply -TerraformPath with its full path.'
}
$TerraformPath = (Resolve-Path -LiteralPath $TerraformPath).Path
$stackPath = Join-Path $PSScriptRoot 'stacks\platform'
foreach ($inputName in @('terraform.tfvars', 'backend.local.hcl')) {
    $inputPath = Join-Path $stackPath $inputName
    if (-not (Test-Path -LiteralPath $inputPath -PathType Leaf)) {
        throw "Required file not found: $inputPath"
    }
    if (Select-String -LiteralPath $inputPath -Pattern 'REPLACE' -Quiet) {
        throw "Unresolved REPLACE value in: $inputPath"
    }
}

function Invoke-PlatformTerraform {
    param([string[]]$Arguments)

    & $TerraformPath @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Terraform failed (exit $LASTEXITCODE): $($Arguments -join ' ')"
    }
}

Push-Location -LiteralPath $stackPath
try {
    Invoke-PlatformTerraform -Arguments @('init', '-input=false', '-backend-config=backend.local.hcl')
    Invoke-PlatformTerraform -Arguments @('validate')
    # Separate runs must not overwrite the plan awaiting confirmation.
    $planFile = 'reviewed-{0}.tfplan' -f [guid]::NewGuid().ToString('N')
    Invoke-PlatformTerraform -Arguments @('plan', '-input=false', '-var-file=terraform.tfvars', "-out=$planFile")
    Invoke-PlatformTerraform -Arguments @('show', '-no-color', $planFile)
    Write-Host "Saved plan: $(Join-Path $stackPath $planFile)"

    if ($PlanOnly) {
        Write-Host 'Plan only. No infrastructure changes applied.'
        return
    }

    Write-Host 'Applying this plan creates or changes AWS resources and may incur charges.'
    $answer = Read-Host 'Review the plan above. Type APPLY to apply this exact plan'
    if ($answer -cne 'APPLY') {
        Write-Host 'No infrastructure changes applied.'
        return
    }

    Invoke-PlatformTerraform -Arguments @('apply', '-input=false', $planFile)
    Invoke-PlatformTerraform -Arguments @('output')
} finally {
    Pop-Location
}
