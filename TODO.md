# FastClaude Roadmap & TODO

> 项目开发路线图和待办事项

## 📋 版本规划

### v1.0.0 ✅ (当前版本)

- [x] 核心功能：`fcl <project>` 一键启动
- [x] 项目列表：`fcl --list`
- [x] 配置管理：`fcl add` / `fcl remove`
- [x] YOLO 模式：`--yolo` / `-y` 跳过权限
- [x] Tab 补全（PowerShell/Bash/Zsh）
- [x] 跨平台支持（Windows/Linux/macOS）
- [x] 一键安装脚本
- [x] 完整文档

---

### v1.1.0 🚧 (下一版本)

#### 高优先级

- [ ] **`fcl --recent` / `fcl -r`** - 显示最近使用的项目
  - 记录每次启动时间
  - 按使用频率/时间排序
  - 显示最近 5-10 个项目

- [ ] **`fcl <project> --resume`** - 恢复上次会话
  - 传递 `--resume` 参数给 Claude Code
  - 继续上次的对话

- [ ] **改进错误提示**
  - 项目名模糊匹配建议（"Did you mean: xxx?"）
  - 更详细的安装诊断

#### 中优先级

- [ ] **`fcl config`** - 配置管理子命令
  - `fcl config path` - 显示配置文件路径
  - `fcl config edit` - 打开配置文件编辑
  - `fcl config backup` - 备份配置
  - `fcl config restore` - 恢复配置

- [ ] **`fcl update <name> <new-path>`** - 直接更新项目路径
  - 比 remove + add 更方便

- [ ] **支持项目别名**
  - 一个项目可以有多个别名
  - `fcl add my-app --alias ma`

#### 低优先级

- [ ] **彩色主题配置**
  - 允许用户自定义输出颜色
  - 支持 NO_COLOR 环境变量

- [ ] **静默模式**
  - `fcl <project> --quiet` 减少输出

---

### v1.2.0 📅 (计划中)

#### 自定义启动命令

- [ ] **`fcl add <name> <path> --cmd <command>`**
  - 支持自定义启动命令
  - 例如：`fcl add webapp ~/app --cmd "npm run dev"`
  - 配置文件格式扩展：
    ```json
    {
      "name": "webapp",
      "path": "~/app",
      "cmd": "npm run dev"
    }
    ```

- [ ] **`fcl <project> --cmd`** - 运行自定义命令而非 Claude
  - `fcl webapp --cmd` 运行配置的 cmd
  - `fcl webapp` 仍然启动 Claude Code

#### 项目分组

- [ ] **项目标签/分组**
  - `fcl add my-app ~/app --group work`
  - `fcl --list --group work` 只显示工作项目
  - `fcl --groups` 列出所有分组

- [ ] **批量操作**
  - `fcl remove --group old` 删除整个分组

---

### v1.3.0 📅 (未来)

#### 包管理器支持

- [ ] **Homebrew (macOS)**
  - 创建 Formula
  - 提交到 homebrew-core 或自建 tap
  - `brew install fastclaude`

- [ ] **Scoop (Windows)**
  - 创建 manifest
  - 提交到 scoop-extras
  - `scoop install fastclaude`

- [ ] **APT/YUM (Linux)**
  - 创建 .deb 和 .rpm 包
  - 考虑 PPA 或 COPR

#### 更多 Shell 支持

- [ ] **Fish Shell**
  - `fastclaude.fish` 主程序
  - Fish 补全函数
  - Fish 安装脚本

- [ ] **Nushell**
  - 评估可行性
  - 基本功能支持

#### 高级功能

- [ ] **项目模板**
  - `fcl init <template>` 从模板创建项目
  - 内置常用模板（Node、Python、Go 等）

- [ ] **工作区支持**
  - 一次打开多个相关项目
  - `fcl workspace frontend backend`

- [ ] **远程项目**
  - 支持 SSH 远程路径
  - `fcl add remote-app user@host:/path`

---

### v2.0.0 🔮 (长期愿景)

#### 架构升级

- [ ] **Go/Rust 重写核心**
  - 单一二进制，无依赖
  - 更快的启动速度
  - 更好的跨平台一致性

- [ ] **插件系统**
  - 允许社区扩展功能
  - 钩子：before_switch, after_launch

#### 集成增强

- [ ] **Claude Code API 集成**
  - 显示项目统计（对话数、token 使用）
  - 项目健康检查

- [ ] **IDE 集成**
  - VS Code 扩展
  - JetBrains 插件

---

## 🐛 已知问题

### 待修复

- [ ] Windows: 路径包含特殊字符时可能出错
- [ ] Linux: 无 jq 时 JSON 解析较慢
- [ ] Zsh: 某些版本补全可能不完整

### 待优化

- [ ] 大量项目（100+）时的性能
- [ ] 配置文件并发写入保护
- [ ] 更好的 Unicode 路径支持

---

## 📝 文档待完善

- [ ] 添加 Demo GIF 到 README
- [ ] 添加更多使用示例
- [ ] 翻译文档（英文版完善）
- [ ] 视频教程
- [ ] FAQ 章节扩充

---

## 🤝 社区建设

- [ ] 设置 GitHub Discussions
- [ ] 创建 Discord/Slack 频道（如果用户增长）
- [ ] 定期发布更新日志
- [ ] 响应 Issue 和 PR

---

## 💡 想法收集

> 这些功能还在考虑中，欢迎反馈

- **交互式项目选择器** - 类似 fzf 的模糊搜索 UI
- **项目健康检查** - 验证所有项目路径是否有效
- **自动发现项目** - 扫描指定目录自动添加项目
- **项目笔记** - 为每个项目添加备注
- **启动统计** - 显示使用频率、总时间等
- **多配置文件** - 支持工作/个人不同配置
- **环境变量** - 每个项目可设置环境变量

---

## 📊 优先级说明

- **高优先级**: 用户频繁请求、影响核心体验
- **中优先级**: 有价值但不紧急
- **低优先级**: 锦上添花的功能

---

## 🙋 如何贡献

1. 查看上面的 TODO 列表
2. 在 Issue 中讨论你想实现的功能
3. 提交 PR 并引用相关 Issue

详见 [CONTRIBUTING.md](CONTRIBUTING.md)

---

## 📅 更新记录

- **2024-11-19**: 初始路线图创建
- 后续更新将在此记录

---

**欢迎提出建议和反馈！** 🚀
