# DeepSeek Harness Deepin/Linux 离线包 v0.3.0-rc.5

首个社区打包版本，面向 Deepin 25 / Linux x86_64。

## 包含

- `@deepseek-ai/dsh` **0.3.0-rc.5**（官方 npm 包）
- Node.js **24.24.0** 与全部 npm 依赖，离线可用
- `.deb` 安装包：`deepseek-harness-deepin_0.3.0-rc.5_amd64.deb`
- 离线 tar.gz 包（用户级 / 系统级脚本安装）
- Deepin 应用菜单入口、`deepseek-harness` 桌面启动器、`dsh` 命令

## 安装

```bash
sha256sum -c SHA256SUMS --ignore-missing
sudo apt install ./deepseek-harness-deepin_0.3.0-rc.5_amd64.deb
```

或解压 tar.gz 后执行 `./install.sh`（用户级，无需 sudo）。

## 说明

- 本包运行官方 `dsh web` 本地 Web UI 并用浏览器应用窗口展示，不是官方 Electron 桌面端。
- 首次使用请在 **设置 → 模型** 中填写自己的 API Key 或配置模型提供方。
- 用户数据位于 `~/.dsh`，卸载不会删除。
- 上游项目：<https://github.com/deepseek-ai/deepseek-harness>（MIT License）。
