#Requires -Version 5.1
# 임시 키만 만들며 실제 원격 PC에는 접속하지 않는다.
$ErrorActionPreference = 'Stop'
$originalAppData = $env:LOCALAPPDATA
$testRoot = Join-Path $PSScriptRoot ('.key-test-' + [guid]::NewGuid().ToString('N'))
try {
    $env:LOCALAPPDATA = $testRoot
    . (Join-Path $PSScriptRoot 'ssh-key.ps1')
    $key = Initialize-WslDeploymentKey
    $hash = (Get-FileHash -LiteralPath $key).Hash
    $sameKey = Initialize-WslDeploymentKey
    if ($sameKey -ne $key -or (Get-FileHash -LiteralPath $key).Hash -ne $hash) { throw '기존 키를 변경했습니다.' }
    & ssh-keygen.exe -l -f "$key.pub" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw '생성한 공개키 검증 실패' }
    # SSH는 테스트 함수로 대체하여 이미 인증되는 PC가 등록 없이 건너뛰는지 확인한다.
    function ssh.exe { $global:LASTEXITCODE = 0; 'WSL_KEY_OK' }
    Register-WslDeploymentKey -Ip 192.168.0.201 -Key $key -Options @()
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'ssh-key.ps1'), [ref]$tokens, [ref]$errors)
    $remote = $ast.FindAll({param($n) $n -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $n.Value.Contains('__PUBLIC_KEY__')}, $true)[0].Value
    $public = [IO.File]::ReadAllText("$key.pub").Trim()
    $remote = $remote.Replace('__PUBLIC_KEY__', [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($public)))
    $start = $remote.IndexOf('    $public =')
    $end = $remote.IndexOf("} catch", $start)
    $registration = [scriptblock]::Create($remote.Substring($start, $end - $start))
    $path = Join-Path $testRoot 'authorized_keys'
    $owner = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $old = "# preserve this entry`r`n"
    [IO.File]::WriteAllText($path, $old)
    & $registration | Out-Null
    $first = [IO.File]::ReadAllText($path)
    & $registration | Out-Null
    if ([IO.File]::ReadAllText($path) -cne $first -or -not $first.StartsWith($old)) { throw '중복 방지/기존 내용 보존 실패' }
    if (@(Get-ChildItem $testRoot -Filter 'authorized_keys.backup-*').Count -ne 1) { throw '기존 파일 백업 실패' }
    Write-Output 'PASS: key generation/reuse, registered-host skip, existing keys preserved, duplicate prevention, backup'
} finally {
    $env:LOCALAPPDATA = $originalAppData
    # 삭제 범위는 이번에 만든 작업 폴더 아래의 고유 테스트 폴더로 제한한다.
    $resolvedRoot = [IO.Path]::GetFullPath($testRoot)
    $allowedRoot = [IO.Path]::GetFullPath($PSScriptRoot).TrimEnd('\') + '\.key-test-'
    if (-not $resolvedRoot.StartsWith($allowedRoot, [StringComparison]::OrdinalIgnoreCase)) { throw '테스트 정리 경로 확인 실패' }
    if (Test-Path -LiteralPath $resolvedRoot) { Remove-Item -LiteralPath $resolvedRoot -Recurse -Force }
}
