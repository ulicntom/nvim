-- vsdark: catppuccin-style pastels with VS Code-style color roles; near-white variables.
-- Colors are hex (used with termguicolors) and also mapped to the nearest
-- xterm-256 slot (used in 256-color terminals such as Terminal.app).

vim.cmd 'highlight clear'
if vim.fn.exists 'syntax_on' == 1 then vim.cmd 'syntax reset' end
vim.o.background = 'dark'
vim.g.colors_name = 'vsdark'

-- Nearest xterm-256 index for a hex color (searches color cube + gray ramp).
local function to256(hex)
  local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
  local levels = { 0, 95, 135, 175, 215, 255 }
  local function nearest(v)
    local best, bi = math.huge, 1
    for i, l in ipairs(levels) do
      local d = math.abs(v - l)
      if d < best then best, bi = d, i end
    end
    return bi
  end
  local ri, gi, bi = nearest(r), nearest(g), nearest(b)
  local cr, cg, cb = levels[ri], levels[gi], levels[bi]
  local cube = 16 + 36 * (ri - 1) + 6 * (gi - 1) + (bi - 1)
  local avg = (r + g + b) / 3
  local gi2 = math.max(0, math.min(23, math.floor((avg - 8) / 10 + 0.5)))
  local gv = 8 + 10 * gi2
  local function dist(x, y, z) return (r - x) ^ 2 + (g - y) ^ 2 + (b - z) ^ 2 end
  if dist(gv, gv, gv) < dist(cr, cg, cb) then return 232 + gi2 end
  return cube
end

local function hl(group, o)
  local spec = {}
  if o.fg then spec.fg, spec.ctermfg = o.fg, to256(o.fg) end
  if o.bg then spec.bg, spec.ctermbg = o.bg, to256(o.bg) end
  for _, k in ipairs { 'bold', 'italic', 'underline', 'undercurl', 'reverse', 'strikethrough' } do
    if o[k] then spec[k] = true end
  end
  if o.sp then spec.sp = o.sp end
  vim.api.nvim_set_hl(0, group, spec)
end

-- Palette: catppuccin-style pastels, using the usual VS Code color roles
local c = {
  bg = '#1f2029', bg_alt = '#262731', bg_cur = '#2a2b36', bg_sel = '#3b3e55', bg_ui = '#32333f',
  fg = '#cdd2e8', white = '#eceffa', dim = '#7f849c', dimmer = '#4c4e60', line = '#3a3b4a',
  keyword = '#89b4fa', -- blue: declarations (const, int, class), booleans, this
  ctrl = '#cba6f7',    -- purple: if/for/return/import
  func = '#f0dfb0',    -- soft yellow
  type = '#94e2d5',    -- teal
  string = '#f2b896',  -- soft peach/orange
  number = '#b9dfae',  -- soft green
  const = '#74c7ec',   -- sapphire
  comment = '#7f9c7a', -- muted green
  preproc = '#cba6f7', special = '#f2cdcd', punct = '#a6adc8',
  err = '#f38ba8', warn = '#f9e2af', info = '#89dceb', hint = '#9399b2',
  add = '#2d4a3a', del = '#5a2d3a', chg = '#2d3d5a',
}

-- Editor UI
hl('Normal', { fg = c.fg, bg = c.bg })
hl('NormalNC', { fg = c.fg, bg = c.bg })
hl('NormalFloat', { fg = c.fg, bg = c.bg_alt })
hl('FloatBorder', { fg = c.dim, bg = c.bg_alt })
hl('Cursor', { fg = c.bg, bg = c.fg })
hl('CursorLine', { bg = c.bg_cur })
hl('CursorColumn', { bg = c.bg_cur })
hl('ColorColumn', { bg = c.bg_cur })
hl('LineNr', { fg = c.dim })
hl('CursorLineNr', { fg = c.fg, bold = true })
hl('SignColumn', { fg = c.dim, bg = c.bg })
hl('FoldColumn', { fg = c.dim, bg = c.bg })
hl('Folded', { fg = c.dim, bg = c.bg_ui })
hl('VertSplit', { fg = c.line })
hl('WinSeparator', { fg = c.line })
hl('Visual', { bg = c.bg_sel })
hl('VisualNOS', { bg = c.bg_sel })
hl('Search', { fg = c.white, bg = '#5a4a32' })
hl('IncSearch', { fg = c.bg, bg = c.special })
hl('CurSearch', { fg = c.bg, bg = c.special })
hl('MatchParen', { bg = c.line, bold = true })
hl('NonText', { fg = c.dimmer })
hl('Whitespace', { fg = c.dimmer })
hl('SpecialKey', { fg = c.dimmer })
hl('EndOfBuffer', { fg = c.bg })
hl('Directory', { fg = c.func })
hl('Title', { fg = c.keyword, bold = true })
hl('ErrorMsg', { fg = c.err })
hl('WarningMsg', { fg = c.warn })
hl('MoreMsg', { fg = c.comment })
hl('Question', { fg = c.comment })
hl('ModeMsg', { fg = c.fg })
hl('StatusLine', { fg = c.fg, bg = c.bg_ui })
hl('StatusLineNC', { fg = c.dim, bg = c.bg_alt })
hl('TabLine', { fg = c.dim, bg = c.bg_alt })
hl('TabLineFill', { bg = c.bg_alt })
hl('TabLineSel', { fg = c.white, bg = c.bg })
hl('WinBar', { fg = c.fg, bg = c.bg })
hl('Pmenu', { fg = c.fg, bg = c.bg_alt })
hl('PmenuSel', { fg = c.white, bg = c.bg_sel })
hl('PmenuSbar', { bg = c.bg_ui })
hl('PmenuThumb', { bg = c.dim })
hl('WildMenu', { fg = c.white, bg = c.bg_sel })
hl('DiffAdd', { bg = c.add })
hl('DiffDelete', { fg = c.err, bg = c.del })
hl('DiffChange', { bg = c.chg })
hl('DiffText', { bg = '#3d4d70' })
hl('SpellBad', { undercurl = true, sp = c.err })
hl('SpellCap', { undercurl = true, sp = c.warn })

