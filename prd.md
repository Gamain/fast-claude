# PRD：FastClaude — 多仓库快速启动 Claude Code 工具

**版本**：1.0
**作者**：AI Assistant
**最后更新**：2025-11-19
**目标用户**：日常需在 20+ 个代码仓库间切换并使用 Claude Code 的开发者

## 一、背景与痛点

在日常迭代开发中,开发者通常维护 20+ 个独立代码仓库。每次需修改某仓库代码时,必须：

1. 手动定位到该仓库的本地目录（如 `cd C:\dev\repos\user-service`）
2. 在该目录下执行 `claude code` 启动 AI 编程助手

此流程重复、低效,且容易出错（路径记错、输错项目名）。

## 二、目标

提供一个轻量级命令行工具,实现：

- ✅ 一键进入任意项目目录并自动启动 `claude code`
- ✅ 支持 Tab 自动补全项目名（含模糊匹配）
- ✅ 支持列出所有已配置项目
- ✅ 配置简单、无需 GUI、易于维护和移植

## 三、核心功能需求

### 3.1 命令行接口（CLI）

| 命令 | 行为 |
|------|------|
| `fastclaude <project-name>`<br/>或别名 `fcl <project-name>` | 1. 切换到 `<project-name>` 对应的代码目录<br/>2. 自动执行 `claude code` |
| `fastclaude --list`<br/>或 `fcl --list` | 列出所有已配置项目,格式：<br/>`<name> → <path>` |

### 3.2 自动补全（Tab Completion）

- 支持在**任意目录**下使用
- 输入 `fcl us<Tab>` → 自动补全包含 `us` 的项目名（如 `user-service`）
- 支持多候选轮询（按多次 Tab 循环）
- 上下文感知：
  - 若已输入 `--list` 或 `-l`,则不再触发项目名补全
  - 若参数以 `--` 开头,不触发项目补全

### 3.3 配置管理（MVP 阶段）

- **配置文件格式**：JSON
- **默认路径**：
  - Windows: `%APPDATA%\mytool\projects.json`
  - Linux/macOS: `~/.config/mytool/projects.json`
- **手动编辑**：初期不提供 UI 或 CLI 配置命令,用户直接编辑 JSON 文件
- **动态生效**：修改配置后,下次 Tab 即生效,无需重启终端

#### 配置文件示例 (projects.json)

```json
{
  "projects": [
    {
      "name": "user-service",
      "path": "/home/dev/repos/user-service"
    },
    {
      "name": "payment-gateway",
      "path": "D:\\work\\payment-gateway"
    }
  ]
}
```

💡 路径可使用正斜杠 `/`（跨平台兼容）或双反斜杠 `\\`（Windows）

## 四、非功能性需求

| 类别 | 要求 |
|------|------|
| 性能 | Tab 补全响应 < 100ms（20+ 项目） |
| 健壮性 | 配置文件缺失/格式错误时,优雅降级（提示错误,不崩溃） |
| 可移植性 | 支持 Windows / Linux / macOS（通过不同实现） |
| 安装成本 | 无需编译、无需额外运行时（如 Python/Node） |
| 安全性 | 不执行任意代码,仅读取受控配置文件 |

## 五、技术栈建议

⚠️ 本工具需支持跨平台,因此核心逻辑应与 Shell 解耦

### 5.1 推荐架构：Shell 插件 + 可选辅助程序

| 组件 | 说明 | 实现建议 |
|------|------|----------|
| 主命令 (fastclaude) | 核心逻辑：读配置、cd、启动 claude | ✅ 优先用 Shell 脚本实现：<br/>- Windows: PowerShell (.ps1)<br/>- Linux/macOS: Bash/Zsh (.sh) |
| Tab 补全器 | 提供智能补全 | Shell 原生机制：<br/>- PowerShell: `Register-ArgumentCompleter`<br/>- Bash: `complete`<br/>- Zsh: `_arguments` |
| 辅助程序（可选） | 若 Shell 能力不足（如复杂 JSON 解析）,可用 Go/Python 写小工具 | ❌ MVP 阶段不推荐,增加依赖 |

### 5.2 为什么首选 Shell 脚本？

- **零依赖**：PowerShell/Bash 是系统自带
- **深度集成**：能直接操作当前 Shell 环境（如 cd 生效）
- **开发效率高**：改完即用,无需编译
- **符合用户习惯**：开发者熟悉 Shell 配置

📌 **移植策略**：为不同平台提供对应脚本（`fastclaude.ps1` + `fastclaude.sh`）,共享同一份 JSON 配置格式。

## 六、详细实现指南（PowerShell 版 - Windows）

### 6.1 文件结构

```text
fastclaude/
├── fastclaude.ps1          # 主逻辑
├── FASTCLAUDE_README.md    # 安装与配置说明
└── projects.example.json   # 配置模板
```

### 6.2 fastclaude.ps1 核心逻辑

