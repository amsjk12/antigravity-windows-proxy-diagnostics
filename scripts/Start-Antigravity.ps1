# Launch with an existing authorized loopback HTTP proxy, without persistent changes.
# 使用现有授权本地 HTTP 代理启动，不进行持久化修改。
[CmdletBinding()]
param(
    [ValidateRange(1,65535)][int]$Port = 7897,
    [string]$ExePath = (Join-Path $env:LOCALAPPDATA 'Programs\antigravity\Antigravity.exe')
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $ExePath -PathType Leaf)) {
    throw 'Executable not found. Supply -ExePath with the installed application path. / 找不到程序，请通过 -ExePath 指定安装路径。'
}
# Conservative guard: language_server may also belong to another application.
# 保守检查：language_server 也可能属于其他应用。
if (Get-Process -Name Antigravity,language_server -ErrorAction SilentlyContinue) {
    throw 'An app or language server is running. Save work and exit the relevant application normally before retrying. / 应用或语言服务仍在运行，请保存工作并正常退出后重试。'
}
$client = New-Object System.Net.Sockets.TcpClient
try {
    $task = $client.ConnectAsync('127.0.0.1', $Port)
    if (-not ($task.Wait(1500) -and $client.Connected)) { throw 'Local proxy port is not reachable. / 本地代理端口不可达。' }
} finally { $client.Dispose() }

$keys = 'HTTP_PROXY','HTTPS_PROXY','NO_PROXY','ALL_PROXY'
$previous = @{}
foreach ($key in $keys) { $previous[$key] = [Environment]::GetEnvironmentVariable($key, 'Process') }
try {
    $url = "http://127.0.0.1:$Port"
    $env:HTTP_PROXY = $url
    $env:HTTPS_PROXY = $url
    # Avoid a conflicting generic proxy for clients that honor ALL_PROXY.
    # 避免支持 ALL_PROXY 的客户端出现通用代理冲突。
    [Environment]::SetEnvironmentVariable('ALL_PROXY', $null, 'Process')
    $bypass = @('localhost','127.0.0.1','::1') + @($previous['NO_PROXY'] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $env:NO_PROXY = (($bypass | Select-Object -Unique) -join ',')
    Start-Process -FilePath $ExePath
    Write-Output 'Application launched with temporary proxy settings. Verify with an authorized test request. / 已使用临时代理设置启动应用，请在符合使用资格的环境中测试。'
} finally {
    foreach ($key in $keys) { [Environment]::SetEnvironmentVariable($key, $previous[$key], 'Process') }
}
