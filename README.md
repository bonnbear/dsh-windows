# DeepSeek Harness · Windows x64 常用插件包

[下载发行包](https://github.com/bonnbear/dsh-windows/releases/latest) · [Windows 验证记录](https://github.com/bonnbear/dsh-windows/actions) · [上游项目](https://github.com/deepseek-ai/deepseek-harness)

个人整理的安装套件。ZIP 内的 DSH.exe 是 DeepSeek 官方 Windows x64 0.4.0-rc.1 安装程序，未经修改。插件由桌面端内置的 dsh 命令联网安装到当前用户的 desktop 配置中，无需另外安装 Node.js。此套件不包含账号、API Key 或模型额度。

## 安装

1. 在 Releases 下载 DSH-Windows-x64-Plugins.zip，完整解压到本机。请勿在压缩包里直接运行，也不要只运行 DSH.exe。
2. 完全退出已打开的 DeepSeek Harness。双击 Setup.cmd，选择 1 安装全部插件，或选 2 跳过 Free Search。需要联网访问 npm。无需管理员权限。
3. 首次安装时，看到 DSH 欢迎窗口后按 Ctrl+Q 完全退出。保留安装窗口，等待三个插件安装并自动重开桌面端。已有 desktop 配置时跳过初始化。
4. 在桌面端的「插件 → 已安装」中查看插件，也可以在此停用、卸载。跳过搜索不会移除原先安装的搜索插件。

| 插件 | 锁定版本 | 作用 |
| --- | --- | --- |
| [Better Sidebar](https://github.com/omdsh-dev/DSH-better-sidebar) | 0.37.0 | 侧边栏文件树、代码编辑和差异查看 |
| [Context](https://github.com/bowenliang123/dsh-context) | 0.101.3 | 查看上下文、会话时间线和 Token 用量 |
| [Free Search](https://github.com/DDDMUC/dsh-free-search) | 1.7.2 | 联网检索和网页读取。会接管默认搜索与抓取，搜索词或 URL 可能发给第三方 |

安装插件前，已有的配置文件会备份在当前用户的 .dsh/profiles/desktop 目录内，文件名为 cordis.patch.yml.bak-时间戳。Free Search 可修改搜索与抓取配置。备份仅保存在本机，请妥善保管。

插件以当前用户权限运行。处理敏感资料时建议跳过 Free Search。各插件遵循其上游许可证。

## 配置自己的 API Key

- DeepSeek 官方密钥可在欢迎页选择 API Key，或进入「设置 → 模型 → DeepSeek API」填写并保存。
- 其他服务请进入「设置 → 模型 → 添加模型提供商」。已有提供商可直接选择。使用兼容网关时切换到「自定义模型 API」，填写小写提供商 ID、基础 URL、协议、密钥和模型 ID。保存后在新会话中选择模型。
- 协议按服务商说明选择 OpenAI Chat Completions、OpenAI Responses、Anthropic Messages 或 Gemini API。基础 URL 使用服务商给出的地址。首次欢迎页可能要求先登录 DeepSeek 或提供官方密钥。
- 只在本机填写密钥。不要上传用户目录下的 .dsh 文件夹。调用费用由模型服务商决定。[配置模型文档](https://deepseek-harness.github.io/deepseek-harness/guide/providers.html)

## 校验与故障处理

安装程序校验原版安装包 SHA-256 和 Windows 数字签名。若当前用户已安装其他版本，会停止，不会主动降级。若安装过程被打断，完全退出桌面端后重新运行 Setup.cmd。加装插件使用官方命令，保留 DSH 的版本兼容性检查。

- [官方桌面端](https://www.deepseek.com/harness/) · [桌面端内置命令说明](https://github.com/deepseek-ai/deepseek-harness/blob/master/apps/desktop/README.zh.md#bundled-command-runtime)
- DSH.exe SHA-256 为 `7c958eaca7f116af43b3a22cfefa0f432dbddcbb7db39c7ac277cfe906792a24`。
- 在 PowerShell 中运行 `Get-FileHash .\DSH-Windows-x64-Plugins.zip` 可与发行页提供的 SHA-256 比对。
