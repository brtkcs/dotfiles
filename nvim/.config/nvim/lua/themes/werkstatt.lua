-- Werkstatt Dark Theme for Neovim
-- Based on Werkstatt Design System

local M = {}

-- Color palette
local colors = {
  -- Base
  bg = "#0a0a0a",
  bg_dark = "#050505",
  bg_light = "#1a1a1a",
  bg_visual = "#2a2a2a",
  
  -- Text
  fg = "#f5f5f5",
  fg_dark = "#D7D4CD",    -- Bézs
  fg_dim = "#888888",
  
  -- Werkstatt colors
  olive = "#848B23",       -- Olajzöld - keywords, functions
  olive_dark = "#6e7520",
  rust = "#A8361B",        -- Rozsdavörös - errors, deletions
  purple = "#31185A",      -- Lila - strings
  purple_light = "#5a3d8a",
  beige = "#D7D4CD",       -- Bézs - comments
  brown = "#433C22",       -- Barna
  brown_dark = "#191202",  -- Sötétbarna
  
  -- UI
  border = "#333333",
  selection = "#3a3a3a",
  
  -- Git
  git_add = "#848B23",
  git_change = "#D7D4CD",
  git_delete = "#A8361B",
  
  -- Diagnostics
  error = "#A8361B",
  warn = "#D7D4CD",
  info = "#848B23",
  hint = "#31185A",
}

