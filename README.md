# EasyMD · Release（Windows x64 发布包）

EasyMD 是一个开源的、以 Markdown 为原生格式的本地文档工作台：打开就能读、能改、能导出，重内容轻配置。
本仓库只放**可直接运行的发包**，源码在 [EricDon23/EasyMD](https://github.com/EricDon23/EasyMD)。

## 运行要求

| 项 | 要求 |
| --- | --- |
| 系统 | Windows 10 / 11，64 位 |
| 运行时 | **不需要**装 .NET —— 这是自包含单文件发布（self-contained single-file） |
| 首次启动 | 约 2–5 秒（要把内嵌的运行时解出来到临时目录） |

## 怎么运行

1. 整个仓库下载到本地（`Code → Download ZIP`），解压；
2. 保持目录结构不变，**`EasyMD.Desktop.exe`、`data\`、`scripts\` 必须在同一层**；
3. 双击 `EasyMD.Desktop.exe`。

`data\` 是内置数据表（键位、欢迎文案、语言规则、HTML 颜色），`scripts\` 是 Lua 扩展（应用入口、Mermaid 画布等）。
删掉这两个目录程序仍能启动，但会丢键位与扩展功能；单独把 exe 拷走同理。

## 校验

| 项 | 值 |
| --- | --- |
| 文件 | `EasyMD.Desktop.exe` |
| 大小 | 103,695,857 字节（98.9 MB） |
| SHA256 | `D469DF4D9AABA2EF32C6E7D1750C4F60019A3D71DA57518ABE336ACAA8454965` |
| 构建 | Release / win-x64 / self-contained / single-file，2026-12-18 18:17 |
| 对应源码提交 | `b22291b`（工具栏与标签栏换位） |

PowerShell 校验：

```powershell
Get-FileHash .\EasyMD.Desktop.exe -Algorithm SHA256
```

## 首次运行会写什么

- `%APPDATA%\EasyMD\config.json`：窗口位置、最近文件、面板宽度、视图模式等；删掉即恢复默认（也可用 `Ctrl+Alt+0` 重置面板布局）；
- exe 同目录的 `DOCx\EasyMD-运行日志-<时间戳>.docx`：本次会话的运行日志，可随手删。

## 功能一览（这一版）

- Markdown 编辑 / 实时预览 / 大纲，三栏可拖宽、可折叠、可独占、可设置预设布局；
- 工作区窗格可新增（多预览、多大纲）、关闭、拖动重排；标题栏 `⇱` 把窗格整块浮成独立窗口，关窗即停靠回原位；
- 统一命令卡：文件操作、撤销重做、查找、字数、导出 HTML、日志，以及文字 / 标题 / 段落 / 插入 / HTML 标签样式组；
- 代码检查与运行（C#、Java、Python、C/C++、Lua 等，缺编译器时只做结构检查）；
- Lua 扩展宿主、Mermaid 画布、图片插入（自动复制到文档旁 `assets\`）。

## 已知限制

- 窗格浮动是**会话级**状态，重启回到主窗口布局；浮窗拖到主窗边缘不会自动吸附（还没有完整停靠系统）；
- 工作区目前是左右分列，没有上下分割 / 嵌套网格；
- 编辑器内不做输入时语法高亮，着色只在预览侧。

## 许可

MIT，见 [LICENSE](LICENSE)。
