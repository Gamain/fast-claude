# FastClaude - 多仓库快速启动 Claude Code 工具

> 一键切换项目目录并自动启动 Claude Code，告别重复的 `cd` 和启动流程！

## 功能特性

- ✅ **一键启动** - `fcl <项目名>` 快速切换目录并启动 Claude Code
- ✅ **智能补全** - Tab 键自动补全项目名，支持模糊匹配
- ✅ **配置管理** - 内置 add/remove 命令，无需手动编辑配置文件
- ✅ **友好提示** - 彩色输出、路径验证、错误提示
- ✅ **零依赖** - 纯 PowerShell 实现，系统自带无需安装

## 快速开始

### 安装步骤

#### 1. 下载脚本

将 `fastclaude.ps1` 放入您的脚本目录，例如：

```powershell
# 创建脚本目录（如果不存在）
New-Item -ItemType Directory -Path "$env:USERPROFILE\bin" -Force

# 将 fastclaude.ps1 复制到该目录
Copy-Item fastclaude.ps1 "$env:USERPROFILE\bin\"
```

#### 2. 配置 PowerShell Profile

编辑您的 PowerShell 配置文件：

```powershell
notepad $PROFILE
```

如果提示文件不存在，先创建它：

```powershell
New-Item -Path $PROFILE -Type File -Force
notepad $PROFILE
```

在文件末尾添加以下内容：

```powershell
# FastClaude - 多仓库快速启动工具
. "$env:USERPROFILE\bin\fastclaude.ps1"
```

#### 3. 设置执行策略（首次使用）

如果您是首次运行 PowerShell 脚本，需要设置执行策略：

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

#### 4. 重启 PowerShell

关闭并重新打开 PowerShell，或运行：

```powershell
. $PROFILE
```

您应该看到：

```
✅ FastClaude 已加载
   使用 'fcl --list' 查看所有项目
   使用 'fcl <project>' 快速启动
```

## 使用指南

### 基础命令

```powershell
# 查看帮助
fcl

# 列出所有已配置项目
fcl --list
fcl -l

# 切换到项目并启动 Claude Code
fcl <项目名>

# YOLO 模式：跳过权限检查启动（使用 --dangerously-skip-permissions）
fcl <项目名> --yolo
fcl <项目名> -y
```

### 配置管理

#### 添加项目

```powershell
# 添加项目（指定完整路径）
fcl add user-service D:\work\repos\user-service

# 添加项目（使用当前目录）
cd D:\work\repos\payment-gateway
fcl add payment-gateway
```

**注意事项**：
- 项目名不能包含空格
- 如果路径不存在，会提示确认是否继续
- 如果项目名已存在，会提示是否更新路径

#### 删除项目

```powershell
# 删除项目配置
fcl remove user-service
```

删除前会显示项目信息并要求确认。

#### 查看项目列表

```powershell
fcl --list
```

输出示例：

```
📦 已配置项目列表:

  [✓] user-service              → D:\work\repos\user-service
  [✓] payment-gateway           → D:\work\repos\payment-gateway
  [✗] old-project               → C:\old\path (路径不存在)
```

### Tab 补全

FastClaude 支持智能的 Tab 补全功能：

```powershell
# 输入部分项目名，按 Tab 自动补全
fcl user<Tab>           # 补全为 user-service

# 模糊匹配
fcl pay<Tab>            # 补全包含 'pay' 的项目

# 子命令补全
fcl a<Tab>              # 补全为 add
fcl r<Tab>              # 补全为 remove

# remove 命令的项目名补全
fcl remove user<Tab>    # 补全为 user-service

# add 命令的路径补全
fcl add myapp D:\w<Tab> # 补全路径
```

## 配置文件

配置文件位于：`%APPDATA%\fastclaude\projects.json`

### 文件格式

```json
{
  "projects": [
    {
      "name": "user-service",
      "path": "D:\\work\\repos\\user-service"
    },
    {
      "name": "payment-gateway",
      "path": "/home/dev/repos/payment-gateway"
    }
  ]
}
```

### 路径格式

支持以下路径格式：

