-- EasyMD 内置 SDK
--
-- 作用：把 C# 注入的 em 表收敛成一组稳定的函数，插件只依赖 sdk，不直接散落调用 em。
-- 这里是「脚本调用 C# 核心实现」的唯一入口层，后续新增能力先加在 em 上，再加到 sdk 上。
-- 两类 Lua（features/ 功能、scripts/ 脚本）都通过这里调 C# 核心能力与 SDK。

local sdk = {}

sdk.version = em.version

function sdk.log(message)
  em.log(tostring(message))
end

function sdk.notify(message, kind)
  em.notify(tostring(message), kind or "info")
end

-- 注册命令：spec = { id, title, group, shortcut, order, toolbar, requires_document, run }
function sdk.command(spec)
  em.command.register(spec)
end

function sdk.invoke(id)
  return em.command.invoke(id)
end

function sdk.on_doc_changed(handler)
  em.doc.on_changed(handler)
end

function sdk.status(slot, text)
  em.status.set(slot, tostring(text))
end

sdk.ui = {
  title = function(value) em.ui.title(value) end,
  mode = function(value) em.ui.mode(value) end,
  theme = function(value) em.ui.theme(value) end,
  font_size = function(value) em.ui.font_size(value) end,
  pane = function(id, visible) em.ui.pane(id, visible) end,
  about = function(text) em.ui.about(text) end,
  -- 打开 Mermaid 画布窗口（非模态，窗口自己负责导出与插入，不阻塞脚本）
  mermaid = function() em.ui.mermaid() end,
}

sdk.doc = {
  text = function() return em.doc.text() end,
  set = function(text) em.doc.set(text) end,
  path = function() return em.doc.path() end,
  dirty = function() return em.doc.dirty() end,
  lines = function() return em.doc.lines() end,
  open = function(path) return em.doc.open(path) end,
  save = function(path) return em.doc.save(path) end,
  new = function() em.doc.new() end,
  -- 在当前光标/选区处插入文本；没有打开的文档时返回 false 且不抛错
  insert = function(text) return em.doc.insert(text) end,
  -- 导出独立 HTML（样式内联，离线可打开）；dark 为 true 时用深色配色。返回写入路径。
  export_html = function(path, dark) return em.doc.export_html(path, dark == true) end,
  -- 打包为 .emd 归档；base_dir 缺省取当前文档所在目录。返回写入路径。
  export_emd = function(path, base_dir) return em.doc.export_emd(path, base_dir) end,
  -- 导入 .emd：安全校验后落盘并打开还原的文档。target 缺省时与归档同目录同名 .md。
  import_emd = function(path, target) return em.doc.import_emd(path, target) end,
}

-- C# 核心能力：文本统计 / 配置 / 时间 / JSON / 文件 / 渲染
sdk.text = {
  chars = function(text) return em.text.chars(text) end,
  words = function(text) return em.text.words(text) end,
  lines = function(text) return em.text.lines(text) end,
  -- 一次拿全，返回 { chars=, words=, lines= }
  stats = function(text)
    return { chars = em.text.chars(text), words = em.text.words(text), lines = em.text.lines(text) }
  end,
}

sdk.config = {
  get = function(key) return em.config.get(key) end,
  set = function(key, value) em.config.set(key, value) end,
  all = function() return em.config.all() end,
}

sdk.time = {
  now = function() return em.time.now() end,
}

sdk.json = {
  encode = function(value) return em.json.encode(value) end,
  decode = function(json) return em.json.decode(json) end,
}

sdk.fs = {
  read = function(path) return em.fs.read(path) end,
  write = function(path, text, encoding) return em.fs.write(path, text, encoding) end,
  exists = function(path) return em.fs.exists(path) end,
}

sdk.render = {
  request = function() em.render.request() end,
  html = function(text) return em.render.html(text) end,
  outline = function(text) return em.render.outline(text) end,
}

sdk.shell = {
  app_data = function() return em.shell.app_data() end,
  open_dialog = function(filter, title) return em.shell.open_dialog(filter, title) end,
  save_dialog = function(name, filter, title) return em.shell.save_dialog(name, filter, title) end,
  open_url = function(url) em.shell.open_url(url) end,
  reload = function() em.shell.reload() end,
}

sdk.modules = {
  scan = function() return em.modules.scan() end,
  exists = function(id) return em.modules.exists(id) end,
  -- 宿主侧完成逐个 try/catch，返回 { {id=, ok=, error=}, ... }
  load_all = function() return em.modules.load_all() end,
  -- 单个模块正常加载（失败时会抛出 Lua 错误，由调用方决定怎么处理）
  load = function(id) return require(id) end,
  reload = function() em.modules.reload() end,
}

-- 两类 Lua 的扫描与运行：功能 Lua 常驻，脚本 Lua 按需
sdk.scripts = {
  scan_features = function() return em.scripts.scan_features() end,
  scan_scripts = function() return em.scripts.scan_scripts() end,
  -- 返回 { {id=, category=}, ... }
  scan_all = function() return em.scripts.scan_all() end,
  -- 加载全部功能 Lua（features/），返回 { {id=, ok=, error=}, ... }
  load_features = function() return em.scripts.load_features() end,
  load = function(id) return em.scripts.load(id) end,
  -- 加载模块并调用其 run() 函数（若存在）
  run = function(id) em.scripts.run(id) end,
}

return sdk
