-- tikzalignon.lua
-- Helper module for tikzalignon.sty: locates nodes marked with the
-- \AlignTarget LuaTeX attribute inside a finalized \pgfnodeparttextbox and
-- shifts the TikZ node horizontally so the marked span's center aligns with
-- the node's target coordinate in a single pass.

local M = {}

local id_hlist = node.id('hlist')
local id_vlist = node.id('vlist')
local id_glyph = node.id('glyph')
local id_rule  = node.id('rule')
local id_disc  = node.id('disc')
local RUNNING  = -1073741824 -- TeX null_flag (-2^30) for running rule dimensions

-- Return the horizontal shift (in sp) needed to center the bounding span of
-- all glyphs/rules carrying `attr_id == 1` inside `tex.box[boxnum]`.
function M.compute_shift(boxnum, attr_id)
  local box = tex.box[boxnum]
  if not box or not box.head then
    return 0
  end

  local min_x, max_x = nil, nil

  local function mark(x0, x1)
    if x1 < x0 then
      x0, x1 = x1, x0
    end
    if not min_x or x0 < min_x then min_x = x0 end
    if not max_x or x1 > max_x then max_x = x1 end
  end

  local function disc_has_attr(d)
    local rep = d.replace
    while rep do
      if (rep.id == id_glyph or rep.id == id_rule) and node.get_attribute(rep, attr_id) == 1 then
        return true
      end
      rep = rep.next
    end
    return false
  end

  local walk_hlist, walk_vlist

  walk_hlist = function(hl, x)
    local head = hl.head
    for n in node.traverse(head) do
      local nid = n.id
      if nid == id_hlist then
        local x0 = x + node.rangedimensions(hl, head, n)
        walk_hlist(n, x0)
      elseif nid == id_vlist then
        local x0 = x + node.rangedimensions(hl, head, n)
        walk_vlist(n, x0, n.width or 0)
      elseif (nid == id_glyph or nid == id_rule) and node.get_attribute(n, attr_id) == 1 then
        local x0 = x + node.rangedimensions(hl, head, n)
        local w = (n.width == RUNNING) and 0 or (n.width or 0)
        mark(x0, x0 + w)
      elseif nid == id_disc and disc_has_attr(n) then
        local x0 = x + node.rangedimensions(hl, head, n)
        local x1 = n.next and (x + node.rangedimensions(hl, head, n.next)) or (x + node.rangedimensions(hl, head))
        mark(x0, x1)
      end
    end
  end

  walk_vlist = function(vl, x, vl_width)
    for c in node.traverse(vl.head) do
      local cid = c.id
      if cid == id_hlist then
        walk_hlist(c, x + (c.shift or 0))
      elseif cid == id_vlist then
        walk_vlist(c, x + (c.shift or 0), c.width or vl_width)
      elseif cid == id_rule and node.get_attribute(c, attr_id) == 1 then
        local w = (c.width == RUNNING) and vl_width or (c.width or 0)
        mark(x, x + w)
      elseif cid == id_glyph and node.get_attribute(c, attr_id) == 1 then
        mark(x, x + (c.width or 0))
      end
    end
  end

  walk_hlist(box, 0)

  if not min_x then
    return 0
  end

  -- Node box is centered at box.width/2; shift it so (min_x + max_x)/2 lands at center.
  return math.floor(0.5 * (box.width - (min_x + max_x)) + 0.5)
end

-- Apply the horizontal shift transform inside TikZ's \tikz@node@transformations.
function M.apply_shift(boxnum, attr_id)
  local shift_sp = M.compute_shift(boxnum, attr_id)
  if shift_sp ~= 0 then
    tex.sprint(string.format('\\pgftransformxshift{%dsp}', shift_sp))
  end
end

return M
