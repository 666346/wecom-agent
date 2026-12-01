#Requires -RunAsAdministrator
<#
.SYNOPSIS
  Windows 企业微信防卡顿系统级优化（一键管理员执行）
  1. 扩容 IPv4 TCP/UDP 动态短端口池（16,384 -> 55,535），根治 Event 4266/4231 端口耗尽导致企微转圈断网
  2. 将 TcpTimedWaitDelay 从默认 120s 缩短至 30s，加速代理/企微短连接端口回收
  3. 打印优化前后动态端口配置用于验收
#>

$ErrorActionPreference = "Stop"
Write-Host "=== 1. 扩容 Windows TCP / UDP 动态短端口池 (10000..65534) ===" -ForegroundColor Cyan
netsh int ipv4 set dynamicport tcp start=10000 num=55535 | Out-Host
netsh int ipv4 set dynamicport udp start=10000 num=55535 | Out-Host

Write-Host "=== 2. 缩短 TcpTimedWaitDelay 至 30 秒 (加速 TimeWait 回收) ===" -ForegroundColor Cyan
$regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
New-ItemProperty -Path $regPath -Name "TcpTimedWaitDelay" -PropertyType DWord -Value 30 -Force | Out-Null
New-ItemProperty -Path $regPath -Name "MaxUserPort" -PropertyType DWord -Value 65534 -Force | Out-Null

Write-Host "=== 3. 当前生效端口范围核查 ===" -ForegroundColor Green
netsh int ipv4 show dynamicport tcp | Out-Host
netsh int ipv4 show dynamicport udp | Out-Host
Get-ItemProperty $regPath | Select-Object TcpTimedWaitDelay, MaxUserPort | Format-List | Out-Host

Write-Host "完成！TCP/UDP 端口扩容立即生效，TcpTimedWaitDelay 在下次重启电脑后完全生效。" -ForegroundColor Green
Pause
