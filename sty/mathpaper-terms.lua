-- mathpaper-terms.lua
-- General O(1) lookup, cooldown tracking, and validation for \term and \thm links.

local M = {}

M.mode = "norm" -- "norm" | "all" | "off"
M.section_id = 0
M.scope_id = 0
M.defined = { def = {}, thm = {} }
M.used = { def = {}, thm = {} }
M.def_sec = {}
M.last_scope = {}
M.clickable = {}
M.default_clickable = true

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

function M.norm_key(s)
  s = trim(s):lower()
  s = s:gsub("[%s~]+", "-")
  return s
end

function M.resolve_key(raw_key, fallback)
  raw_key = trim(raw_key or "")
  if raw_key ~= "" then
    return raw_key
  end
  return M.norm_key(fallback or "")
end

function M.set_mode(mode)
  if mode == "norm" or mode == "all" or mode == "off" then
    M.mode = mode
  else
    M.mode = "norm"
  end
end

function M.next_section()
  M.section_id = M.section_id + 1
  M.scope_id = M.scope_id + 1
end

function M.next_scope()
  M.scope_id = M.scope_id + 1
end

function M.set_clickable(key, flag)
  local norm = M.norm_key(key or "")
  if norm ~= "" then
    M.clickable[norm] = not not flag
  end
end

function M.load_map(modname)
  modname = trim(modname or "")
  if modname == "" then
    return
  end
  local tbl = require(modname)
  if type(tbl) ~= "table" then
    return
  end
  if type(tbl.clickable) == "table" then
    for k, v in pairs(tbl.clickable) do
      if type(k) == "string" and type(v) == "boolean" then
        M.clickable[k] = v
      end
    end
    if tbl.default ~= nil then
      M.default_clickable = not not tbl.default
    end
  else
    for k, v in pairs(tbl) do
      if type(k) == "string" and type(v) == "boolean" then
        M.clickable[k] = v
      end
    end
  end
end

function M.is_clickable(key)
  local v = M.clickable[key]
  if v ~= nil then
    return v
  end
  return M.default_clickable
end

function M.register_def(kind, raw_key, fallback)
  local key = M.resolve_key(raw_key, fallback)
  M.defined[kind][key] = true
  local target = kind .. ":" .. key
  M.def_sec[target] = M.section_id
  tex.sprint(-2, target)
end

function M.decide_link(kind, raw_key, fallback)
  local key = M.resolve_key(raw_key, fallback)
  M.used[kind][key] = true
  if M.mode == "off" then
    return
  end
  local target = kind .. ":" .. key
  if M.def_sec[target] == M.section_id then
    return
  end
  if M.mode ~= "all" then
    if kind == "def" and not M.is_clickable(key) then
      return
    end
    if M.last_scope[target] == M.scope_id then
      return
    end
    M.last_scope[target] = M.scope_id
  end
  tex.sprint(-2, target)
end

function M.report_missing()
  local missing = {}
  for _, kind in ipairs({ "def", "thm" }) do
    for key, _ in pairs(M.used[kind]) do
      if not M.defined[kind][key] then
        table.insert(missing, kind .. ":" .. key)
      end
    end
  end
  table.sort(missing)
  if #missing > 0 then
    tex.sprint(string.format(
      "\\PackageWarningNoLine{mathpaper-terms}{Undefined term/theorem link key(s): %s}",
      table.concat(missing, ", ")
    ))
  end
end

return M
