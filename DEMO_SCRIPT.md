# FastClaude Demo 录制指南

> 用于创建 README 中展示的 Demo GIF

## 🎬 方案选择

| 平台 | 推荐方案 | 备选方案 |
|------|---------|---------|
| **Windows** | ScreenToGif | Terminalizer |
| **macOS** | VHS | QuickTime + ffmpeg |
| **Linux** | VHS | Terminalizer |

---

## 🪟 Windows 方案：ScreenToGif（推荐）

### 安装

下载：https://www.screentogif.com/

或使用包管理器：
```powershell
# Scoop
scoop install screentogif

# Chocolatey
choco install screentogif
```

### 使用步骤

1. 打开 ScreenToGif
2. 点击"录像机"
3. 调整录制框到终端窗口大小（约 800x500）
4. 按 F7 开始录制
5. 执行 Demo 命令（见下方脚本）
6. 按 F8 停止录制
7. 在编辑器中调整（删除多余帧、调速度）
8. 保存为 GIF

### 优点

- ✅ 完全图形化，无需命令行
- ✅ 内置 GIF 编辑器
- ✅ 可以逐帧编辑
- ✅ 直接优化文件大小

---

## 🍎 macOS/Linux 方案：VHS

### 安装 VHS

**macOS:**
```bash
brew install vhs ffmpeg
```

**Linux:**
```bash
# Ubuntu/Debian
sudo apt install ffmpeg
go install github.com/charmbracelet/vhs@latest

# 或见 https://github.com/charmbracelet/vhs#installation
```

### 运行录制

```bash
cd fast-claude
vhs demo.tape
```

这会生成 `demo.gif` 文件。

### 自定义

编辑 `demo.tape` 修改：
- `Output demo.gif` - 输出文件名
- `Set FontSize 14` - 字体大小
- `Set Width 800` - 宽度
- `Set Height 500` - 高度
- `Set Theme "Dracula"` - 主题

---

## 🎬 备选方案：Terminalizer（跨平台）

```bash
# 安装（需要 Node.js）
npm install -g terminalizer

# 录制
terminalizer record demo

# 生成 GIF
terminalizer render demo
```

---

## 🎬 通用方案：手动屏幕录制

### 准备工作

1. **清空测试环境**
   ```powershell
   # 备份现有配置
   Copy-Item "$env:APPDATA\fastclaude\projects.json" "backup.json"

   # 创建空配置
   '{"projects":[]}' | Out-File "$env:APPDATA\fastclaude\projects.json"
   ```

2. **打开录制软件**
   - Windows: `Win + G` (Xbox Game Bar) 或 OBS
   - macOS: QuickTime Player → File → New Screen Recording
   - Linux: OBS 或 SimpleScreenRecorder

3. **调整终端窗口**
   - 使用较大的字体（14-16pt）
   - 窗口大小约 800x500
   - 深色主题效果最好

### 录制步骤

**按以下顺序执行命令：**

```powershell
# === 步骤 1：显示帮助 ===
# 暂停 1 秒，让观众看清
fcl

# === 步骤 2：查看空列表 ===
fcl --list

# === 步骤 3：添加项目 ===
fcl add frontend D:\work\frontend
fcl add backend D:\work\backend
fcl add mobile D:\work\mobile

# === 步骤 4：查看项目列表 ===
fcl --list

# === 步骤 5：演示 Tab 补全 ===
# 输入 "fcl fro" 然后按 Tab
fcl fro[TAB]
# 按 Ctrl+C 取消

# === 步骤 6：启动项目 ===
fcl frontend
# 等待 Claude Code 启动，然后按 Ctrl+C 退出

# === 步骤 7：演示 YOLO 模式 ===
fcl backend --yolo
# 等待启动，然后退出
```

### 录制技巧

1. **每条命令后暂停 1-2 秒**
   - 让观众看清输出

2. **打字速度**
   - 不要太快，让人能看清
   - 每个字符间隔约 0.1 秒

3. **突出重点**
   - Tab 补全时故意暂停
   - 颜色输出时多停留

4. **时长控制**
   - 整个 Demo 控制在 30-60 秒
   - GitHub README 中的 GIF 不宜太长

### 后期处理

1. **转换为 GIF**
   ```bash
   # 使用 ffmpeg
   ffmpeg -i demo.mp4 -vf "fps=10,scale=800:-1" -loop 0 demo.gif

   # 或使用在线工具
   # https://ezgif.com/video-to-gif
   ```

2. **优化 GIF 大小**
   ```bash
   # 使用 gifsicle
   gifsicle -O3 --colors 256 demo.gif -o demo-optimized.gif
   ```

3. **理想大小**
   - 文件大小：< 5MB
   - 尺寸：800x500 左右
   - 帧率：10-15 fps

---

## 📝 演示脚本（详细版）

### 场景设定

"一个开发者需要在多个项目间快速切换并启动 Claude Code"

### 完整脚本

```
[0:00] 显示标题
输入: # FastClaude Demo
等待: 1秒

[0:02] 显示帮助
输入: fcl
等待: 2秒
说明: 展示所有可用命令

[0:05] 查看空列表
输入: fcl --list
等待: 2秒
说明: 显示"No projects configured"

[0:08] 添加第一个项目
输入: fcl add frontend D:\work\frontend
等待: 1秒
说明: 绿色的 [OK] 提示

[0:10] 添加第二个项目
输入: fcl add backend D:\work\backend
等待: 1秒

[0:12] 添加第三个项目
输入: fcl add mobile D:\work\mobile
等待: 1秒

[0:14] 查看项目列表
输入: fcl --list
等待: 3秒
说明: 展示三个项目，都有绿色 [OK]

[0:18] 演示 Tab 补全
输入: fcl fro (按 Tab)
等待: 2秒
说明: 自动补全为 frontend
按 Ctrl+C 取消

[0:21] 启动项目
输入: fcl frontend
等待: 3秒
说明: 显示启动信息，Claude Code 开始加载

[0:25] 演示 YOLO 模式
输入: fcl backend --yolo
等待: 3秒
说明: 显示黄色的 "Mode: YOLO" 提示

[0:30] 结束
显示: That's it! Fast and simple.
```

---

## 📤 添加到 README

录制完成后，将 GIF 添加到 README.md 开头：

```markdown
# FastClaude

> 多仓库快速启动 Claude Code 工具

![FastClaude Demo](demo.gif)

## 功能特性
...
```

或者使用 HTML 控制大小：

```markdown
<p align="center">
  <img src="demo.gif" alt="FastClaude Demo" width="600">
</p>
```

---

## 🎯 好的 Demo GIF 特点

1. ✅ **简洁** - 30-60 秒，不要太长
2. ✅ **清晰** - 字体够大，深色主题
3. ✅ **流畅** - 适当的暂停，不要太快
4. ✅ **完整** - 展示核心功能
5. ✅ **小巧** - 文件 < 5MB

---

## 💡 示例参考

优秀的终端 Demo GIF 示例：
- [fzf](https://github.com/junegunn/fzf)
- [ripgrep](https://github.com/BurntSushi/ripgrep)
- [bat](https://github.com/sharkdp/bat)
- [zoxide](https://github.com/ajeetdsouza/zoxide)

可以参考这些项目的 Demo 风格！

---

**祝录制顺利！** 🎬