function M.setup()
  vim.cmd("hi clear")
  if vim.fn.exists("syntax_on") then
    vim.cmd("syntax reset")
  end
  vim.o.termguicolors = true
  vim.g.colors_name = "werkstatt"

  local hl = vim.api.nvim_set_hl

  -- Editor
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
  hl(0, "StatusLine", { fg = colors.fg, bg = colors.bg_light })
  hl(0, "StatusLineNC", { fg = colors.fg_dim, bg = colors.bg_dark })
  hl(0, "Pmenu", { fg = colors.fg, bg = colors.bg_light })
  hl(0, "PmenuSel", { fg = colors.bg, bg = colors.olive })
  hl(0, "PmenuSbar", { bg = colors.bg_light })
  hl(0, "PmenuThumb", { bg = colors.olive })
  hl(0, "Visual", { bg = colors.bg_visual })
  hl(0, "Search", { fg = colors.bg, bg = colors.olive })
  hl(0, "IncSearch", { fg = colors.bg, bg = colors.rust })
  hl(0, "MatchParen", { fg = colors.olive, bold = true })
  hl(0, "Folded", { fg = colors.fg_dim, bg = colors.bg_light })
  hl(0, "FoldColumn", { fg = colors.fg_dim, bg = colors.bg })
  hl(0, "ColorColumn", { bg = colors.bg_light })
  hl(0, "Directory", { fg = colors.olive })
  hl(0, "Title", { fg = colors.olive, bold = true })
  hl(0, "ErrorMsg", { fg = colors.rust })
  hl(0, "WarningMsg", { fg = colors.beige })
  hl(0, "ModeMsg", { fg = colors.olive })
  hl(0, "MoreMsg", { fg = colors.olive })
  hl(0, "Question", { fg = colors.olive })
  hl(0, "NonText", { fg = colors.fg_dim })
  hl(0, "SpecialKey", { fg = colors.fg_dim })
  hl(0, "Whitespace", { fg = colors.border })

  -- Syntax
  hl(0, "Comment", { fg = colors.beige, italic = true })
  hl(0, "Constant", { fg = colors.rust })
  hl(0, "String", { fg = colors.purple_light })
  hl(0, "Character", { fg = colors.purple_light })
  hl(0, "Number", { fg = colors.rust })
  hl(0, "Boolean", { fg = colors.rust })
  hl(0, "Float", { fg = colors.rust })
  hl(0, "Identifier", { fg = colors.fg })
  hl(0, "Function", { fg = colors.olive })
  hl(0, "Statement", { fg = colors.olive })
  hl(0, "Conditional", { fg = colors.olive })
  hl(0, "Repeat", { fg = colors.olive })
  hl(0, "Label", { fg = colors.olive })
  hl(0, "Operator", { fg = colors.fg_dark })
  hl(0, "Keyword", { fg = colors.olive })
  hl(0, "Exception", { fg = colors.rust })
  hl(0, "PreProc", { fg = colors.olive })
  hl(0, "Include", { fg = colors.olive })
  hl(0, "Define", { fg = colors.olive })
  hl(0, "Macro", { fg = colors.olive })
  hl(0, "PreCondit", { fg = colors.olive })
  hl(0, "Type", { fg = colors.beige })
  hl(0, "StorageClass", { fg = colors.olive })
  hl(0, "Structure", { fg = colors.olive })
  hl(0, "Typedef", { fg = colors.olive })
  hl(0, "Special", { fg = colors.rust })
  hl(0, "SpecialChar", { fg = colors.rust })
  hl(0, "Tag", { fg = colors.olive })
  hl(0, "Delimiter", { fg = colors.fg_dark })
  hl(0, "SpecialComment", { fg = colors.beige, italic = true })
  hl(0, "Debug", { fg = colors.rust })
  hl(0, "Underlined", { underline = true })
  hl(0, "Error", { fg = colors.rust })
  hl(0, "Todo", { fg = colors.bg, bg = colors.olive, bold = true })

  -- Treesitter
  hl(0, "@variable", { fg = colors.fg })
  hl(0, "@variable.builtin", { fg = colors.rust })
  hl(0, "@constant", { fg = colors.rust })
  hl(0, "@constant.builtin", { fg = colors.rust })
  hl(0, "@function", { fg = colors.olive })
  hl(0, "@function.builtin", { fg = colors.olive })
  hl(0, "@function.macro", { fg = colors.olive })
  hl(0, "@keyword", { fg = colors.olive })
  hl(0, "@keyword.function", { fg = colors.olive })
  hl(0, "@keyword.return", { fg = colors.olive })
  hl(0, "@string", { fg = colors.purple_light })
  hl(0, "@string.escape", { fg = colors.rust })
  hl(0, "@comment", { fg = colors.beige, italic = true })
  hl(0, "@type", { fg = colors.beige })
  hl(0, "@type.builtin", { fg = colors.beige })
  hl(0, "@property", { fg = colors.fg })
  hl(0, "@field", { fg = colors.fg })
  hl(0, "@parameter", { fg = colors.fg })
  hl(0, "@punctuation", { fg = colors.fg_dark })
  hl(0, "@punctuation.bracket", { fg = colors.fg_dark })
  hl(0, "@punctuation.delimiter", { fg = colors.fg_dark })
  hl(0, "@tag", { fg = colors.olive })
  hl(0, "@tag.attribute", { fg = colors.beige })
  hl(0, "@tag.delimiter", { fg = colors.fg_dark })

  -- Markdown
  hl(0, "@markup.heading", { fg = colors.olive, bold = true })
  hl(0, "@markup.heading.1", { fg = colors.olive, bold = true })
  hl(0, "@markup.heading.2", { fg = colors.olive, bold = true })
  hl(0, "@markup.heading.3", { fg = colors.olive_dark, bold = true })
  hl(0, "@markup.link", { fg = colors.purple_light })
  hl(0, "@markup.link.url", { fg = colors.fg_dim, underline = true })
  hl(0, "@markup.raw", { fg = colors.rust })
  hl(0, "@markup.list", { fg = colors.olive })
  hl(0, "@markup.italic", { italic = true })
  hl(0, "@markup.strong", { bold = true })

  -- LSP
  hl(0, "DiagnosticError", { fg = colors.error })
  hl(0, "DiagnosticWarn", { fg = colors.warn })
  hl(0, "DiagnosticInfo", { fg = colors.info })
  hl(0, "DiagnosticHint", { fg = colors.hint })
  hl(0, "DiagnosticUnderlineError", { undercurl = true, sp = colors.error })
  hl(0, "DiagnosticUnderlineWarn", { undercurl = true, sp = colors.warn })
  hl(0, "DiagnosticUnderlineInfo", { undercurl = true, sp = colors.info })
  hl(0, "DiagnosticUnderlineHint", { undercurl = true, sp = colors.hint })
  hl(0, "LspReferenceText", { bg = colors.bg_visual })
  hl(0, "LspReferenceRead", { bg = colors.bg_visual })
  hl(0, "LspReferenceWrite", { bg = colors.bg_visual })

  -- Git
  hl(0, "GitSignsAdd", { fg = colors.git_add })
  hl(0, "GitSignsChange", { fg = colors.git_change })
  hl(0, "GitSignsDelete", { fg = colors.git_delete })
  hl(0, "DiffAdd", { bg = "#1a2a1a" })
  hl(0, "DiffChange", { bg = "#2a2a1a" })
  hl(0, "DiffDelete", { bg = "#2a1a1a" })
  hl(0, "DiffText", { bg = "#3a3a2a" })

  -- NvimTree
  hl(0, "NvimTreeNormal", { fg = colors.fg, bg = colors.bg_dark })
  hl(0, "NvimTreeFolderName", { fg = colors.olive })
  hl(0, "NvimTreeFolderIcon", { fg = colors.olive })
  hl(0, "NvimTreeOpenedFolderName", { fg = colors.olive, bold = true })
  hl(0, "NvimTreeRootFolder", { fg = colors.beige, bold = true })
  hl(0, "NvimTreeGitDirty", { fg = colors.rust })
  hl(0, "NvimTreeGitNew", { fg = colors.olive })
  hl(0, "NvimTreeGitDeleted", { fg = colors.rust })
  hl(0, "NvimTreeSpecialFile", { fg = colors.purple_light })

  -- Indent Blankline
  hl(0, "IblIndent", { fg = colors.border })
  hl(0, "IblScope", { fg = colors.olive })

  -- Telescope (if added later)
  hl(0, "TelescopeBorder", { fg = colors.border })
  hl(0, "TelescopePromptBorder", { fg = colors.olive })
  hl(0, "TelescopeResultsBorder", { fg = colors.border })
  hl(0, "TelescopePreviewBorder", { fg = colors.border })
  hl(0, "TelescopeSelection", { bg = colors.bg_visual })
  hl(0, "TelescopeSelectionCaret", { fg = colors.olive })
  hl(0, "TelescopeMatching", { fg = colors.olive, bold = true })
end

-- Register colorscheme
vim.api.nvim_create_user_command("Werkstatt", function()
  M.setup()
end, {})

-- Auto-setup on colorscheme command
vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "werkstatt",
  callback = function()
    M.setup()
  end,
})

-- Initial setup
M.setup()

return M
