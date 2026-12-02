# Antigravity Windows 代理诊断工具

**用于排查 Windows 桌面应用与后台语言服务的代理配置不一致问题。**

[English](README.md) · [简体中文](README.zh-CN.md) · [匿名案例](docs/case-study.md) · [隐私检查](docs/privacy.md)

![Windows](https://img.shields.io/badge/platform-Windows-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)

## 项目介绍

面向已具备合法、授权本地 HTTP 代理的 Windows 用户，提供 Google Antigravity 桌面端和后台 language_server 的代理诊断及可撤销的启动配置。

| 功能 | 说明 |
| --- | --- |
| 系统代理检查 | 比较 Windows 代理与选定的本地端口 |
| 环境变量检查 | 检查进程、用户、系统三级代理变量是否存在，不展示其值 |
| 进程连接检查 | 统计本地代理和其他已建立连接，不输出真实地址或 PID |
| 应用级启动 | 以临时代理环境启动应用，随后恢复 PowerShell 环境 |
| 隐私保护 | 双语匿名案例、最小化诊断输出与脱敏反馈模板 |

## 工作原理

```text
Windows 系统代理设置
          |
          v
       桌面端 ---------> 后台语言服务
          |                    |
          +---------+----------+
                    |
           现有授权本地代理
                    |
                授权网络
```

示意图描述预期应用配置，不代表已验证每一条 API 请求的实际路径。

## 快速开始

适用环境：Windows、PowerShell 5.1 或以上、已安装 Antigravity、已有授权本地 HTTP 代理。

1. 核对实际所在地、账号及网络使用是否符合[官方要求](https://antigravity.google/docs/faq)，必要时更新客户端。
2. 下载或克隆仓库，在解压后的项目目录打开 PowerShell。
3. 运行只读诊断；7897 仅为示例，请填写实际本地 HTTP 或混合代理端口。

```powershell
.\scripts\Test-Proxy.ps1 -Port 7897
```

4. 保存工作，正常退出 Antigravity 及后台进程。在需要代理的授权网络中运行：

```powershell
.\scripts\Start-Antigravity.ps1 -Port 7897
```

安装路径不同时可通过 `-ExePath` 指定。启动脚本会检查运行中的实例和本地 TCP 端口，并使用临时环境变量启动程序。不修改持久化环境变量、注册表、路由、VPN 或执行策略。如果执行受限，请审查脚本并遵循组织允许的执行方式，不要全局关闭安全保护。

5. 发起简短的授权测试请求，重新运行诊断。连接计数只是瞬时快照，不是逐请求追踪。

### 撤销方法

正常退出应用，再通过原快捷方式启动。脚本会恢复调用方 PowerShell 的原环境；子进程可能在退出前保留继承的变量。

## 诊断结果如何理解

| 字段或现象 | 含义 |
| --- | --- |
| WindowsProxyEnabled | 当前用户 Windows 系统代理是否开启 |
| WindowsProxyMatchesLoopbackPort | 是否匹配选定的本地回环代理端口 |
| AutoConfigUrlPresent | 是否存在自动配置地址（不显示实际地址） |
| SelectedPort | 本次检查的端口 |
| Scope | Process 进程、User 用户、Machine 系统 |
| HTTP_PROXY / HTTPS_PROXY / NO_PROXY / ALL_PROXY | 对应变量是否存在，不展示实际值 |
| LocalTcpListenerReachable | 本地 TCP 监听是否可达，不代表代理认证或外网可用 |
| ProcessName / ProcessCount | 匹配的进程名称和数量 |
| EstablishedToSelectedProxy | 已建立的目标为选定代理端口的连接数量 |
| OtherLoopback | 其他回环连接数量 |
| NonLoopbackEstablished | 非回环的已建立连接数量 |
| NoRowsOrInspectionFailures | 查询无记录或失败的进程数量 |

PowerShell 变量为空不等于正在运行的应用没有代理。存在混合连接也不能确定具体失败请求的路径。如果仍然返回 HTTP 400 地区不受支持错误，请核对官方资格要求，并在符合资格的情况下联系官方支持。

## 适用边界与案例结论

本工具仅用于授权网络中的应用代理配置诊断，不改变地区或账号资格，不提供购买 IP、配置上游线路、修改路由或规避服务限制的方法。

一次匿名案例中，显式设置代理环境并重启应用后，相关 API 连接出现，模型恢复回复。这支持代理继承问题的解释，但不能证明唯一因果、长期稳定性、通用有效性或购买静态 IP 的必要性。

**发布状态：预览版。** 手动流程在一次案例中成功，封装脚本尚未在 Windows 真机执行测试。

## 项目文档

- [完整匿名案例（双语）](docs/case-study.md)
- [隐私保护清单（双语）](docs/privacy.md)
- [MIT 许可证](LICENSE) · [中文说明](docs/license.zh-CN.md)

诊断不发起外部请求、不保存日志、不输出真实 IP、PID、安装路径或凭据。欢迎使用中文或英文提交脱敏反馈，不要上传原始截图或日志。

参考：[官方 FAQ](https://antigravity.google/docs/faq)、[官方更新日志](https://antigravity.google/docs/changelog)、[PowerShell 环境变量](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_environment_variables)、[Start-Process](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/start-process)、[Clash Verge Rev](https://github.com/clash-verge-rev/clash-verge-rev)（可选本地代理管理工具）。

非官方社区项目，与 Google 及任何代理服务商无隶属关系。按 MIT 许可证发布，不提供保证。
