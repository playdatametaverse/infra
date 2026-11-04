#Requires -Version 5.1
# 옵션 경계를 직접 읽어 각 IP 옵션의 공백 목록을 구분한다.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'firewall-common.ps1')
$options = Read-FirewallOptions -Tokens $args
Invoke-FirewallDeployment -Options $options -SourceDirectory $PSScriptRoot

