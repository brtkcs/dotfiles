-- Werkstatt Dark Theme for Neovim
-- Hybrid: Werkstatt UI + Monokai syntax colors
-- Extended for Go/Rust development

local M = {}

local colors = {
  -- Werkstatt base (UI)
  bg = "#111111",
  bg_dark = "#0a0a0a",
  bg_light = "#1a1a1a",
  bg_visual = "#49483E",

  -- Text
  fg = "#F8F8F2",
  fg_dim = "#8F908A",

  -- Werkstatt accent
  olive = "#A6E22E",
  olive_dark = "#848B23",

  -- Monokai syntax colors
  pink = "#F92672",
  orange = "#FD971F",
  yellow = "#E6DB74",
  purple = "#AE81FF",
  cyan = "#66D9EF",
  green = "#A6E22E",

  -- Werkstatt semantic
  rust = "#A8361B",
  beige = "#D7D4CD",

  -- Comments
  comment = "#5F87AF",

  -- UI
  border = "#49483E",
  selection = "#49483E",

  -- Git
  git_add = "#A6E22E",
  git_change = "#E6DB74",
  git_delete = "#F92672",

  -- Diagnostics
  error = "#F92672",
  warn = "#FD971F",
  info = "#66D9EF",
  hint = "#AE81FF",
}

