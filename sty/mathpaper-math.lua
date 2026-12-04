-- mathpaper-math.lua
-- Single-pass LuaTeX mlist measurement for extensible math arrows
-- (\overto, \overfrom, \overinto in mathpaper-math.sty).
-- Measures each attributed \Uoverdelimiter radical's label in its actual
-- script style after luamml finishes generating MathML, widening n.width
-- when the label + padding exceeds the TeX-supplied minimum width.

local M = {}

M.attr_id = nil

local id_noad           = node.id('noad')
local id_radical        = node.id('radical')
local id_fraction       = node.id('fraction')
local id_accent         = node.id('accent')
local id_choice         = node.id('choice')
local id_sub_mlist      = node.id('sub_mlist')
local id_sub_box        = node.id('sub_box')
local id_math_char      = node.id('math_char')
local id_math_text_char = node.id('math_text_char')
local id_style          = node.id('style')

-- Style assigned by TeX to the superscript of \Uoverdelimiter in `style`.
local SCRIPT_OF = {
  display             = 'script',
  crampeddisplay      = 'script',
  text                = 'script',
  crampedtext         = 'script',
  script              = 'scriptscript',
  crampedscript       = 'scriptscript',
  scriptscript        = 'scriptscript',
  crampedscriptscript = 'scriptscript',
}

local function script_of(style)
  return SCRIPT_OF[style] or 'script'
end

-- Horizontal padding (~0.8em in the active math style) around the label.
local function pad_for_style(style)
  local base = tex.sp('1em')
  local scale = 1.0
  if style == 'script' or style == 'crampedscript' then
    scale = 0.7
  elseif style == 'scriptscript' or style == 'crampedscriptscript' then
    scale = 0.5
  end
  return math.floor(0.8 * scale * base + 0.5)
end

-- Measure an mlist kernel node in `style` via direct engine conversion
-- (bypassing pre_mlist_to_hlist_filter so luamml is not re-entered).
local function measure_kernel(kernel, style)
  if not kernel then
    return 0
  end
  local kid = kernel.id
  if kid == id_sub_box then
    return (kernel.head and kernel.head.width) or 0
  elseif kid == id_sub_mlist then
    if not kernel.head then
      return 0
    end
    local copy = node.copy_list(kernel.head)
    local h = node.mlist_to_hlist(copy, style, false)
    local w = node.dimensions(h)
    node.flush_list(h)
    return w or 0
  elseif kid == id_math_char or kid == id_math_text_char then
    local tmp = node.new(id_noad)
    tmp.nucleus = node.copy(kernel)
    local h = node.mlist_to_hlist(tmp, style, false)
    local w = node.dimensions(h)
    node.flush_list(h)
    return w or 0
  end
  return 0
end

local walk_list

local function walk_field(item, style)
  if item and item.id == id_sub_mlist and item.head then
    walk_list(item.head, style)
  end
end

-- Walk an mlist, tracking style switches and resizing attributed
-- \Uoverdelimiter radical noads (inner-first so nested arrows compose).
walk_list = function(head, cur_style)
  for n in node.traverse(head) do
    local nid = n.id
    if nid == id_style then
      cur_style = n.style
    elseif nid == id_choice then
      if n.display then walk_list(n.display, 'display') end
      if n.text then walk_list(n.text, 'text') end
      if n.script then walk_list(n.script, 'script') end
      if n.scriptscript then walk_list(n.scriptscript, 'scriptscript') end
    elseif nid == id_fraction then
      walk_field(n.num, cur_style)
      walk_field(n.denom, cur_style)
    else
      if n.nucleus then
        local inner_style = (nid == id_radical) and script_of(cur_style) or cur_style
        walk_field(n.nucleus, inner_style)
      end
      if n.sub then walk_field(n.sub, script_of(cur_style)) end
      if n.sup then walk_field(n.sup, script_of(cur_style)) end
      if n.degree then walk_field(n.degree, 'scriptscript') end

      if nid == id_radical and M.attr_id and node.get_attribute(n, M.attr_id) == 1 then
        local w = measure_kernel(n.nucleus, script_of(cur_style))
        local req = w + pad_for_style(cur_style)
        if req > (n.width or 0) then
          n.width = req
        end
      end
    end
  end
end

-- Register pre_mlist_to_hlist_filter strictly AFTER luamml so MathML
-- conversion and flattening finish before temporary measuring runs.
function M.register_callback(attr_name)
  M.attr_id = luatexbase.attributes[attr_name]
  luatexbase.add_to_callback('pre_mlist_to_hlist_filter', function(head, style, penalties)
    walk_list(head, style)
    return head
  end, 'mathpaper.overarrow')
  luatexbase.declare_callback_rule('pre_mlist_to_hlist_filter', 'mathpaper.overarrow', 'after', 'luamml.to_mathml')
  luatexbase.declare_callback_rule('pre_mlist_to_hlist_filter', 'mathpaper.overarrow', 'after', 'luamml.mathflatten')
end

return M