```powershell
# ========================
# FastClaude for PowerShell
# ========================

$script:ConfigPath = "$env:APPDATA\mytool\projects.json"

function Get-MyToolProjects {
    if (!(Test-Path $script:ConfigPath)) { return @() }
    try {
        $data = Get-Content $script:ConfigPath -Raw | ConvertFrom-Json
        if ($data.projects -is [array]) {
            return $data.projects | ForEach-Object { $_.name }
        }
    } catch {
        Write-Warning "⚠️ 配置文件格式错误: $script:ConfigPath"
    }
    return @()
}

function fastclaude {
    param(
        [string]$ProjectName,
        [switch]$List
    )

    # 支持 --list
    if ($List -or $ProjectName -eq '--list') {
        if (!(Test-Path $script:ConfigPath)) {
            Write-Host "❌ 配置文件不存在: $script:ConfigPath" -ForegroundColor Red
            Write-Host "👉 请参考 FASTCLAUDE_README.md 创建配置" -ForegroundColor Yellow
            return
        }
        $data = Get-Content $script:ConfigPath -Raw | ConvertFrom-Json
        Write-Host "📦 已配置项目：" -ForegroundColor Cyan
        foreach ($p in $data.projects) {
            $exists = if (Test-Path $p.path) { '' } else { ' ❌(路径不存在)' }
            Write-Host ("  {0,-25} → {1}{2}" -f $p.name, $p.path, $exists)
        }
        return
    }

    if (!$ProjectName) {
        Write-Host "Usage: fcl <project-name>  or  fcl --list" -ForegroundColor Yellow
        return
    }

    # 查找项目
    $data = Get-Content $script:ConfigPath -Raw | ConvertFrom-Json
    $match = $data.projects | Where-Object { $_.name -eq $ProjectName }
    if (!$match) {
        Write-Error "未找到项目: $ProjectName"
        return
    }

    if (!(Test-Path $match.path)) {
        Write-Error "项目路径不存在: $($match.path)"
        return
    }

    Set-Location $match.path
    & claude code
}

# 创建别名
Set-Alias -Name fcl -Value fastclaude

# 注册 Tab 补全
Register-ArgumentCompleter -CommandName 'fastclaude', 'fcl' -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)

    # 解析已输入参数
    $args = @()
    if ($commandAst -is [System.Management.Automation.Language.CommandAst]) {
        foreach ($elem in $commandAst.CommandElements | Select-Object -Skip 1) {
            if ($elem -is [System.Management.Automation.Language.StringConstantExpressionAst]) {
                $args += $elem.Value
            }
        }
    }

    # 若已输入 --list 或 -l,不补全项目
    if ('--list' -in $args -or '-l' -in $args) { return }

    # 若最后一个参数是选项（--xxx）,不补全
    if ($args.Count -gt 0 -and $args[-1] -match '^--') { return }

    # 动态读取最新项目列表
    $projects = Get-MyToolProjects
    $projects | Where-Object { $_ -like "*$wordToComplete*" } | ForEach-Object {
        [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
    }
}
```

### 6.3 安装步骤（写入 README）

1. 将 `fastclaude.ps1` 放入脚本目录（如 `~/bin`）
2. 编辑 PowerShell 配置文件：
   ```powershell
   notepad $PROFILE
   ```
3. 添加一行：
   ```powershell
   . "$env:USERPROFILE\bin\fastclaude.ps1"
   ```
4. 首次运行需设置执行策略（一次即可）：
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```
5. 重启 PowerShell,使用 `fcl --list` 初始化配置

## 七、Linux/macOS 移植路线图（未来）

| 组件 | 实现方式 |
|------|----------|
| 主命令 | `fastclaude.sh`（Bash 函数） |
| 别名 | `alias fcl=fastclaude` |
| Tab 补全 | Bash: `complete -F _fastclaude fcl`<br/>Zsh: 自定义补全函数 |
| 配置路径 | `~/.config/mytool/projects.json` |

💡 核心逻辑（JSON 解析、路径处理）可用 `jq` + Shell 实现,或统一用 Go 写跨平台 CLI（V2 阶段考虑）

## 八、验收标准

- [ ] `fcl --list` 正确显示所有项目（含路径存在性标记）
- [ ] `fcl <项目名>` 成功进入目录并启动 `claude code`
- [ ] `fcl ab<Tab>` 能补全所有含 `ab` 的项目名
- [ ] 修改 `projects.json` 后,Tab 补全立即反映变更
- [ ] 输入 `fcl --list x<Tab>` 不触发项目补全
- [ ] 配置文件缺失时给出友好提示

## 九、附录：配置文件规范

### 字段：

- **name**：字符串,唯一标识,用于命令行输入和补全
- **path**：字符串,绝对路径（支持 `/` 或 `\\`）

### 约束：

- 项目名不能包含空格（避免 Shell 转义问题）
- 路径必须存在（工具会校验,但补全不校验）

---

✅ 本 PRD 聚焦 MVP,后续可扩展：

- `fcl --add <name> <path>`
- 图形化配置工具
- 支持自定义启动命令（如 `npm run dev`）


### 配置管理

命令/参数描述fcl add <name> <path>非交互式新增一个项目。fcl remove <name>非交互式删除一个项目。

**END OF PRD**
