# Antigravity Windows Proxy Diagnostics

**Diagnose inconsistent proxy settings between a Windows desktop application and its background language server.**

[English](README.md) · [简体中文](README.zh-CN.md) · [Case study / 匿名案例](docs/case-study.md) · [Privacy / 隐私](docs/privacy.md)

![Windows](https://img.shields.io/badge/platform-Windows-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Status](https://img.shields.io/badge/status-preview-orange)

## Overview

An unofficial, privacy-conscious toolkit for Google Antigravity users who have an existing authorized local HTTP proxy and observe inconsistent network behavior between the browser, desktop client and background language server.

### What this project does

| Feature | Description |
| --- | --- |
| Read-only diagnostics | Compare Windows proxy settings with a selected local TCP port. |
| Environment checks | Report the presence of proxy variables at process, user and machine scopes, without showing their values. |
| Connection inspection | Count established TCP connections to the local proxy and other destinations, without printing addresses or PIDs. |
| Reversible launcher | Start Antigravity with process-scoped HTTP proxy variables; restore the caller's environment afterward. |
| Privacy-first documentation | An anonymized real-world case, bilingual documentation and a redacted issue template. |

## How it works

```text
Windows system proxy settings
          |
          v
    Desktop application ----> Background language server
          |                          |
          +-----------+--------------+
                      |
          Existing authorized local proxy
                      |
             Authorized network
```

The diagram illustrates the intended application-level proxy configuration, not a verified route for every request.

## Quick start

Requirements: Windows, PowerShell 5.1 or later, an installed Antigravity client and an existing authorized local HTTP proxy.

1. Confirm that your actual location, account and network use meet the [official service requirements](https://antigravity.google/docs/faq). Update the application if appropriate.
2. Download or clone this repository. Open PowerShell in the extracted project folder.
3. Run the read-only diagnostic script. Port 7897 is an example; substitute your actual local HTTP or mixed proxy port.

```powershell
.\scripts\Test-Proxy.ps1 -Port 7897
```

4. Save your work and exit Antigravity and its background processes normally. On an authorized network that requires an HTTP proxy, launch the application:

```powershell
.\scripts\Start-Antigravity.ps1 -Port 7897
```

For a nonstandard installation, supply `-ExePath` with the installed executable path. The launcher checks for running instances and a reachable local TCP listener, then sets temporary proxy variables. It does not change persistent environment variables, the registry, routing, VPNs or execution policy. If execution is restricted, review the script and follow your organization's approved execution policy rather than disabling security controls globally.

5. Make a short authorized test request and rerun the diagnostics. Connection counts are snapshots, not request-level tracing.

### Rollback

Exit Antigravity normally and reopen it using its original shortcut. The launcher restores the calling PowerShell environment in a finally block; launched child processes may retain inherited variables until exit.

## Interpreting the results

| Observation | Meaning |
| --- | --- |
| Local TCP listener unreachable | Check the existing proxy service and selected port. |
| Windows proxy does not match | Inspect Windows and the authorized proxy manager settings. |
| Mixed loopback and non-loopback connections | Some processes may use different connection mechanisms; this does not identify the failing request. |
| No proxy variables in PowerShell | The inspected environment does not contain them; this is not a direct inspection of the running application's environment. |
| Service returns HTTP 400 / FAILED_PRECONDITION / unsupported location | This may be an independent eligibility decision; verify official requirements and contact support if eligible. |

## Scope and evidence

This toolkit is for application-level proxy configuration on authorized networks. It does not change geographic or account eligibility, configure upstream proxies, purchase IP addresses, alter network routing or bypass service restrictions.

One anonymized troubleshooting session showed mixed connection paths followed by a successful reply after an application restart with explicit proxy variables. This is a single before/after observation, not proof of exclusive causation, permanent reliability, a universal fix or the need for a paid static IP.

**Release status:** preview. The manual workflow was observed to work once; the packaged PowerShell scripts have not yet been executed on a Windows host during release preparation.

## Documentation

- [简体中文使用指南](README.zh-CN.md)
- [Bilingual anonymized case study / 双语匿名案例](docs/case-study.md)
- [Privacy checklist / 隐私检查清单](docs/privacy.md)
- [MIT license / 许可证](LICENSE) · [中文说明](docs/license.zh-CN.md)

The diagnostic script makes no external request and writes no log file. Do not publish original logs, screenshots or credentials. Report issues in English or Chinese using the sanitized template.

## References

- [Google Antigravity FAQ](https://antigravity.google/docs/faq)
- [Google Antigravity changelog](https://antigravity.google/docs/changelog)
- [Microsoft PowerShell: Environment variables](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_environment_variables)
- [Microsoft PowerShell: Start-Process](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/start-process)
- [Clash Verge Rev](https://github.com/clash-verge-rev/clash-verge-rev) — an example of a local proxy manager; not a requirement.

Unofficial community project, not affiliated with Google or any proxy provider. Distributed under the MIT license, without warranty.
