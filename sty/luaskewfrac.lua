-- luaskewfrac.lua
-- Helper module for luaskewfrac.sty: builds scaled mirror math families
-- (fam + 100) and remaps numerator/denominator noads inside attributed
-- \Uskewed fractions after luamml generates MathML.

local M = {}

M.attr_id = nil
M.cache = {}     -- Memoized scaled font IDs keyed by "<orig_id>@<scaled_sp>"
M.last_sig = nil -- Signature of last prepared (tf0, sf0, ssf0, scale)

-- Load (or retrieve from cache) a copy of math font `orig_id` scaled by
-- `scale` (rounded to nearest sp). Handles both OTF (specification) and TFM
-- (name) math fonts.
local function scaled_font_id(orig_id, scale)
  if not orig_id or orig_id <= 0 then
    return nil
  end
  local orig = font.getfont(orig_id)
  if not orig then
    return nil
  end
  local new_size = math.floor(orig.size * scale + 0.5)
  local key = string.format('%d@%d', orig_id, new_size)
  if M.cache[key] then
    return M.cache[key]
  end
  local spec = (orig.specification and orig.specification.specification) or orig.name
  local tbl = fonts.definers.read(spec, new_size)
  if not tbl then
    return nil
  end
  local fid = font.define(tbl)
  M.cache[key] = fid
  return fid
end

-- Expose Lua font ID `fid` as a global TeX font csname and bind it to math
-- family `target_fam` for `kind` ('text', 'script', or 'scriptscript').
local function assign_family(target_fam, kind, fid)
  local cs = string.format('luaskewfrac@f%d', fid)
  tex.definefont(true, cs, fid)
  tex.sprint(string.format('\\global\\%sfont%d=\\csname %s\\endcsname', kind, target_fam, cs))
end

-- Populate mirror families (fam + 100) with scaled copies of active math
-- families 0..15. LuaTeX updates global \Umath* parameters whenever a math
-- family is assigned, so immediately re-assign family 0 afterwards to lock
-- OTF parameters (SkewedFractionHorizontalGap, VerticalGap, AxisHeight, ...)
-- to the unscaled 100% font.
function M.setup_families(fams, scale, sig)
  if M.last_sig == sig then
    return
  end
  M.last_sig = sig
  for _, entry in ipairs(fams) do
    local fam = entry[1]
    local kinds = { text = entry[2], script = entry[3], scriptscript = entry[4] }
    for kind, fid in pairs(kinds) do
      if fid and fid > 0 then
        local sfid = scaled_font_id(fid, scale)
        if sfid then
          assign_family(fam + 100, kind, sfid)
        end
      end
    end
  end
  tex.sprint('\\global\\textfont0=\\textfont0\\global\\scriptfont0=\\scriptfont0\\global\\scriptscriptfont0=\\scriptscriptfont0')
end

-- Parse TeX-passed "<fam>,<tf>,<sf>,<ssf>;..." list and initialize mirrors.
function M.setup_from_string(famlist, scale, sig)
  if M.last_sig == sig then
    return
  end
  local list = {}
  for s in string.gmatch(famlist, '([^;]+)') do
    local f, t, sc, ss = s:match('(%d+),(%d+),(%d+),(%d+)')
    if f then
      table.insert(list, { tonumber(f), tonumber(t), tonumber(sc), tonumber(ss) })
    end
  end
  M.setup_families(list, scale, sig)
end

-- Recursively remap math character/delimiter families (< 100) to `fam + offset`
-- inside `item` (nucleus, sub, sup, or sub_mlist).
local function scale_field(item, offset)
  if not item then
    return
  end
  local t = node.type(item.id)
  if t == 'math_char' or t == 'math_text_char' then
    if offset > 0 and item.fam and item.fam < 100 then
      item.fam = item.fam + offset
    end
  elseif t == 'delim' then
    if offset > 0 then
      if item.small_fam and item.small_fam > 0 and item.small_fam < 100 then
        item.small_fam = item.small_fam + offset
      end
      if item.large_fam and item.large_fam > 0 and item.large_fam < 100 then
        item.large_fam = item.large_fam + offset
      end
    end
  elseif t == 'sub_mlist' then
    M.walk_list(item.head, offset)
  end
end

-- Walk an mlist. Regular noads preserve `offset` (usually 0) so nested
-- \sfrac calls (e.g. X_{\sfrac{1}{2}} or \frac{\sfrac{1}{2}}{3}) are reached;
-- a \Uskewed fraction noad (middle ~= nil) tagged with M.attr_id > 0 switches
-- `num` and `denom` to `offset = 100` while leaving the middle slash untouched
-- at 100% size in family 0.
function M.walk_list(head, offset)
  for n in node.traverse(head) do
    local t = node.type(n.id)
    if t == 'fraction' then
      local use_off = offset
      if n.middle ~= nil and M.attr_id then
        local a = node.get_attribute(n, M.attr_id)
        if a and a > 0 then
          use_off = 100
        end
      end
      scale_field(n.num, use_off)
      scale_field(n.denom, use_off)
    else
      if n.nucleus then scale_field(n.nucleus, offset) end
      if n.sub then scale_field(n.sub, offset) end
      if n.sup then scale_field(n.sup, offset) end
      if n.degree then scale_field(n.degree, offset) end
      if n.accent then scale_field(n.accent, offset) end
      if n.bot_accent then scale_field(n.bot_accent, offset) end
    end
  end
end

-- Register pre_mlist_to_hlist_filter strictly AFTER luamml so PDF/UA-2
-- MathML sees the original families 0..15 before mirror remapping occurs.
function M.register_callback(attr_name)
  M.attr_id = luatexbase.attributes[attr_name]
  luatexbase.add_to_callback('pre_mlist_to_hlist_filter', function(head, style, penalties)
    M.walk_list(head, 0)
    return head
  end, 'luaskewfrac.scale')
  luatexbase.declare_callback_rule('pre_mlist_to_hlist_filter', 'luaskewfrac.scale', 'after', 'luamml.to_mathml')
  luatexbase.declare_callback_rule('pre_mlist_to_hlist_filter', 'luaskewfrac.scale', 'after', 'luamml.mathflatten')
end

return M