- Windows 反斜杠：`D:\\work\\project`（JSON 中需要双反斜杠）
- Unix 风格斜杠：`D:/work/project`（推荐，跨平台兼容）
- 相对路径会自动转换为绝对路径

### 手动编辑配置

虽然推荐使用 `fcl add` 和 `fcl remove` 命令，但您也可以手动编辑配置文件：

```powershell
# 打开配置文件
notepad "$env:APPDATA\fastclaude\projects.json"
```

编辑后保存，下次使用时立即生效，无需重启终端。

## 常见问题

### Q: 提示 "未找到 'claude' 命令"

**A**: 请确保已正确安装 Claude Code：

```powershell
# 检查 claude 命令是否存在
Get-Command claude

# 如果没有安装，请访问 Claude Code 官网安装
# https://claude.ai/code
```

### Q: Tab 补全不工作

**A**: 请检查以下几点：

1. 确认脚本已正确加载（重启 PowerShell 后应看到加载提示）
2. 确认配置文件存在且格式正确：`fcl --list`
3. 尝试手动重新加载脚本：`. $PROFILE`

### Q: 如何备份配置

**A**: 配置文件位于固定位置，可以直接复制：

```powershell
# 备份配置
Copy-Item "$env:APPDATA\fastclaude\projects.json" "backup.json"

# 恢复配置
Copy-Item "backup.json" "$env:APPDATA\fastclaude\projects.json"
```

### Q: 如何卸载

**A**: 删除以下内容：

1. 从 `$PROFILE` 中删除加载脚本的那一行
2. 删除脚本文件：`Remove-Item "$env:USERPROFILE\bin\fastclaude.ps1"`
3. 删除配置文件：`Remove-Item -Recurse "$env:APPDATA\fastclaude"`

### Q: 可以在任意目录使用吗？

**A**: 可以！FastClaude 在任意目录下都可以使用，它会自动切换到项目目录。

### Q: 支持中文路径吗？

**A**: 支持！但建议使用英文路径以避免潜在的编码问题。

## 使用示例

### 日常工作流

```powershell
# 早上开始工作，快速启动用户服务项目
fcl user-service

# 紧急修复，使用 YOLO 模式快速启动（跳过权限检查）
fcl user-service --yolo

# 中午需要修改支付网关
fcl payment-gateway

# 下午处理订单系统（使用简写形式）
fcl order-system -y

# 添加一个新项目
cd D:\work\new-project
fcl add new-project

# 周末整理，删除不用的项目
fcl remove old-project
```

### 批量添加项目

```powershell
# 切换到工作目录
cd D:\work\repos

# 为每个子目录添加项目
Get-ChildItem -Directory | ForEach-Object {
    fcl add $_.Name $_.FullName
}

# 查看结果
fcl --list
```

## 高级技巧

### 自定义配置路径

如果您想使用自定义配置路径，可以编辑脚本开头：

```powershell
# 修改这一行
$script:ConfigPath = "$env:APPDATA\fastclaude\projects.json"

# 改为
$script:ConfigPath = "D:\my-custom-path\projects.json"
```

### 与 Git 集成

FastClaude 可以很好地与 Git 工作流集成：

```powershell
# 快速切换到项目并查看状态
fcl user-service
git status

# 或者创建一个组合函数（添加到 $PROFILE）
function fclgs {
    param($project)
    fcl $project
    if ($?) { git status }
}
```

## 技术细节

- **实现语言**: PowerShell 5.1+
- **配置格式**: JSON
- **配置位置**: `%APPDATA%\fastclaude\projects.json`
- **字符编码**: UTF-8
- **依赖要求**: 无（PowerShell 系统自带）
- **支持系统**: Windows 10/11, Windows Server 2016+

## 路线图

- [ ] Linux/macOS 版本（Bash/Zsh 脚本）
- [ ] 支持自定义启动命令（如 `npm run dev`）
- [ ] 项目分组功能
- [ ] 项目搜索和过滤
- [ ] 导入/导出配置
- [ ] GUI 配置工具

## 反馈与贡献

如有问题或建议，欢迎：

- 提交 Issue
- 提交 Pull Request
- 分享使用体验

## 许可证

MIT License

---

**享受高效的多仓库开发体验！** 🚀
