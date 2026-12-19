-- Mermaid 画布扩展
--
-- 作用：往「插入」命令组挂一个 Mermaid 入口，并注册同名命令，让按钮、菜单、
--       快捷键三条入口全部走同一条 Lua 命令。
-- 说明：画布窗口由 C# 打开，窗口内部负责「导出 → 插入正文」，
--       所以这里只做一次调用，不等待窗口关闭，也不参与排版逻辑。

local sdk = require("sdk")

local function open_canvas()
  sdk.ui.mermaid()
  sdk.status("right", "Mermaid 画布：拖图标画流程，导出后插入正文")
end

sdk.command({
  id = "insert.mermaid",
  title = "Mermaid 图…",
  group = "插入",
  shortcut = "Ctrl+Alt+G",
  -- 按钮由命令卡静态绘制，这里不再重复生成工具栏按钮
  toolbar = false,
  requires_document = false,
  run = open_canvas,
})

-- 画布直接生成了带围栏的文本，这里补一个纯文本插入的辅助命令，
-- 方便脚本把 .mmd 片段塞进正文（例如从外部工具复制过来的图）。
sdk.command({
  id = "insert.mermaid.text",
  title = "插入 Mermaid 文本…",
  group = "插入",
  toolbar = false,
  requires_document = true,
  run = function()
    local text = sdk.doc.text()
    if text == nil then
      sdk.notify("先打开一个文档", "warn")
      return
    end

    local block = table.concat({
      "```mermaid",
      "flowchart TD",
      "    a[\"开始\"] --> b[\"结束\"]",
      "```",
    }, "\n")

    if sdk.doc.insert("\n" .. block .. "\n") then
      sdk.status("right", "已插入 Mermaid 模板，可直接改文字")
    else
      sdk.notify("插入失败：当前没有可编辑文档", "warn")
    end
  end,
})

sdk.log("Mermaid 扩展已加载：insert.mermaid（Ctrl+Alt+G）")
