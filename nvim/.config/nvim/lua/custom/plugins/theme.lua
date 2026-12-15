local M = {
  'Mofiqul/vscode.nvim',
  lazy = false,
  priority = 1001,
}

M.opts = function()
  local vscColors = require('vscode.colors').get_colors()
  local color_overrides = {
    cursorline = '#313244',
    d_green_60 = '#00D763',
    gitUntracked = '#00D763',
    gitChanged = vscColors.d_blue_90,
    gitDeleted = vscColors.d_red_40,
    inlayhint = vscColors.d_gray_120,
  }
  local colors = vim.tbl_extend('force', vscColors, color_overrides)

  return {
    -- style = 'light',
    -- transparent = true,
    terminal_colors = false,
    italic_comments = true,

    -- Override colors (see ./lua/vscode/colors.lua)
    color_overrides,

    group_overrides = {
      DiffText                       = { fg = colors.d_gray_170, bg = colors.d_blue_40 },
      CursorLine                     = { bg = colors.cursorline, },
      ColorColumn                    = { bg = colors.cursorline, },
      QuickFixLine                   = { bg = colors.cursorline, bold = true },
      SnacksPickerGitStatusModified  = { fg = colors.d_yellow_20 },
      SnacksPickerGitStatusUntracked = { fg = colors.gitUntracked },
      SnacksPickerGitStatusDeleted   = { fg = colors.gitDeleted },
      SnacksPickerGitStatusIgnored   = { fg = colors.gitDeleted },
      SnacksPickerGitStatusStaged    = { fg = colors.d_yellow_20 },
      SnacksPickerGitStatusAdded     = { fg = colors.gitUntracked },
      SnacksPickerGitStatusRenamed   = { fg = colors.gitUntracked },
      SnacksPickerPathIgnored        = { fg = colors.d_red_40 },
      SnacksPickerListCursorLine     = { bg = colors.d_blue_20, },
      GitSignsAdd                    = { fg = colors.gitUntracked, },
      GitSignsChange                 = { fg = colors.gitChanged, },
      GitSignsDelete                 = { fg = colors.gitDeleted, },
      GitSignsAddPreview             = { fg = colors.gitUntracked, },
      GitSignsDeletePreview          = { fg = colors.d_red_40, },
      GitSignsCurrentLineBlame       = { fg = colors.d_gray_120, },
      DiagnosticWarn                 = { fg = colors.d_orange_20, },
      DiagnosticError                = { fg = colors.d_red_40, },
      DiagnosticInfo                 = { fg = colors.d_blue_90, },
      DiagnosticHint                 = { fg = colors.d_yellow_40, },
      LspInlayHint                   = { fg = colors.inlayhint },
      netrwMarkFile                  = { bg = colors.d_gray_40 },
      Folded                         = { bold = true },
    }
  }
end

M.config = function(_, opts)
  require('vscode').setup(opts)

  local colorscheme = 'vscode'
  local status_ok, _ = pcall(vim.cmd.colorscheme, colorscheme)
  if not status_ok then
    vim.api.nvim_echo(
      { { 'Error: colorscheme ' .. colorscheme .. ' not found!' } },
      false, -- don't add to message history
      { err = true }
    )
    return
  end

  if vim.g._usr_opacity then
    vim.cmd('hi Normal guibg=NONE')
  else
    vim.cmd([[
        hi! Normal guibg=#10111E
        hi! NormalFloat guibg=#10111E
        hi! TreesitterContext guibg=#181828
        hi! TreesitterContextLineNumber guibg=#181828
    ]])
  end

  vim.cmd([[
      hi LineNr guibg=NONE
      hi CursorLineNr guibg=NONE
      hi SignColumn guibg=NONE
      hi ModeMsg guibg=NONE
      hi MoreMsg guibg=NONE
      hi ErrorMsg guibg=NONE
      hi WarningMsg guibg=NONE
      hi Pmenu guibg=NONE
      hi netrwDir guifg=#569CD6 guibg=NONE
      hi VertSplit guifg=#777777 guibg=NONE
      hi PmenuBorder guifg=#777777
      hi PmenuThumb guifg=NONE guibg=#777777
      hi Folded guifg=#D787FF
      hi! link MCursor Cursor
      hi! link NormalFloat Normal
      hi! link CurSearch Search
      hi! link FloatBorder VertSplit
      hi! link qfLineNr LspInlayHint
      hi! link LazyDimmed LspInlayHint
      hi! link LazyProp LspInlayHint
      hi! link @variable @variable.parameter
  ]])
end

return M
