# Read-only diagnostics; deliberately omit identifying network and process details.
# 只读诊断，省略可识别的网络和进程信息。
[CmdletBinding()]
param([ValidateRange(1,65535)][int]$Port = 7897)

$settings = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction SilentlyContinue
$server = [string]$settings.ProxyServer
$pattern = '(?i)(?:^|[;=])(?:http://)?(?:127\.0\.0\.1|localhost):' + $Port + '(?:;|$)'
[pscustomobject]@{
    WindowsProxyEnabled = ($settings.ProxyEnable -eq 1)
    WindowsProxyMatchesLoopbackPort = ($server -match $pattern)
    AutoConfigUrlPresent = -not [string]::IsNullOrEmpty([string]$settings.AutoConfigURL)
    SelectedPort = $Port
} | Format-List

# Emit scope rows separately for compatibility with Windows PowerShell 5.1.
# 分别生成作用域记录，以兼容 Windows PowerShell 5.1。
$rows = foreach ($scope in 'Process','User','Machine') {
    $names = [Environment]::GetEnvironmentVariables($scope).Keys
    [pscustomobject]@{Scope=$scope; HTTP_PROXY=($names -contains 'HTTP_PROXY'); HTTPS_PROXY=($names -contains 'HTTPS_PROXY'); NO_PROXY=($names -contains 'NO_PROXY'); ALL_PROXY=($names -contains 'ALL_PROXY')}
}
$rows | Format-Table -AutoSize

$client = New-Object System.Net.Sockets.TcpClient
$reachable = $false
try {
    $task = $client.ConnectAsync('127.0.0.1', $Port)
    $reachable = $task.Wait(1500) -and $client.Connected
} catch { $reachable = $false } finally { $client.Dispose() }
Write-Output "LocalTcpListenerReachable: $reachable"

$processes = @(Get-Process -Name Antigravity,language_server -ErrorAction SilentlyContinue)
foreach ($name in 'Antigravity','language_server') {
    $group = @($processes | Where-Object ProcessName -eq $name)
    $connections = @()
    $inspectionFailures = 0
    foreach ($proc in $group) {
        try {
            # Query all TCP rows once per process; a process may have no rows.
            # 按进程查询 TCP 记录，可能没有匹配项。
            $connections += @(Get-NetTCPConnection -OwningProcess $proc.Id -ErrorAction Stop | Where-Object State -eq 'Established')
        } catch { $inspectionFailures++ }
    }
    $loopback = @($connections | Where-Object { $_.RemoteAddress -match '^(127\.|::1$|::ffff:127\.)' })
    $viaPort = @($loopback | Where-Object RemotePort -eq $Port)
    [pscustomobject]@{
        ProcessName = $name
        ProcessCount = $group.Count
        EstablishedToSelectedProxy = $viaPort.Count
        OtherLoopback = $loopback.Count - $viaPort.Count
        NonLoopbackEstablished = $connections.Count - $loopback.Count
        NoRowsOrInspectionFailures = $inspectionFailures
    } | Format-List
}
Write-Output 'Snapshot only; no rows may mean idle, exited, inaccessible, or no TCP connections. No external request made. / 仅为瞬时快照；无记录可能代表空闲、退出、不可访问或无 TCP 连接。未发起外部请求。'
