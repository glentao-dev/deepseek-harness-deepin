# DeepSeek Harness Deepin / Linux 离线安装包

[![Deepin 25](https://img.shields.io/badge/Deepin-25-0084ff)](https://www.deepin.org/)
[![DSH](https://img.shields.io/badge/DSH-0.3.0--rc.5-4d6bfe)](https://github.com/deepseek-ai/deepseek-harness)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

把官方 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness)（`@deepseek-ai/dsh`）打包成 Deepin / Linux 可用的离线安装包：自带 Node.js 24 与全部 npm 依赖，安装后从应用菜单双击即可启动，无需联网安装运行时。

> **说明**：这是社区打包的 Deepin/Linux 启动器（运行官方 `dsh web` 并用本地浏览器展示官方 Web UI），**不是** DeepSeek 官方发布的桌面端。DeepSeek Harness 仍处于 developer preview，功能与配置可能随上游变化。上游代码采用 MIT 许可证。

## 版本

| 项目 | 版本 |
|---|---|
| DeepSeek Harness (`@deepseek-ai/dsh`) | 0.3.0-rc.5 |
| Node.js | 24.24.0 |
| 平台 | Linux / Deepin，x86_64，glibc |
| 默认端口 | 127.0.0.1:3081 |

## 下载

在本仓库的 **Releases** 页面下载：

- `deepseek-harness-deepin-0.3.0-rc.5-linux-x64.tar.gz`：离线包（用户级 / 系统级脚本安装）
- `deepseek-harness-deepin_0.3.0-rc.5_amd64.deb`：Debian/Deepin 安装包（推荐）
- `SHA256SUMS`：校验和

## 安装

### 方式一：安装 .deb（推荐）

```bash
# 下载 deb 与 SHA256SUMS 后
sha256sum -c SHA256SUMS --ignore-missing
sudo apt install ./deepseek-harness-deepin_0.3.0-rc.5_amd64.deb
```

安装到 `/opt/deepseek-harness`，并在应用菜单生成 **DeepSeek Harness** 入口。卸载：

```bash
sudo apt remove deepseek-harness-deepin
```

### 方式二：离线包，用户级安装（不需要 sudo）

```bash
tar -xzf deepseek-harness-deepin-0.3.0-rc.5-linux-x64.tar.gz
cd deepseek-harness-deepin-0.3.0-rc.5
chmod +x install.sh uninstall.sh
./install.sh
```

安装位置：

- 运行时：`~/.local/share/deepseek-harness`
- 命令：`~/.local/bin/dsh`、`~/.local/bin/deepseek-harness`
- 桌面入口：`~/.local/share/applications/deepseek-harness.desktop`

### 方式三：离线包，系统级安装（需要 sudo）

```bash
cd deepseek-harness-deepin-0.3.0-rc.5
chmod +x install-system.sh uninstall-system.sh
./install-system.sh
```

安装位置：`/opt/deepseek-harness`、`/usr/local/bin/{dsh,deepseek-harness}`、`/usr/share/applications/deepseek-harness.desktop`。

## 使用

1. 在应用菜单搜索 **DeepSeek Harness** 并打开（或终端执行 `deepseek-harness`）。
2. 启动器会自动拉起本地 `dsh web`（127.0.0.1:3081），选中带 token 的访问地址，并用应用窗口模式打开。
3. 首次使用请在 **设置 → 模型** 中填写自己的 DeepSeek API Key 或配置其他模型提供方。

只启动服务、不打开浏览器：

```bash
DSH_NO_BROWSER=1 deepseek-harness
# 或
dsh web --port 3081
```

用户数据（会话、配置、凭据、插件）位于 `~/.dsh`，安装 / 卸载脚本都不会删除它。
运行日志位于 `${XDG_STATE_HOME:-~/.local/state}/deepseek-harness/logs/web.log`。

## 卸载

```bash
# 用户级离线包
./uninstall.sh
# 系统级离线包
./uninstall-system.sh
# deb
sudo apt remove deepseek-harness-deepin
```

## 从源码重新打包

`build.sh` 会下载 Node.js 与 `@deepseek-ai/dsh`，生成离线 tar.gz、.deb 和 `SHA256SUMS`：

```bash
./build.sh
# 或指定版本
DSH_VERSION=0.3.0-rc.5 NODE_VERSION=24.24.0 ./build.sh
# 复用本机已有的 npm 安装（省去下载）
DSH_RUNTIME_CACHE=/path/to/deepseek-harness ./build.sh
```

产物输出到 `dist/`。

## 安全提示

- 模型 Agent 可以读写你授权的工作区文件，请只选择可信任的目录。
- 不要从非本仓库/非官方来源的未知链接安装同名包；下载后请核对 `SHA256SUMS`。
- 本仓库不包含任何 API Key 或账号凭据。

## 许可证与致谢

- DeepSeek Harness（`@deepseek-ai/dsh`）：MIT License，Copyright (c) 2026 DeepSeek，上游仓库 <https://github.com/deepseek-ai/deepseek-harness>。
- 打包脚本：MIT License。运行时内各第三方 npm 包的许可证见 `node_modules/*/LICENSE`。
