#Requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'

# 관리자 권한이 있어야 Windows 선택 기능을 설치할 수 있다.
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw '관리자 권한으로 PowerShell을 열어 실행하세요.'
}
if (Get-Service -Name sshd -ErrorAction SilentlyContinue) {
    Write-Host 'sshd가 이미 있습니다. 기존 설치를 사용합니다.'
    return
}

$capability = Get-WindowsCapability -Online -Name 'OpenSSH.Server~~~~0.0.1.0'
if ($capability.State -ne 'Installed') {
    try {
        $result = Add-WindowsCapability -Online -Name $capability.Name
    } finally {
        # 설치 시 자동 생성되는 전체 허용 규칙은 목록 설정 전까지 비활성화한다.
        Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue |
            Disable-NetFirewallRule | Out-Null
    }
    if ($result.RestartNeeded) { throw '설치에 재부팅이 필요합니다. 재부팅 후 다시 실행하세요.' }
}
if (-not (Get-Service -Name sshd -ErrorAction SilentlyContinue)) {
    throw 'OpenSSH 기능은 설치됐지만 sshd 서비스가 없습니다. 설치 상태를 확인하세요.'
}
Write-Host 'sshd 설치 확인 완료. 최초 접속용 방화벽 허용과 서비스 시작을 이 PC에서 준비한 뒤, 관리 PC의 firewall.ps1 -ip 끝자리로 원격 설정하세요.'
