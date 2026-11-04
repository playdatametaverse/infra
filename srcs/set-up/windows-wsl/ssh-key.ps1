#Requires -Version 5.1
function Invoke-WslNativeCommand {
    param([string]$Program, [string[]]$Arguments, [string]$InputText, [switch]$SendInput)
    Get-Command $Program -ErrorAction Stop | Out-Null
    $markers = [Collections.Generic.List[string]]::new()
    $tail = [Collections.Generic.Queue[string]]::new()
    $receive = {
        $line = [string]$_
        if (Get-Command Write-DeployTrace -ErrorAction SilentlyContinue) { Write-DeployTrace $line }
        else { Write-Host $line }
        # 진행 출력 전체를 쌓지 않고 결과 표시와 마지막 진단 20줄만 보관한다.
        if ($_ -isnot [Management.Automation.ErrorRecord] -and
            ($line -like 'WSL_RESULT:*' -or $line.Trim() -eq 'WSL_KEY_OK')) { $markers.Add($line.Trim()) }
        $tail.Enqueue($line)
        if ($tail.Count -gt 20) { [void]$tail.Dequeue() }
    }
    $previousPreference = $ErrorActionPreference
    try {
        # PS 5.1의 native stderr를 즉시 표시하되 실패 여부는 종료 코드로 판단한다.
        $ErrorActionPreference = 'Continue'
        $PSNativeCommandUseErrorActionPreference = $false
        if ($SendInput) { $InputText | & $Program @Arguments 2>&1 | ForEach-Object $receive }
        else { & $Program @Arguments 2>&1 | ForEach-Object $receive }
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $previousPreference }
    [pscustomobject]@{ ExitCode = $code; Markers = $markers.ToArray(); Tail = $tail.ToArray() }
}

