# FastClaude

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS-blue)]()
[![Version](https://img.shields.io/badge/version-1.0.0-green)](CHANGELOG.md)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

> 多仓库快速启动 Claude Code 工具 - 告别重复的 cd 和启动流程！
>
> 🪟 **Windows** | 🐧 **Linux** | 🍎 **macOS** - 一次安装，处处可用

## 快速开始

### 一键安装

**Windows:**
```powershell
# 右键运行或在 PowerShell 中执行
.\install.ps1
```

**Linux/macOS:**
```bash
chmod +x install.sh
./install.sh
```

### 基本使用

```powershell
# 添加项目
fcl add my-project D:\work\my-project

# 查看所有项目
fcl --list

# 快速启动项目
fcl my-project

# YOLO 模式（跳过权限检查）
fcl my-project --yolo
```

## 功能特性

- ✅ **一键启动** - `fcl <项目名>` 快速切换目录并启动 Claude Code
- ✅ **智能补全** - Tab 键自动补全项目名，支持模糊匹配
- ✅ **配置管理** - 内置 add/remove 命令，无需手动编辑配置
- ✅ **YOLO 模式** - 支持 `--yolo` 参数跳过权限检查
- ✅ **友好提示** - 彩色输出、路径验证、错误提示
- ✅ **零依赖** - 纯 PowerShell 实现，系统自带无需安装

## 使用场景

**问题**：维护 20+ 个代码仓库，每次都要：
1. 手动定位目录 `cd C:\dev\repos\user-service`
2. 启动 Claude Code `claude code`
3. 重复 N 次...😫

**解决方案**：FastClaude 一键搞定！

```powershell
fcl user-service  # 完成！🚀
```

## 命令概览

| 命令 | 说明 |
|------|------|
| `fcl PROJECT_NAME` | 切换到项目并启动 Claude Code |
| `fcl PROJECT_NAME --yolo` | YOLO 模式启动（跳过权限检查） |
| `fcl --list` | 列出所有配置的项目 |
| `fcl add NAME PATH` | 添加新项目 |
| `fcl remove NAME` | 删除项目配置 |

## 文档

- **[INSTALL.md](INSTALL.md)** - 安装指南（推荐先看这个）
- **[FASTCLAUDE_README.md](FASTCLAUDE_README.md)** - 完整使用手册
- **[TODO.md](TODO.md)** - 路线图和待办事项
- **[CHANGELOG.md](CHANGELOG.md)** - 版本更新日志
- **[prd.md](prd.md)** - 产品需求文档

## 快速示例

```powershell
# 添加几个项目
fcl add rdc-app D:\work\gitlab\rdc-app
fcl add emc-backend D:\work\gitlab\emc\backend
fcl add appdelivery D:\work\gitlab\appdelivery

# 查看项目列表
fcl --list

# 输出：
# Configured Projects:
#   [OK] rdc-app          -> D:\work\gitlab\rdc-app
#   [OK] emc-backend      -> D:\work\gitlab\emc\backend
#   [OK] appdelivery      -> D:\work\gitlab\appdelivery

# 快速启动（支持 Tab 补全）
fcl rdc<Tab>   # 自动补全为 rdc-app
fcl rdc-app    # 启动！

# 紧急修复用 YOLO 模式
fcl rdc-app --yolo
```

## Tab 补全示例

```powershell
fcl r<Tab>              # 补全项目名
fcl add my-app D:\w<Tab> # 补全路径
fcl remove r<Tab>       # 补全要删除的项目名
```

## 系统要求

**Windows:**
- Windows 10/11 或 Windows Server 2016+
- PowerShell 5.1+（系统自带）
- Claude Code 已安装

**Linux/macOS:**
- Bash 4.0+ 或 Zsh 5.0+
- Claude Code 已安装
- `jq` (可选，推荐)

## 安装位置

**Windows:**
- 程序：`%USERPROFILE%\.fastclaude\fastclaude.ps1`
- 配置：`%APPDATA%\fastclaude\projects.json`

**Linux/macOS:**
- 程序：`~/.fastclaude/fastclaude.sh`
- 配置：`~/.config/fastclaude/projects.json`

## 卸载

**Windows:**
```powershell
.\uninstall.ps1
```

**Linux/macOS:**
```bash
./uninstall.sh
```

## 分发给团队

### Windows 团队
打包这些文件：
- `install.ps1`
- `fastclaude.ps1`
- `INSTALL.md`（可选）

同事运行 `install.ps1` 即可！

### Linux/macOS 团队
打包这些文件：
- `install.sh`
- `fastclaude.sh`
- `INSTALL.md`（可选）

同事运行 `./install.sh` 即可！

### 跨平台团队
直接分享整个项目文件夹，包含所有平台的脚本！

## 社区

- 🐛 [报告 Bug](../../issues/new?template=bug_report.md)
- 💡 [功能建议](../../issues/new?template=feature_request.md)
- 📖 [完整文档](FASTCLAUDE_README.md)
- 🤝 [贡献指南](CONTRIBUTING.md)
- 📜 [行为准则](CODE_OF_CONDUCT.md)
- 🔒 [安全政策](SECURITY.md)

## 贡献

欢迎提交 Issue 和 Pull Request！请先阅读 [贡献指南](CONTRIBUTING.md)。

## 许可证

[MIT License](LICENSE)

---

**让多仓库开发更高效！** 🚀

💡 **提示**：第一次使用？请先阅读 [INSTALL.md](INSTALL.md)
