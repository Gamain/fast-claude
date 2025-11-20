# FastClaude 安装指南

> 一键安装，快速上手 - 支持 Windows / Linux / macOS

## 目录

- [Windows 安装](#windows-安装)
- [Linux/macOS 安装](#linuxmacos-安装)
- [常见问题](#常见问题)

---

## Windows 安装

### 快速安装（推荐）

#### 步骤 1：下载文件

将以下文件下载到同一目录：
- `install.ps1` - 安装脚本
- `fastclaude.ps1` - 主程序
- `FASTCLAUDE_README.md` - 详细文档（可选）

### 步骤 2：运行安装

右键点击 `install.ps1`，选择 **"使用 PowerShell 运行"**

或者在 PowerShell 中执行：

```powershell
cd "下载目录路径"
.\install.ps1
```

### 步骤 3：完成安装

安装完成后，关闭当前 PowerShell 窗口并**打开新窗口**。

你应该看到：

```
[OK] FastClaude loaded successfully
     Use 'fcl --list' to view all projects
     Use 'fcl PROJECT_NAME' to launch
```

## 验证安装

```powershell
# 查看帮助
fcl

# 添加第一个项目
fcl add my-project D:\work\my-project

# 查看项目列表
fcl --list

# 启动项目
fcl my-project
```

## 常见问题

### Q: 提示"无法加载，因为在此系统上禁止运行脚本"

**A**: 运行以下命令设置执行策略：

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

然后重新运行安装脚本。

### Q: 新窗口中 fcl 命令不可用

**A**: 检查是否正确安装：

```powershell
# 查看 Profile 内容
Get-Content $PROFILE

# 应该包含类似这样的内容：
# . "$env:USERPROFILE\.fastclaude\fastclaude.ps1"
```

如果没有，手动运行安装脚本：

```powershell
.\install.ps1
```

### Q: 想要更新到新版本

**A**: 直接再次运行 `install.ps1` 即可，会自动覆盖旧版本。

### Q: 如何卸载

**A**: 运行卸载脚本：

```powershell
.\uninstall.ps1
```

## 手动安装（高级用户）

如果你想自定义安装位置：

### 1. 复制脚本

```powershell
# 创建目录
mkdir "$env:USERPROFILE\.fastclaude"

# 复制脚本
copy fastclaude.ps1 "$env:USERPROFILE\.fastclaude\"
```

### 2. 编辑 PowerShell Profile

```powershell
# 打开 Profile
notepad $PROFILE

# 如果文件不存在，先创建：
New-Item -Path $PROFILE -Type File -Force
notepad $PROFILE
```

### 3. 添加加载语句

在文件末尾添加：

```powershell
# FastClaude - Multi-repo quick launcher for Claude Code
. "$env:USERPROFILE\.fastclaude\fastclaude.ps1"
```

### 4. 保存并重新加载

```powershell
. $PROFILE
```

## 分发给团队

### 准备分发包

将以下文件打包：
- `install.ps1` - 安装脚本
- `fastclaude.ps1` - 主程序
- `INSTALL.md` - 安装说明（本文件）
- `FASTCLAUDE_README.md` - 使用手册（可选）

### 发送给同事

1. 分享压缩包
2. 告诉他们：**解压后运行 install.ps1**
3. 完成！

## 文件说明

- **fastclaude.ps1** - 主程序脚本
- **install.ps1** - 自动安装脚本
- **uninstall.ps1** - 卸载脚本
- **INSTALL.md** - 安装指南（本文件）
- **FASTCLAUDE_README.md** - 详细使用手册
- **projects.example.json** - 配置文件示例

## 安装位置

- **程序文件**: `%USERPROFILE%\.fastclaude\fastclaude.ps1`
- **配置文件**: `%APPDATA%\fastclaude\projects.json`
- **PowerShell Profile**: `%USERPROFILE%\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1`

## 下一步

安装完成后，查看 [FASTCLAUDE_README.md](FASTCLAUDE_README.md) 了解详细使用方法。

## 技术支持

如遇问题，请检查：
1. PowerShell 版本：`$PSVersionTable.PSVersion`（建议 5.1+）
2. 执行策略：`Get-ExecutionPolicy`
3. Profile 加载：`. $PROFILE`

---

## Linux/macOS 安装

### 快速安装（推荐）

#### 步骤 1：下载文件

将以下文件下载到同一目录：
- `install.sh` - 安装脚本
- `fastclaude.sh` - 主程序
- `FASTCLAUDE_README.md` - 详细文档（可选）

#### 步骤 2：添加执行权限并运行

```bash
cd 下载目录路径
chmod +x install.sh
./install.sh
```

#### 步骤 3：重新加载 Shell

安装完成后，运行以下命令或重启终端：

**Bash:**
```bash
source ~/.bashrc
```

**Zsh:**
```bash
source ~/.zshrc
```

你应该看到：

```
[OK] FastClaude loaded successfully
     Use 'fcl --list' to view all projects
     Use 'fcl PROJECT_NAME' to launch
```

### 验证安装

```bash
# 查看帮助
fcl

# 添加第一个项目
fcl add my-project ~/work/my-project

# 查看项目列表
fcl --list

# 启动项目
fcl my-project
```

### 依赖说明

**必需：**
- Bash 4.0+ 或 Zsh 5.0+
- Claude Code 已安装

**可选（推荐）：**
- `jq` - 用于更好的 JSON 解析性能

**安装 jq：**

```bash
# macOS (Homebrew)
brew install jq

# Ubuntu/Debian
sudo apt-get install jq

# CentOS/RHEL
sudo yum install jq

# Fedora
sudo dnf install jq

# Arch Linux
sudo pacman -S jq
```

**注意：** 即使不安装 jq，FastClaude 也能正常工作，只是性能会稍慢。

### 手动安装（高级用户）

如果你想自定义安装：

#### 1. 复制脚本

```bash
# 创建目录
mkdir -p ~/.fastclaude

# 复制脚本
cp fastclaude.sh ~/.fastclaude/
chmod +x ~/.fastclaude/fastclaude.sh
```

#### 2. 编辑 Shell 配置文件

**Bash:**
```bash
nano ~/.bashrc
```

**Zsh:**
```bash
nano ~/.zshrc
```

#### 3. 添加加载语句

在文件末尾添加：

```bash
# FastClaude - Multi-repo quick launcher for Claude Code
source "$HOME/.fastclaude/fastclaude.sh"
```

#### 4. 保存并重新加载

**Bash:**
```bash
source ~/.bashrc
```

**Zsh:**
```bash
source ~/.zshrc
```

### 卸载

运行卸载脚本：

```bash
chmod +x uninstall.sh
./uninstall.sh
```

---

## 常见问题（通用）

### Q: 如何更新到新版本？

**Windows:**
```powershell
.\install.ps1  # 直接覆盖安装
```

**Linux/macOS:**
```bash
./install.sh  # 直接覆盖安装
```

### Q: 配置文件在哪里？

**Windows:**
- 程序：`%USERPROFILE%\.fastclaude\fastclaude.ps1`
- 配置：`%APPDATA%\fastclaude\projects.json`

**Linux/macOS:**
- 程序：`~/.fastclaude/fastclaude.sh`
- 配置：`~/.config/fastclaude/projects.json`

### Q: 如何备份配置？

**Windows:**
```powershell
Copy-Item "$env:APPDATA\fastclaude\projects.json" "backup.json"
```

**Linux/macOS:**
```bash
cp ~/.config/fastclaude/projects.json backup.json
```

### Q: 支持哪些 Shell？

- ✅ PowerShell 5.1+ (Windows)
- ✅ Bash 4.0+
- ✅ Zsh 5.0+

---

**享受高效的多仓库开发体验！** 🚀