-- Classic syntax groups
hl('Comment', { fg = c.comment })
hl('Constant', { fg = c.const })
hl('String', { fg = c.string })
hl('Character', { fg = c.string })
hl('Number', { fg = c.number })
hl('Boolean', { fg = c.keyword })
hl('Float', { fg = c.number })
hl('Identifier', { fg = c.white })
hl('Function', { fg = c.func })
hl('Statement', { fg = c.ctrl })
hl('Conditional', { fg = c.ctrl })
hl('Repeat', { fg = c.ctrl })
hl('Label', { fg = c.ctrl })
hl('Operator', { fg = c.fg })
hl('Keyword', { fg = c.keyword })
hl('Exception', { fg = c.ctrl })
hl('PreProc', { fg = c.preproc })
hl('Include', { fg = c.preproc })
hl('Define', { fg = c.preproc })
hl('Macro', { fg = c.preproc })
hl('PreCondit', { fg = c.preproc })
hl('Type', { fg = c.type })
hl('StorageClass', { fg = c.keyword })
hl('Structure', { fg = c.type })
hl('Typedef', { fg = c.type })
hl('Special', { fg = c.special })
hl('SpecialChar', { fg = c.special })
hl('Delimiter', { fg = c.punct })
hl('SpecialComment', { fg = c.comment, bold = true })
hl('Todo', { fg = c.bg, bg = c.special, bold = true })
hl('Error', { fg = c.err })
hl('Underlined', { underline = true })

-- Tree-sitter
hl('@variable', { fg = c.white })
hl('@variable.parameter', { fg = c.white })
hl('@variable.member', { fg = c.white })
hl('@property', { fg = c.white })
hl('@field', { fg = c.white })
hl('@variable.builtin', { fg = c.keyword })
hl('@constant', { fg = c.const })
hl('@constant.builtin', { fg = c.keyword })
hl('@constant.macro', { fg = c.preproc })
hl('@module', { fg = c.type })
hl('@namespace', { fg = c.type })
hl('@type', { fg = c.type })
hl('@type.builtin', { fg = c.keyword })
hl('@constructor', { fg = c.type })
hl('@function', { fg = c.func })
hl('@function.call', { fg = c.func })
hl('@function.method', { fg = c.func })
hl('@function.method.call', { fg = c.func })
hl('@function.builtin', { fg = c.func })
hl('@keyword', { fg = c.keyword })
hl('@keyword.return', { fg = c.ctrl })
hl('@keyword.conditional', { fg = c.ctrl })
hl('@keyword.repeat', { fg = c.ctrl })
hl('@keyword.exception', { fg = c.ctrl })
hl('@keyword.import', { fg = c.ctrl })
hl('@string', { fg = c.string })
hl('@string.escape', { fg = c.special })
hl('@number', { fg = c.number })
hl('@boolean', { fg = c.keyword })
hl('@comment', { fg = c.comment })
hl('@operator', { fg = c.fg })
hl('@punctuation', { fg = c.punct })
hl('@punctuation.bracket', { fg = c.punct })
hl('@punctuation.delimiter', { fg = c.punct })
hl('@tag', { fg = c.keyword })
hl('@tag.attribute', { fg = c.const })
hl('@tag.delimiter', { fg = c.punct })
hl('@markup.heading', { fg = c.keyword, bold = true })
hl('@markup.link', { fg = c.info, underline = true })
hl('@markup.raw', { fg = c.string })
hl('@markup.strong', { bold = true })
hl('@markup.italic', { italic = true })

-- LSP semantic tokens (these override tree-sitter when a server is attached)
hl('@lsp.type.variable', { fg = c.white })
hl('@lsp.type.parameter', { fg = c.white })
hl('@lsp.type.property', { fg = c.white })
hl('@lsp.type.namespace', { fg = c.type })
hl('@lsp.type.class', { fg = c.type })
hl('@lsp.type.struct', { fg = c.type })
hl('@lsp.type.enum', { fg = c.type })
hl('@lsp.type.type', { fg = c.type })
hl('@lsp.type.function', { fg = c.func })
hl('@lsp.type.method', { fg = c.func })
hl('@lsp.type.macro', { fg = c.preproc })

-- Diagnostics
hl('DiagnosticError', { fg = c.err })
hl('DiagnosticWarn', { fg = c.warn })
hl('DiagnosticInfo', { fg = c.info })
hl('DiagnosticHint', { fg = c.hint })
hl('DiagnosticUnderlineError', { undercurl = true, sp = c.err })
hl('DiagnosticUnderlineWarn', { undercurl = true, sp = c.warn })
hl('DiagnosticUnderlineInfo', { undercurl = true, sp = c.info })
hl('DiagnosticUnderlineHint', { undercurl = true, sp = c.hint })

-- Git signs
hl('GitSignsAdd', { fg = c.number })
hl('GitSignsChange', { fg = c.info })
hl('GitSignsDelete', { fg = c.err })