function M.setup()
  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") then
    vim.cmd("syntax reset")
  end
  vim.o.termguicolors = true
  vim.g.colors_name = "werkstatt"

  local hl = vim.api.nvim_set_hl

  -- ━━━ Editor ━━━
  hl(0, "Normal", { fg = colors.fg, bg = colors.bg })
  hl(0, "NormalFloat", { fg = colors.fg, bg = colors.bg_light })
  hl(0, "FloatBorder", { fg = colors.border, bg = colors.bg_light })
  hl(0, "Cursor", { fg = colors.bg, bg = colors.fg })
  hl(0, "CursorLine", { bg = colors.bg_light })
  hl(0, "CursorLineNr", { fg = colors.olive, bold = true })
  hl(0, "LineNr", { fg = colors.fg_dim })
  hl(0, "SignColumn", { bg = colors.bg })
  hl(0, "VertSplit", { fg = colors.border })
  hl(0, "WinSeparator", { fg = colors.border })
  hl(0, "StatusLine", { fg = colors.cyan, bg = colors.bg })
  hl(0, "StatusLineNC", { fg = colors.fg_dim, bg = colors.bg })
  hl(0, "Pmenu", { fg = colors.fg, bg = "#223344" })
  hl(0, "PmenuSel", { fg = colors.cyan, bg = "#334455" })
  hl(0, "PmenuSbar", { bg = "#334455" })
  hl(0, "PmenuThumb", { fg = colors.fg_dim, bg = colors.fg_dim })
  hl(0, "Visual", { bg = colors.bg_visual })
  hl(0, "Search", { fg = colors.bg, bg = "#FFE972" })
  hl(0, "IncSearch", { fg = colors.bg, bg = colors.orange })
  hl(0, "MatchParen", { fg = colors.bg, bg = colors.yellow })
  hl(0, "Folded", { fg = colors.fg_dim, bg = colors.bg_light })
  hl(0, "FoldColumn", { fg = colors.fg_dim, bg = colors.bg })
  hl(0, "ColorColumn", { bg = colors.bg_light })
  hl(0, "Directory", { fg = colors.cyan })
  hl(0, "Title", { fg = colors.yellow })
  hl(0, "ErrorMsg", { fg = colors.bg, bg = colors.pink })
  hl(0, "WarningMsg", { fg = colors.pink })
  hl(0, "ModeMsg", { fg = colors.yellow })
  hl(0, "MoreMsg", { fg = colors.yellow })
  hl(0, "Question", { fg = colors.yellow })
  hl(0, "NonText", { fg = colors.border })
  hl(0, "SpecialKey", { fg = colors.border })
  hl(0, "Whitespace", { fg = colors.border })
  hl(0, "TabLine", { fg = colors.fg_dim, bg = colors.bg })
  hl(0, "TabLineSel", { fg = colors.fg, bg = "#334455" })
  hl(0, "TabLineFill", { bg = colors.bg })

  -- ━━━ Syntax (Monokai) ━━━
  hl(0, "Comment", { fg = colors.comment, italic = true })
  hl(0, "Constant", { fg = colors.purple })
  hl(0, "String", { fg = colors.yellow })
  hl(0, "Character", { fg = colors.yellow })
  hl(0, "Number", { fg = colors.purple })
  hl(0, "Boolean", { fg = colors.purple })
  hl(0, "Float", { fg = colors.purple })
  hl(0, "Identifier", { fg = colors.fg })
  hl(0, "Function", { fg = colors.green })
  hl(0, "Statement", { fg = colors.pink })
  hl(0, "Conditional", { fg = colors.pink })
  hl(0, "Repeat", { fg = colors.pink })
  hl(0, "Label", { fg = colors.pink })
  hl(0, "Operator", { fg = colors.pink })
  hl(0, "Keyword", { fg = colors.pink })
  hl(0, "Exception", { fg = colors.pink })
  hl(0, "PreProc", { fg = colors.pink })
  hl(0, "Include", { fg = colors.pink })
  hl(0, "Define", { fg = colors.cyan })
  hl(0, "Macro", { fg = colors.green })
  hl(0, "PreCondit", { fg = colors.green })
  hl(0, "Type", { fg = colors.cyan })
  hl(0, "StorageClass", { fg = colors.cyan })
  hl(0, "Structure", { fg = colors.cyan })
  hl(0, "Typedef", { fg = colors.cyan })
  hl(0, "Special", { fg = colors.cyan })
  hl(0, "SpecialChar", { fg = colors.pink })
  hl(0, "Tag", { fg = colors.pink })
  hl(0, "Delimiter", { fg = colors.fg })
  hl(0, "SpecialComment", { fg = colors.cyan })
  hl(0, "Debug", { fg = colors.pink })
  hl(0, "Underlined", { fg = colors.green, underline = true })
  hl(0, "Error", { fg = colors.fg, bg = "#960020" })
  hl(0, "Todo", { fg = colors.fg, bg = colors.bg, bold = true })

  -- ━━━ Treesitter ━━━
  hl(0, "@variable", { fg = colors.fg })
  hl(0, "@variable.builtin", { fg = colors.cyan, italic = true })
  hl(0, "@variable.parameter", { fg = colors.orange })
  hl(0, "@variable.member", { fg = colors.fg })
  hl(0, "@constant", { fg = colors.purple })
  hl(0, "@constant.builtin", { fg = colors.purple })
  hl(0, "@module", { fg = colors.cyan })
  hl(0, "@function", { fg = colors.green })
  hl(0, "@function.builtin", { fg = colors.cyan })
  hl(0, "@function.call", { fg = colors.green })
  hl(0, "@function.macro", { fg = colors.green })
  hl(0, "@function.method", { fg = colors.green })
  hl(0, "@function.method.call", { fg = colors.green })
  hl(0, "@keyword", { fg = colors.pink })
  hl(0, "@keyword.function", { fg = colors.cyan })
  hl(0, "@keyword.return", { fg = colors.pink })
  hl(0, "@keyword.operator", { fg = colors.pink })
  hl(0, "@keyword.import", { fg = colors.pink })
  hl(0, "@keyword.modifier", { fg = colors.pink })
  hl(0, "@string", { fg = colors.yellow })
  hl(0, "@string.escape", { fg = colors.purple })
  hl(0, "@string.regex", { fg = colors.yellow })
  hl(0, "@character", { fg = colors.yellow })
  hl(0, "@number", { fg = colors.purple })
  hl(0, "@boolean", { fg = colors.purple })
  hl(0, "@float", { fg = colors.purple })
  hl(0, "@comment", { fg = colors.comment, italic = true })
  hl(0, "@type", { fg = colors.cyan })
  hl(0, "@type.builtin", { fg = colors.cyan })
  hl(0, "@type.definition", { fg = colors.cyan })
  hl(0, "@type.qualifier", { fg = colors.pink })
  hl(0, "@attribute", { fg = colors.green })
  hl(0, "@property", { fg = colors.fg })
  hl(0, "@field", { fg = colors.fg })
  hl(0, "@parameter", { fg = colors.orange })
  hl(0, "@operator", { fg = colors.pink })
  hl(0, "@punctuation", { fg = colors.fg })
  hl(0, "@punctuation.bracket", { fg = colors.fg })
  hl(0, "@punctuation.delimiter", { fg = colors.fg })
  hl(0, "@punctuation.special", { fg = colors.pink })
  hl(0, "@tag", { fg = colors.pink })
  hl(0, "@tag.attribute", { fg = colors.green })
  hl(0, "@tag.delimiter", { fg = colors.fg })
  hl(0, "@constructor", { fg = colors.cyan })
  hl(0, "@namespace", { fg = colors.cyan })
  hl(0, "@label", { fg = colors.orange })

  -- ━━━ Go-specific treesitter ━━━
  hl(0, "@keyword.go", { fg = colors.pink })
  hl(0, "@type.go", { fg = colors.cyan })
  hl(0, "@function.go", { fg = colors.green })
  hl(0, "@string.go", { fg = colors.yellow })
  hl(0, "@variable.parameter.go", { fg = colors.orange })

  -- ━━━ Rust-specific treesitter ━━━
  hl(0, "@keyword.rust", { fg = colors.pink })
  hl(0, "@type.rust", { fg = colors.cyan })
  hl(0, "@function.rust", { fg = colors.green })
  hl(0, "@function.macro.rust", { fg = colors.green, italic = true })
  hl(0, "@string.rust", { fg = colors.yellow })
  hl(0, "@variable.parameter.rust", { fg = colors.orange })
  hl(0, "@attribute.rust", { fg = colors.comment })
  hl(0, "@constant.builtin.rust", { fg = colors.purple })

  -- ━━━ Markdown ━━━
  hl(0, "@markup.heading", { fg = colors.olive_dark, bold = true })
  hl(0, "@markup.heading.1", { fg = colors.olive_dark, bold = true })
  hl(0, "@markup.heading.2", { fg = colors.olive_dark, bold = true })
  hl(0, "@markup.heading.3", { fg = colors.olive_dark })
  hl(0, "@markup.link", { fg = colors.cyan })
  hl(0, "@markup.link.url", { fg = colors.fg_dim, underline = true })
  hl(0, "@markup.raw", { fg = colors.yellow })
  hl(0, "@markup.list", { fg = colors.pink })
  hl(0, "@markup.italic", { italic = true })
  hl(0, "@markup.strong", { bold = true })

  -- ━━━ LSP Semantic Tokens ━━━
  hl(0, "@lsp.type.class", { fg = colors.cyan })
  hl(0, "@lsp.type.decorator", { fg = colors.green })
  hl(0, "@lsp.type.enum", { fg = colors.cyan })
  hl(0, "@lsp.type.enumMember", { fg = colors.purple })
  hl(0, "@lsp.type.function", { fg = colors.green })
  hl(0, "@lsp.type.interface", { fg = colors.cyan, italic = true })
  hl(0, "@lsp.type.macro", { fg = colors.green })
  hl(0, "@lsp.type.method", { fg = colors.green })
  hl(0, "@lsp.type.namespace", { fg = colors.cyan })
  hl(0, "@lsp.type.parameter", { fg = colors.orange })
  hl(0, "@lsp.type.property", { fg = colors.fg })
  hl(0, "@lsp.type.struct", { fg = colors.cyan })
  hl(0, "@lsp.type.type", { fg = colors.cyan })
  hl(0, "@lsp.type.typeParameter", { fg = colors.cyan, italic = true })
  hl(0, "@lsp.type.variable", { fg = colors.fg })
  hl(0, "@lsp.mod.deprecated", { strikethrough = true })
  hl(0, "@lsp.mod.readonly", { bold = true })
  hl(0, "@lsp.typemod.function.defaultLibrary", { fg = colors.cyan })
  hl(0, "@lsp.typemod.variable.defaultLibrary", { fg = colors.cyan, italic = true })

  -- ━━━ Diagnostics ━━━
  hl(0, "DiagnosticError", { fg = colors.error })
  hl(0, "DiagnosticWarn", { fg = colors.warn })
  hl(0, "DiagnosticInfo", { fg = colors.info })
  hl(0, "DiagnosticHint", { fg = colors.hint })
  hl(0, "DiagnosticUnderlineError", { undercurl = true, sp = colors.error })
  hl(0, "DiagnosticUnderlineWarn", { undercurl = true, sp = colors.warn })
  hl(0, "DiagnosticUnderlineInfo", { undercurl = true, sp = colors.info })
  hl(0, "DiagnosticUnderlineHint", { undercurl = true, sp = colors.hint })
  hl(0, "DiagnosticVirtualTextError", { fg = colors.error, bg = "#2a1020" })
  hl(0, "DiagnosticVirtualTextWarn", { fg = colors.warn, bg = "#2a2010" })
  hl(0, "DiagnosticVirtualTextInfo", { fg = colors.info, bg = "#102030" })
  hl(0, "DiagnosticVirtualTextHint", { fg = colors.hint, bg = "#1a1030" })
  hl(0, "LspReferenceText", { bg = colors.bg_visual })
  hl(0, "LspReferenceRead", { bg = colors.bg_visual })
  hl(0, "LspReferenceWrite", { bg = colors.bg_visual })
  hl(0, "LspInlayHint", { fg = colors.fg_dim, italic = true })
  hl(0, "LspSignatureActiveParameter", { fg = colors.orange, bold = true })

  -- ━━━ Git ━━━
  hl(0, "GitSignsAdd", { fg = colors.git_add })
  hl(0, "GitSignsChange", { fg = colors.git_change })
  hl(0, "GitSignsDelete", { fg = colors.git_delete })
  hl(0, "DiffAdd", { fg = colors.fg, bg = "#253B22" })
  hl(0, "DiffDelete", { fg = colors.pink, bg = "#420E09" })
  hl(0, "DiffChange", { fg = colors.yellow, bg = "#420E09" })
  hl(0, "DiffText", { fg = colors.fg_dim })

  -- ━━━ NvimTree ━━━
  hl(0, "NvimTreeNormal", { fg = colors.fg, bg = colors.bg_dark })
  hl(0, "NvimTreeFolderName", { fg = colors.cyan })
  hl(0, "NvimTreeFolderIcon", { fg = colors.cyan })
  hl(0, "NvimTreeOpenedFolderName", { fg = colors.cyan, bold = true })
  hl(0, "NvimTreeRootFolder", { fg = colors.beige, bold = true })
  hl(0, "NvimTreeGitDirty", { fg = colors.pink })
  hl(0, "NvimTreeGitNew", { fg = colors.green })
  hl(0, "NvimTreeGitDeleted", { fg = colors.pink })
  hl(0, "NvimTreeSpecialFile", { fg = colors.yellow })

  -- ━━━ Indent Blankline ━━━
  hl(0, "IblIndent", { fg = colors.border })
  hl(0, "IblScope", { fg = colors.olive_dark })

  -- ━━━ Telescope ━━━
  hl(0, "TelescopeBorder", { fg = colors.border })
  hl(0, "TelescopePromptBorder", { fg = colors.olive_dark })
  hl(0, "TelescopeResultsBorder", { fg = colors.border })
  hl(0, "TelescopePreviewBorder", { fg = colors.border })
  hl(0, "TelescopeSelection", { bg = colors.bg_visual })
  hl(0, "TelescopeSelectionCaret", { fg = colors.green })
  hl(0, "TelescopeMatching", { fg = colors.green, bold = true })
  hl(0, "TelescopePromptPrefix", { fg = colors.green })

  -- ━━━ Which-key ━━━
  hl(0, "WhichKey", { fg = colors.pink })
  hl(0, "WhichKeyGroup", { fg = colors.cyan })
  hl(0, "WhichKeyDesc", { fg = colors.fg })
  hl(0, "WhichKeySeparator", { fg = colors.fg_dim })

  -- ━━━ Lazy.nvim ━━━
  hl(0, "LazyButton", { fg = colors.fg, bg = colors.bg_light })
  hl(0, "LazyButtonActive", { fg = colors.bg, bg = colors.green })
  hl(0, "LazyH1", { fg = colors.bg, bg = colors.green, bold = true })

  -- ━━━ Mason ━━━
  hl(0, "MasonHeader", { fg = colors.bg, bg = colors.green, bold = true })
  hl(0, "MasonHighlight", { fg = colors.cyan })
  hl(0, "MasonHighlightSecondary", { fg = colors.orange })

  -- ━━━ nvim-cmp ━━━
  hl(0, "CmpItemAbbrMatch", { fg = colors.green, bold = true })
  hl(0, "CmpItemAbbrMatchFuzzy", { fg = colors.green })
  hl(0, "CmpItemKindFunction", { fg = colors.green })
  hl(0, "CmpItemKindMethod", { fg = colors.green })
  hl(0, "CmpItemKindVariable", { fg = colors.fg })
  hl(0, "CmpItemKindKeyword", { fg = colors.pink })
  hl(0, "CmpItemKindText", { fg = colors.fg_dim })
  hl(0, "CmpItemKindModule", { fg = colors.cyan })
  hl(0, "CmpItemKindStruct", { fg = colors.cyan })
  hl(0, "CmpItemKindInterface", { fg = colors.cyan })
  hl(0, "CmpItemKindEnum", { fg = colors.cyan })
  hl(0, "CmpItemKindConstant", { fg = colors.purple })
  hl(0, "CmpItemKindSnippet", { fg = colors.orange })
  hl(0, "CmpItemKindField", { fg = colors.fg })
  hl(0, "CmpItemKindProperty", { fg = colors.fg })
  hl(0, "CmpItemMenu", { fg = colors.fg_dim })

  -- ━━━ Bufferline ━━━
  hl(0, "BufferLineFill", { bg = colors.bg_dark })
  hl(0, "BufferLineBackground", { fg = colors.fg_dim, bg = colors.bg_dark })
  hl(0, "BufferLineBufferSelected", { fg = colors.fg, bg = colors.bg, bold = true })
  hl(0, "BufferLineModified", { fg = colors.green })
  hl(0, "BufferLineModifiedSelected", { fg = colors.green, bg = colors.bg })
end

vim.api.nvim_create_user_command("Werkstatt", function()
  M.setup()
end, {})

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "werkstatt",
  callback = function()
    M.setup()
  end,
})

M.setup()

return M
