#Requires -Version 5.1
# 실제 계정/서버를 사용하지 않고 임시 자격 증명으로 인증 도우미를 검증한다.
$ErrorActionPreference = 'Stop'
$testRoot = Join-Path $PSScriptRoot ('.auth-test-' + [guid]::NewGuid().ToString('N'))
$credentialFolder = Join-Path $testRoot 'WslDeploy'
$oldTarget = $env:WSL_DEPLOY_HOST
$oldEncoding = [Console]::OutputEncoding
$oldLocalAppData = $env:LOCALAPPDATA
try {
    New-Item -ItemType Directory -Path $credentialFolder -Force | Out-Null
    $source = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'ssh-askpass.cs'))
    # 테스트 빌드에서만 저장 위치를 격리한다. 실제 저장 비밀번호에는 접근하지 않는다.
    $source = $source.Replace('Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData)',
        '@"' + $testRoot.Replace('"', '""') + '"')
    $sourcePath = Join-Path $testRoot 'test-helper.cs'
    $helper = Join-Path $testRoot 'test-helper.exe'
    [IO.File]::WriteAllText($sourcePath, $source, [Text.UTF8Encoding]::new($true))
    & "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:exe /reference:System.Security.dll "/out:$helper" $sourcePath
    if ($LASTEXITCODE -ne 0) { throw '테스트 도우미 컴파일 실패' }
    Add-Type -AssemblyName System.Security
    $fixture = 'test-only-' + [guid]::NewGuid().ToString('N') + '! $ & 한글'
    $encrypted = [Security.Cryptography.ProtectedData]::Protect([Text.Encoding]::UTF8.GetBytes($fixture),
        [Text.Encoding]::UTF8.GetBytes('WslDeploy/playdata/v1'), [Security.Cryptography.DataProtectionScope]::CurrentUser)
    [IO.File]::WriteAllBytes((Join-Path $credentialFolder 'playdata.dpapi'), $encrypted)
    $env:WSL_DEPLOY_HOST = '192.168.0.201'
    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
    $result = & $helper "playdata@192.168.0.201's password: "
    if ($LASTEXITCODE -ne 0 -or $result -cne $fixture) { throw '암호화/복호화 또는 문자 인코딩 검증 실패' }
    $result = $null
    foreach ($prompt in @("playdata@192.168.0.202's password: ", "other@192.168.0.201's password: ",
        'Are you sure you want to continue connecting (yes/no)?', 'Enter passphrase for key:')) {
        $result = @(& $helper $prompt)
        if ($LASTEXITCODE -eq 0 -or $result.Count) { throw '허용하지 않은 질문에 응답했습니다.' }
    }
    . (Join-Path $PSScriptRoot 'ssh-password.ps1')
    $beforeAskpass = $env:SSH_ASKPASS
    $beforeRequire = $env:SSH_ASKPASS_REQUIRE
    Copy-Item -LiteralPath $helper -Destination (Join-Path $credentialFolder 'ssh-askpass.exe')
    $env:LOCALAPPDATA = $testRoot
    function Test-NativeChild {
        param([string]$Unused)
        if ($env:WSL_DEPLOY_HOST -ne '192.168.0.202' -or $env:SSH_ASKPASS_REQUIRE -ne 'force') { throw '자식 환경 설정 실패' }
        throw 'simulated-child-failure'
    }
    try { Invoke-WslSshProgram -Program Test-NativeChild -Arguments @('unused') -TargetIp 192.168.0.202 -UseSavedPassword }
    catch { if ($_.Exception.Message -ne 'simulated-child-failure') { throw } }
    if ([string]$env:SSH_ASKPASS -ne [string]$beforeAskpass -or [string]$env:SSH_ASKPASS_REQUIRE -ne [string]$beforeRequire) { throw '환경변수 복원 실패' }
    Write-Output 'PASS: DPAPI roundtrip, Unicode, prompt restrictions, environment restoration'
} finally {
    $env:WSL_DEPLOY_HOST = $oldTarget
    $env:LOCALAPPDATA = $oldLocalAppData
    [Console]::OutputEncoding = $oldEncoding
    $fixture = $null
    # 이번 테스트가 만든 정확한 파일만 삭제하며 재귀 삭제는 사용하지 않는다.
    foreach ($relative in @('WslDeploy\playdata.dpapi', 'WslDeploy\ssh-askpass.exe', 'test-helper.cs', 'test-helper.exe')) {
        $path = Join-Path $testRoot $relative
        if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
    }
    if (Test-Path -LiteralPath $credentialFolder) { Remove-Item -LiteralPath $credentialFolder }
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -LiteralPath $testRoot }
}
