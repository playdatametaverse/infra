#Requires -Version 5.1
[CmdletBinding()]
param([switch]$ResetPassword)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$directory = Join-Path $env:LOCALAPPDATA 'WslDeploy'
$helper = Join-Path $directory 'ssh-askpass.exe'
$credential = Join-Path $directory 'playdata.dpapi'
# 두 항목이 모두 준비되었으면 권한 변경이나 재컴파일도 하지 않는다.
if (-not $ResetPassword -and (Test-Path -LiteralPath $helper -PathType Leaf) -and
    (Test-Path -LiteralPath $credential -PathType Leaf)) {
    Write-Host 'SKIP: 저장 비밀번호와 인증 도우미가 이미 있습니다.'
    return
}
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $helper) -and -not (Test-Path -LiteralPath $compiler)) { throw '.NET Framework C# 컴파일러를 찾지 못했습니다.' }
if (Test-Path -LiteralPath $directory) {
    if ((Get-Item -LiteralPath $directory).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw '저장 폴더가 링크입니다. 중단합니다.' }
} else { New-Item -ItemType Directory -Path $directory | Out-Null }
# 암호화 파일과 인증 도우미는 현재 사용자와 SYSTEM만 접근하도록 한다.
$acl = New-Object Security.AccessControl.DirectorySecurity
$acl.SetAccessRuleProtection($true, $false)
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
$acl.SetOwner($sid)
foreach ($identity in @($sid, [Security.Principal.SecurityIdentifier]::new('S-1-5-18'))) {
    $rule = [Security.AccessControl.FileSystemAccessRule]::new($identity, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
    $acl.AddAccessRule($rule)
}
Set-Acl -LiteralPath $directory -AclObject $acl
$helper = Join-Path $directory 'ssh-askpass.exe'
$credential = Join-Path $directory 'playdata.dpapi'
foreach ($file in @($helper, $credential)) {
    if ((Test-Path -LiteralPath $file) -and ((Get-Item -LiteralPath $file).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw '저장 파일이 링크입니다. 중단합니다.'
    }
}
if (-not (Test-Path -LiteralPath $helper -PathType Leaf)) {
    & $compiler /nologo /target:exe /reference:System.Security.dll "/out:$helper" (Join-Path $PSScriptRoot 'ssh-askpass.cs')
    if ($LASTEXITCODE -ne 0) { throw 'SSH 인증 도우미 빌드에 실패했습니다.' }
} else { Write-Host 'SKIP: 인증 도우미가 이미 있습니다.' }
if (-not $ResetPassword -and (Test-Path -LiteralPath $credential -PathType Leaf)) {
    Write-Host 'SKIP: 기존 암호화 비밀번호를 유지합니다.'
    return
}
$secret = Read-Host 'playdata 공통 SSH 비밀번호 (현재 PC 사용자로 암호화 저장)' -AsSecureString
if ($secret.Length -eq 0) { throw '빈 비밀번호는 저장하지 않습니다.' }
$ptr = [IntPtr]::Zero
$bytes = $null
try {
    Add-Type -AssemblyName System.Security
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
    $bytes = [Text.Encoding]::UTF8.GetBytes([Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr))
    $context = [Text.Encoding]::UTF8.GetBytes('WslDeploy/playdata/v1')
    $cipher = [Security.Cryptography.ProtectedData]::Protect($bytes, $context, [Security.Cryptography.DataProtectionScope]::CurrentUser)
    [IO.File]::WriteAllBytes($credential, $cipher)
} finally {
    if ($bytes) { [Array]::Clear($bytes, 0, $bytes.Length) }
    if ($ptr -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
    $secret.Dispose()
}
Write-Host "암호화 저장 완료: $credential"
Write-Host '이 PC의 현재 Windows 사용자로 실행하는 배포에서 자동 사용합니다. SSH 키를 지정하면 키 인증을 우선합니다.'
