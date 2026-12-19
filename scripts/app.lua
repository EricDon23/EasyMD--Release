-- EasyMD 应用层入口（框架骨架）
--
-- 调用链（与 docs/01-架构.md 一致）：
--   C# 主循环 → LuaHost.Start → 执行本文件 → require("sdk") → sdk.modules.load_all()
--   → C# 扫描并逐个加载 scripts/modules/ → 模块内通过 sdk 调用 C# 能力
--   → C# 再把结果反映到界面（命令栏/状态栏/面板）。
--
-- 本文件只负责「引导 + 汇总」，不含任何业务功能。
-- 改 scripts/ 下任意 .lua 都会触发热重载；失败自动回滚到上一版。
--
-- 注意：模块加载的容错在 C# 侧完成，不要在 Lua 里写 pcall(require, id) 的循环
-- （MoonSharp 在「pcall 包住 require、require 内再执行一段 Lua」时会寄存器错位）。

local sdk = require("sdk")
local class = require("core.class")

-- 面向对象的基座放到全局，模块脚本可以直接 class(...) 使用。
class.install()

-- 注意：这里报的是**脚本真正被加载的目录**（源码仓库或随包目录），
-- 不是 em.shell.app_data()（配置/日志/缓存所在），两者混用会把排障引到错的地方。
sdk.log("app.lua 启动，scripts 目录：" .. em.shell.scripts_dir())

-- C# 主线扫描采集三类 Lua：功能 / 脚本 / 通用模块
local all = sdk.scripts.scan_all()
local features, scripts, modules = 0, 0, 0
for i = 1, #all do
  local item = all[i]
  if item.category == "features" then
    features = features + 1
  elseif item.category == "scripts" then
    scripts = scripts + 1
  elseif item.category == "modules" then
    modules = modules + 1
  end
end

-- 通用模块随启动加载；功能 Lua 也在这一步挂到界面上；脚本 Lua 按需 run
local results = sdk.modules.load_all()
local loaded, failed = 0, 0

for i = 1, #results do
  local item = results[i]
  if item.ok then
    loaded = loaded + 1
  else
    failed = failed + 1
    sdk.log("模块加载失败：" .. tostring(item.id) .. " → " .. tostring(item.error))
  end
end

-- 功能 Lua：注册命令、挂菜单/按钮/快捷键。C# 侧逐个 try/catch，
-- 一个扩展写坏只记一条日志，不会连带其它扩展一起失效。
local features_ok, features_failed = 0, 0
local feature_results = sdk.scripts.load_features()

for i = 1, #feature_results do
  local item = feature_results[i]
  if item.ok then
    features_ok = features_ok + 1
  else
    features_failed = features_failed + 1
    sdk.log("功能加载失败：" .. tostring(item.id) .. " → " .. tostring(item.error))
  end
end

-- 技术计数走 scripts 槽位：界面把它渲染成状态栏最右的小字，
-- 主位留给文档信息（路径 / 字数 / 编码 / 保存状态）。
-- 状态栏只报「功能 / 脚本 / 模块」三个数；失败数非零才追加，避免平时一堆 0 占地方。
local summary = string.format("功能 %d · 脚本 %d · 模块 %d", features_ok, scripts, modules)
local total_failed = features_failed + failed
if total_failed > 0 then
  summary = summary .. string.format(" · 失败 %d", total_failed)
end

sdk.status("scripts", summary)
sdk.log(string.format("Lua 汇总：功能 %d / 脚本 %d / 模块 %d，功能加载 %d 失败 %d，模块加载成功 %d 失败 %d",
  features, scripts, modules, features_ok, features_failed, loaded, failed))
