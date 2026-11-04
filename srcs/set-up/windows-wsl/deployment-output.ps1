# 로그에는 출력한 진단과 결과만 기록한다. 비밀번호 입력은 기록하지 않는다.
$script:DeployLogPath = $null
function Write-DeployTrace {
    param([string]$Message)
    Write-Host $Message
    if ($script:DeployLogPath) {
        [IO.File]::AppendAllText($script:DeployLogPath, $Message + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
    }
}

function Wait-WslReboot {
    param([string]$Ip, [string[]]$Options, [string]$PreviousBootTime, [int]$TimeoutSeconds)
    if ($TimeoutSeconds -eq 0) { return $false }
    if ([string]::IsNullOrWhiteSpace($PreviousBootTime)) { throw '재부팅 전 부팅 시각을 받지 못했습니다. 자동 재개를 중단합니다.' }
    # SSH 재접속만으로 재부팅을 판단하지 않고 실제 부팅 시각 변경을 확인한다.
    $probe = @'
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
if ('__IP__' -notin @(Get-NetIPAddress -AddressFamily IPv4 | Select-Object -ExpandProperty IPAddress)) { exit 1 }
Write-Output ('WSL_BOOT:' + (Get-CimInstance Win32_OperatingSystem).LastBootUpTime.ToUniversalTime().ToString('o'))
'@
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($probe.Replace('__IP__', $Ip)))
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $nextNotice = (Get-Date).AddSeconds(60)
    Write-DeployTrace "[$Ip] 원격 PC를 수동 재부팅하세요. 내 PC의 이 창을 유지하면 재접속 후 설치를 이어갑니다. 최대 $TimeoutSeconds 초 대기합니다."
    while ((Get-Date) -lt $deadline) {
        $previousPreference = $ErrorActionPreference
        try {
            # 재부팅 중 접속 실패는 예상된 상태다. 원격에 재부팅 명령을 보내지 않는다.
            $ErrorActionPreference = 'Continue'
            $PSNativeCommandUseErrorActionPreference = $false
            $lines = @(& ssh.exe @Options "playdata@$Ip" "powershell.exe -NoProfile -NonInteractive -OutputFormat Text -EncodedCommand $encoded" 2>$null)
            $sshExit = $LASTEXITCODE
        } finally { $ErrorActionPreference = $previousPreference }
        $bootLine = @($lines | Where-Object { $_ -like 'WSL_BOOT:*' })
        if ($sshExit -eq 0 -and $bootLine.Count) {
            $currentBoot = $bootLine[-1].Substring('WSL_BOOT:'.Length).Trim()
            $parsed = [datetime]::MinValue
            if ([datetime]::TryParse($currentBoot, [ref]$parsed) -and $currentBoot -ne $PreviousBootTime) {
                Write-DeployTrace "[$Ip] 재부팅 확인. 설치를 이어갑니다."
                return $true
            }
        }
        if ((Get-Date) -ge $nextNotice) {
            Write-DeployTrace "[$Ip] 아직 새 부팅을 확인하지 못했습니다. 계속 기다립니다."
            $nextNotice = (Get-Date).AddSeconds(60)
        }
        $remaining = [int][Math]::Ceiling(($deadline - (Get-Date)).TotalSeconds)
        if ($remaining -gt 0) { Start-Sleep -Seconds ([Math]::Min(10, $remaining)) }
    }
    Write-DeployTrace "[$Ip] 재부팅 대기 시간이 끝났습니다. 이 PC는 설치 미완료 상태입니다."
    return $false
}