function Initialize-WslDeploymentKey {
    $folder = Join-Path $env:LOCALAPPDATA 'WslDeploy\keys'
    $key = Join-Path $folder 'id_ed25519'
    $createdFolder = -not (Test-Path -LiteralPath $folder)
    if ($createdFolder) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    if ((Get-Item -LiteralPath $folder).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw '키 폴더가 링크입니다.' }
    # 무인 배포용 개인키는 암호 문구 없이 만들되 현재 사용자와 SYSTEM만 접근하도록 한다.
    $acl = New-Object Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true, $false)
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl.SetOwner($sid)
    foreach ($identity in @($sid, [Security.Principal.SecurityIdentifier]::new('S-1-5-18'))) {
        $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($identity, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'))
    }
    if ($createdFolder) { Set-Acl -LiteralPath $folder -AclObject $acl }
    else {
        # 기존 전용 폴더의 권한은 반복 변경하지 않고 제한 상태만 확인한다.
        $existingAcl = Get-Acl -LiteralPath $folder
        if ($existingAcl.GetOwner([Security.Principal.SecurityIdentifier]).Value -ne $sid.Value) { throw '기존 키 폴더 소유자가 현재 사용자와 다릅니다.' }
        foreach ($rule in $existingAcl.GetAccessRules($true, $true, [Security.Principal.SecurityIdentifier])) {
            if ($rule.AccessControlType -eq 'Allow' -and $rule.IdentityReference.Value -notin @($sid.Value, 'S-1-5-18')) {
                throw '기존 키 폴더에 다른 사용자의 접근 권한이 있습니다. 자동 변경하지 않습니다.'
            }
        }
    }
    foreach ($path in @($key, "$key.pub")) {
        if ((Test-Path -LiteralPath $path) -and ((Get-Item -LiteralPath $path).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw '키 파일이 링크입니다.' }
    }
    if (-not (Test-Path -LiteralPath $key)) {
        if (Test-Path -LiteralPath "$key.pub") { throw '공개키만 남아 있습니다. 기존 파일을 자동 교체하지 않습니다.' }
        $info = New-Object Diagnostics.ProcessStartInfo
        $info.FileName = (Get-Command ssh-keygen.exe -ErrorAction Stop).Source
        # 빈 암호 문구 전달은 PS 5.1/7의 인수 처리 차이를 피하기 위해 직접 구성한다.
        $info.Arguments = '-q -t ed25519 -N "" -C "wsl-deploy" -f "' + $key + '"'
        $info.UseShellExecute = $false
        $info.CreateNoWindow = $true
        $process = [Diagnostics.Process]::Start($info)
        try { $process.WaitForExit(); if ($process.ExitCode -ne 0) { throw 'SSH 키 생성 실패.' } }
        finally { $process.Dispose() }
        Write-Host '전용 SSH 키 생성 완료. 개인키는 원격 PC로 보내지 않습니다.'
    }
    if (-not (Test-Path -LiteralPath "$key.pub" -PathType Leaf)) { throw '전용 공개키 파일이 없습니다.' }
    return $key
}

function Register-WslDeploymentKey {
    param([string]$Ip, [string]$Key, [string[]]$Options)
    $destination = 'playdata@' + $Ip
    # 이미 등록된 키는 네트워크 인증 확인만 하고 재등록하지 않는다.
    Write-Host "[$Ip] SSH 키 인증 확인 중"
    $probe = Invoke-WslNativeCommand -Program ssh.exe -Arguments (@($Options) + @($destination, 'echo WSL_KEY_OK'))
    if ($probe.ExitCode -eq 0 -and 'WSL_KEY_OK' -in $probe.Markers) {
        Write-Host "[$Ip] SKIP: SSH 키 인증이 이미 준비되어 있습니다."
        return
    }
    Write-Host "[$Ip] 키 인증 확인 실패 (종료 코드 $($probe.ExitCode)). 위 SSH 오류를 확인하세요. 최초 공개키 등록을 시도합니다."
    $public = [IO.File]::ReadAllText("$Key.pub").Trim()
    if ($public -notmatch '^ssh-ed25519 [A-Za-z0-9+/]+={0,3}( [^\r\n]*)?$') { throw '전용 공개키 형식이 올바르지 않습니다.' }
    $publicBase64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($public))
    # 아래 코드는 공개키와 대상 IP만 포함한다. 비밀번호/개인키는 포함하지 않는다.
    $remote = @'
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
try {
    $expectedIp = '__TARGET_IP__'
    if ($expectedIp -notin @(Get-NetIPAddress -AddressFamily IPv4 | Select-Object -ExpandProperty IPAddress)) { throw 'Target IP mismatch.' }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    if ($identity.Name.Split('\')[-1] -ine 'playdata') { throw 'Unexpected remote user.' }
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Administrator SSH session required for key registration.' }
    $service = Get-CimInstance Win32_Service -Filter "Name='sshd'"
    if ($service.PathName -match '(?i)\s-f\s') { throw 'Custom sshd config path detected. Review before registration.' }
    if ($service.PathName -match '^"([^"]+\.exe)"') { $sshd = $Matches[1] }
    elseif ($service.PathName -match '^(\S+\.exe)') { $sshd = $Matches[1] }
    else { throw 'Cannot resolve sshd executable.' }
    $connection = $env:SSH_CONNECTION -split ' '
    if ($connection.Count -ne 4) { throw 'Missing SSH connection information.' }
    $config = @(& $sshd -T -C "user=playdata,host=$($connection[0]),addr=$($connection[0]),laddr=$($connection[2]),lport=$($connection[3])")
    if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect effective sshd configuration.' }
    if ('pubkeyauthentication yes' -notin $config) { throw 'Public key authentication is disabled. sshd configuration was not changed.' }
    $keySetting = @($config | Where-Object { $_ -like 'authorizedkeysfile *' })
    if ($keySetting.Count -ne 1) { throw 'Ambiguous authorized key setting.' }
    $shared = Join-Path $env:ProgramData 'ssh\administrators_authorized_keys'
    $personal = Join-Path $env:USERPROFILE '.ssh\authorized_keys'
    $configured = $keySetting[0].Substring('authorizedkeysfile '.Length).Trim().Replace('__PROGRAMDATA__', $env:ProgramData).Replace('/', '\')
    if ($configured -ieq $shared) { $path = $shared; $owner = [Security.Principal.SecurityIdentifier]::new('S-1-5-32-544') }
    elseif ($configured -ieq '.ssh\authorized_keys' -or $configured -ieq $personal) { $path = $personal; $owner = $identity.User }
    else { throw 'Nonstandard authorizedkeysfile; review required before writing.' }
    $parent = Split-Path $path -Parent
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }
    foreach ($item in @($parent, $path)) {
        if ((Test-Path -LiteralPath $item) -and ((Get-Item -LiteralPath $item).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Refusing linked authorized key path.' }
    }
    $public = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('__PUBLIC_KEY__'))
    $parts = $public.Split(' ')
    $pattern = '(?:^|\s)' + [regex]::Escape($parts[0] + ' ' + $parts[1]) + '(?:\s|$)'
    $old = if (Test-Path -LiteralPath $path) { [IO.File]::ReadAllText($path) } else { '' }
    $alreadyPresent = @($old -split '\r?\n' | Where-Object { $_ -notmatch '^\s*#' -and $_ -match $pattern }).Count -gt 0
    if ($alreadyPresent) { Write-Output 'WSL_KEY_ALREADY_PRESENT'; return }
    # 기존 키와 ACL은 백업 후 보존/정리한다. 공유 관리자 키 등록은 사용자 승인을 받았다.
    if (Test-Path -LiteralPath $path) { Copy-Item -LiteralPath $path -Destination ($path + '.backup-' + [guid]::NewGuid().ToString('N')) }
    if (-not (Test-Path -LiteralPath $path)) { [IO.File]::WriteAllText($path, '', [Text.UTF8Encoding]::new($false)) }
    $acl = New-Object Security.AccessControl.FileSecurity
    $acl.SetOwner($owner)
    $acl.SetAccessRuleProtection($true, $false)
    foreach ($sid in @($owner, [Security.Principal.SecurityIdentifier]::new('S-1-5-18'))) {
        $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($sid, 'FullControl', 'Allow'))
    }
    Set-Acl -LiteralPath $path -AclObject $acl
    if (-not $alreadyPresent) {
        $separator = if ($old.Length -gt 0 -and -not $old.EndsWith("`n")) { "`r`n" } else { '' }
        [IO.File]::AppendAllText($path, $separator + $public + "`r`n", [Text.UTF8Encoding]::new($false))
    }
    Write-Output 'WSL_KEY_REGISTERED'
} catch { Write-Output ('KEY_ERROR: ' + $_.Exception.Message); exit 1 }
'@
    $remote = $remote.Replace('__TARGET_IP__', $Ip).Replace('__PUBLIC_KEY__', $publicBase64)
    # CMD의 명령줄 길이 제한을 피하도록 등록 본문은 파일로 전송한다.
    $registrationName = 'wsl-register-key-' + [guid]::NewGuid().ToString('N') + '.ps1'
    $localRegistration = Join-Path ([IO.Path]::GetTempPath()) $registrationName
    [IO.File]::WriteAllText($localRegistration, $remote, [Text.UTF8Encoding]::new($true))
    $registrationHash = (Get-FileHash -LiteralPath $localRegistration -Algorithm SHA256).Hash
    $launch = @"
`$ErrorActionPreference = 'Stop'
`$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding(`$false)
try {
    `$path = Join-Path `$env:USERPROFILE '$registrationName'
    if ((Get-FileHash -LiteralPath `$path -Algorithm SHA256).Hash -ne '$registrationHash') { throw 'Registration script hash mismatch.' }
    & `$path
} catch { Write-Output ('KEY_ERROR: ' + `$_.Exception.Message); exit 1 }
"@
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($launch))
    $launchCommand = "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -OutputFormat Text -EncodedCommand $encoded"
    if ($launchCommand.Length -ge 8000) { throw '공개키 등록 실행 명령이 너무 깁니다.' }
    Write-Host "[$Ip] 최초 공개키 등록: 파일 전송과 실행에서 비밀번호를 각각 한 번 입력하세요."
    # 기본 Windows SSH가 터미널에서 직접 암호를 입력받는다. 차단된 도우미는 사용하지 않는다.
    $previousAskpass = [Environment]::GetEnvironmentVariable('SSH_ASKPASS_REQUIRE', 'Process')
    $previousEncoding = [Console]::OutputEncoding
    try {
        $env:SSH_ASKPASS_REQUIRE = 'never'
        $registerOptions = @('-o', 'StrictHostKeyChecking=yes', '-o', 'ConnectTimeout=10',
            '-o', 'BatchMode=no', '-o', 'PreferredAuthentications=password', '-o', 'PubkeyAuthentication=no', '-o', 'NumberOfPasswordPrompts=1')
        Write-Host "[$Ip] 공개키 등록 파일 전송 중"
        $transfer = Invoke-WslNativeCommand -Program scp.exe -Arguments ($registerOptions + @($localRegistration, "${destination}:$registrationName"))
        if ($transfer.ExitCode -ne 0) { throw "공개키 등록 파일 전송 실패 (종료 코드 $($transfer.ExitCode)): $($transfer.Tail -join ' | ')" }
        Write-Host "[$Ip] 공개키 등록 파일 전송 완료"
        [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
        Write-Host "[$Ip] 원격 공개키 등록 실행 중"
        $registration = Invoke-WslNativeCommand -Program ssh.exe -Arguments ($registerOptions + @($destination, $launchCommand))
        if ($registration.ExitCode -ne 0) { throw "원격 공개키 등록 실패 (종료 코드 $($registration.ExitCode)): $($registration.Tail -join ' | ')" }
        Write-Host "[$Ip] 원격 공개키 등록 실행 완료"
    } finally {
        [Environment]::SetEnvironmentVariable('SSH_ASKPASS_REQUIRE', $previousAskpass, 'Process')
        [Console]::OutputEncoding = $previousEncoding
        # 이번 실행에서 만든 로컬 임시 파일만 정리한다. 원격 전송본은 확인용으로 남긴다.
        if (Test-Path -LiteralPath $localRegistration) { Remove-Item -LiteralPath $localRegistration }
    }
    Write-Host "[$Ip] 등록 후 SSH 키 인증 확인 중"
    $probe = Invoke-WslNativeCommand -Program ssh.exe -Arguments (@($Options) + @($destination, 'echo WSL_KEY_OK'))
    if ($probe.ExitCode -ne 0 -or 'WSL_KEY_OK' -notin $probe.Markers) {
        throw "등록 후 키 인증 확인 실패 (종료 코드 $($probe.ExitCode)): $($probe.Tail -join ' | ')"
    }
    Write-Host "[$Ip] SSH 키 인증 확인 완료."
}
