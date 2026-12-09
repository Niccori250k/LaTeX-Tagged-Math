-- luaskewfrac.lua
-- Helper module for luaskewfrac.sty: scales numerator and denominator fields of
-- attributed \Uskewed fractions via pdf_setmatrix without allocating extra math
-- font families, running strictly after luamml generates MathML.

local M = {}

M.attr_id = nil

local SUB_FIELDS = { 'nucleus', 'sub', 'sup', 'degree', 'accent', 'bot_accent' }
local CHOICE_FIELDS = {
  { 'display', 'display' },
  { 'text', 'text' },
  { 'script', 'script' },
  { 'scriptscript', 'scriptscript' },
}

-- Typeset mlist `field` at 100% style, wrap the packed hlist in a pdf_save /
-- pdf_setmatrix / pdf_restore transform with zero inner width so save and
-- restore occur at the same horizontal point, and return a sub_box with the
-- scaled dimensions.
local function scale_field(field, style, penalties, scale)
  if not field or node.type(field.id) ~= 'sub_mlist' then
    return field
  end
  local mlist = field.head
  field.head = nil
  node.free(field)
  if not mlist then
    return nil
  end
  local h = node.mlist_to_hlist(mlist, style, penalties)
  local inner = node.hpack(h)
  local w, ht, dp = inner.width, inner.height, inner.depth
  inner.width = 0
  local save = node.new('whatsit', 'pdf_save')
  local mat = node.new('whatsit', 'pdf_setmatrix')
  mat.data = string.format('%.6g 0 0 %.6g', scale, scale)
  local rest = node.new('whatsit', 'pdf_restore')
  save.next = mat
  mat.next = inner
  inner.next = rest
  node.slide(save)
  local outer = node.new('hlist')
  outer.dir = inner.dir
  outer.head = save
  outer.width = math.floor(w * scale + 0.5)
  outer.height = math.floor(ht * scale + 0.5)
  outer.depth = math.floor(dp * scale + 0.5)
  local sb = node.new('sub_box')
  sb.head = outer
  return sb
end

-- Recursively walk an mlist in the current TeX math style, converting inner
-- attributed \Uskewed fractions before enclosing ones so nested \sfrac calls
-- compose cleanly.
function M.walk_list(head, style, penalties)
  local cur_style = style
  for n in node.traverse(head) do
    local t = node.type(n.id)
    if t == 'style' then
      cur_style = n.style
    elseif t == 'fraction' then
      local a = (n.middle ~= nil and M.attr_id) and node.get_attribute(n, M.attr_id)
      if n.num and node.type(n.num.id) == 'sub_mlist' then
        M.walk_list(n.num.head, cur_style, penalties)
      end
      if n.denom and node.type(n.denom.id) == 'sub_mlist' then
        M.walk_list(n.denom.head, cur_style, penalties)
      end
      if a and a > 0 and a ~= 10000 then
        local scale = a / 10000
        n.num = scale_field(n.num, cur_style, penalties, scale)
        n.denom = scale_field(n.denom, cur_style, penalties, scale)
      end
    elseif t == 'choice' then
      for _, entry in ipairs(CHOICE_FIELDS) do
        local sub = n[entry[1]]
        if sub then
          M.walk_list(sub, entry[2], penalties)
        end
      end
    else
      for _, fname in ipairs(SUB_FIELDS) do
        local f = n[fname]
        if f and node.type(f.id) == 'sub_mlist' then
          M.walk_list(f.head, cur_style, penalties)
        end
      end
    end
  end
end

-- Register pre_mlist_to_hlist_filter strictly AFTER luamml so PDF/UA-2
-- MathML sees the unmodified noad tree before pdf_setmatrix wrapping occurs.
function M.register_callback(attr_name)
  M.attr_id = luatexbase.attributes[attr_name]
  luatexbase.add_to_callback('pre_mlist_to_hlist_filter', function(head, style, penalties)
    M.walk_list(head, style, penalties)
    return head
  end, 'luaskewfrac.scale')
  luatexbase.declare_callback_rule('pre_mlist_to_hlist_filter', 'luaskewfrac.scale', 'after', 'luamml.to_mathml')
  luatexbase.declare_callback_rule('pre_mlist_to_hlist_filter', 'luaskewfrac.scale', 'after', 'luamml.mathflatten')
end

return M
