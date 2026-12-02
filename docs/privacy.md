# Privacy before publishing / 发布前隐私检查

- Never commit raw chat transcripts, screenshots, full network dumps, original diagnostics, or proxy configuration files containing credentials.
- Remove email addresses, personal names, usernames, machine names, local installation paths containing usernames, IP addresses other than generic loopback examples, MAC addresses, process IDs from real logs, trace IDs, trajectory IDs, order IDs, subscription links, passwords, tokens, and precise locations or timestamps.
- Rotate credentials that have appeared in screenshots or logs. Treat them as potentially exposed.
- Review every staged file before pushing. .gitignore is a convenience, not a security guarantee; it cannot remove already tracked files or history.
- Public GitHub repositories expose their owning account. Commit identity and email may also be public; consider GitHub's private-email/noreply setting and review author metadata. Content anonymization does not make a public account anonymous.
- Do not post support trace IDs publicly unless the service explicitly requests them through an appropriate channel. Share private diagnostic details directly with official support as needed.

The bundled case study contains only generalized observations. The scripts do not upload anything or save logs. Their diagnostic output is minimized but should still be reviewed before sharing.

---

## 中文版

- 不要提交原始聊天记录、截图、完整网络转储、原始诊断日志或含凭据的代理配置。
- 删除邮箱、真实姓名、用户名、设备名称、含用户名的安装路径、非通用回环示例的 IP 地址、MAC 地址、真实日志中的进程 ID、追踪 ID、轨迹 ID、订单号、订阅链接、密码、令牌及精确地点和时间。
- 重置曾出现在截图或日志中的凭据，将其视为可能已经泄露。
- 推送前审查所有暂存文件。.gitignore 不能保证安全，也不能删除已跟踪的文件和提交历史。
- 公开 GitHub 仓库会显示所有者账号，提交身份及邮箱也可能公开。建议开启 GitHub 邮箱隐私保护，使用 noreply 邮箱，并检查提交作者信息。内容匿名化不等于账号匿名。
- 不要公开发布服务追踪 ID；如官方支持确实需要，请通过适当的私密渠道提交。

项目案例仅包含概括性的观察结果。脚本不会上传信息或保存日志，诊断输出已尽量最小化，但分享前仍需人工检查。
