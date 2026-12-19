-- EasyMD 的 Lua 面向对象基座（框架层，不含业务）
--
-- 目标：让 scripts/ 下的模块用同一套写法组织代码，而不是各自拼 metatable。
-- 能力：单继承、构造、方法重写、super 调用、is_a 判定、混入（mixin）、类名打印。
--
-- 用法：
--   local class = require("core.class")
--   class.install()                       -- 可选：注入全局 class / super / is_a
--
--   local Animal = class("Animal")        -- 也可以 class(base, "Dog") 指定父类
--   function Animal:__init(name) self.name = name end
--   function Animal:speak() return self.name .. " 叫了一声" end
--
--   local Dog = class(Animal, "Dog")
--   function Dog:speak() return super(self, "speak") .. "（汪）" end
--
-- 约定：
--   * __init 是构造函数，类表上的其它字段即方法；以 __ 开头的字段视为元信息。
--   * 实例的 metatable 就是类表本身，类表的 __index 指向自己，__base 指向父类。
--   * 不支持多继承；需要复用请用 class.mixin。

local M = {}

-- 根类
local Object = {}
Object.__index = Object
Object.__name = "Object"

function Object:is_a(target)
  return M.is_a(self, target)
end

function Object:class_name()
  local cls = getmetatable(self)
  return cls and cls.__name or "Object"
end

M.Object = Object

local function class_mt(cls)
  return {
    __index = cls.__base,
    __call = function(self, ...) return M.new(self, ...) end,
    __tostring = function(self) return "class<" .. tostring(self.__name) .. ">" end,
  }
end

--- 声明一个类。class("Name") 或 class(Base, "Name")。
function M.class(base, name)
  if type(base) == "string" and name == nil then
    name, base = base, nil
  end

  base = base or Object

  local cls = {}
  cls.__index = cls
  cls.__base = base
  cls.__name = name or "Anonymous"

  setmetatable(cls, class_mt(cls))
  return cls
end

--- 由类创建实例，会自动调用 __init（子类没写构造函数时沿父类链查找）。
function M.new(cls, ...)
  local instance = setmetatable({}, cls)

  local owner = cls
  local init = nil
  while owner and not init do
    init = rawget(owner, "__init")
    owner = owner.__base
  end

  if init then
    init(instance, ...)
  end

  return instance
end

--- 调用父类（或更上层）的同名方法：super(self, "speak", arg1, arg2)。
function M.super(instance, method, ...)
  local cls = getmetatable(instance)
  local base = cls and cls.__base

  while base do
    local fn = rawget(base, method)
    if fn then
      return fn(instance, ...)
    end
    base = base.__base
  end

  error("父类链上找不到方法：" .. tostring(method), 2)
end

--- 类型判定：instance 是否是 target 或其子类的实例。
function M.is_a(instance, target)
  if type(instance) ~= "table" or type(target) ~= "table" then
    return false
  end

  local cls = getmetatable(instance)
  while cls do
    if cls == target then
      return true
    end
    cls = cls.__base
  end

  return false
end

--- 把若干表（mixin）里的字段并进类，已存在的字段不覆盖。
function M.mixin(cls, ...)
  for i = 1, select("#", ...) do
    local source = select(i, ...)
    if type(source) == "table" then
      for key, value in pairs(source) do
        if rawget(cls, key) == nil then
          cls[key] = value
        end
      end
    end
  end
  return cls
end

--- 判断某张表是否是一个类（由 class 声明而来）。
function M.is_class(value)
  if type(value) ~= "table" then
    return false
  end
  local mt = getmetatable(value)
  return type(mt) == "table" and mt.__call ~= nil and rawget(value, "__index") == value
end

--- 注入全局：class(...) / super(...) / is_a(...)。
function M.install()
  _G.class = M.class
  _G.super = M.super
  _G.is_a = M.is_a
  _G.is_class = M.is_class
end

-- 让模块本身可直接当函数用：class("Animal") 等价于 class.class("Animal")。
setmetatable(M, {
  __call = function(_, base, name) return M.class(base, name) end,
})

return M
