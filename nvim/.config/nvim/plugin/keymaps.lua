-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_mode = "v",
--   visual_block_mode = "x",
--   term_mode = "t",
--   command_mode = "c",

-- Remap space as leader key
-- already set in init.lua before loading lazy
-- vim.g.mapleader = ' '
-- vim.g.maplocalleader = '\\'

local map = vim.keymap.set

-- Disable arrow keys
map({ 'n', 'v' }, ' ', '<Nop>', { silent = true })
map({ 'i', 'n', 'v' }, '<Up>', '<Nop>', { silent = true })
map({ 'i', 'n', 'v' }, '<Down>', '<Nop>', { silent = true })
map({ 'i', 'n', 'v' }, '<Left>', '<Nop>', { silent = true })
map({ 'i', 'n', 'v' }, '<Right>', '<Nop>', { silent = true })

map({ 'n' }, 'J', 'mzJ`z<cmd>delmark z<cr>', { silent = true })
map({ 'n' }, 'q*', 'eQ*:noh<cr>', { silent = true })
map({ 'n' }, 'Q', '<cmd>:noh<cr>Q', { silent = true })

-- Resize with arrow
map({ 'n', 't' }, '<c-up>', '<cmd>resize +2<cr>', { silent = true })
map({ 'n', 't' }, '<c-down>', '<cmd>resize -2<cr>', { silent = true })
map({ 'n', 't' }, '<c-left>', '<cmd>vertical resize -2<cr>', { silent = true })
map({ 'n', 't' }, '<C-Right>', '<cmd>vertical resize +2<cr>', { silent = true })

-- Navigate buffers
map({ 'n' }, '<S-l>', '<cmd>lua vim.cmd.bn({count=vim.v.count})<cr>', { silent = true })
map({ 'n' }, '<S-h>', '<cmd>lua vim.cmd.bp({count=vim.v.count})<cr>', { silent = true })

-- incremental selection
map({ 'v' }, '<S-l>', 'in', { remap = true })
map({ 'v' }, '<S-h>', 'an', { remap = true })

-- Press jk fast to enter normal mode
map({ 'i' }, 'jk', '<ESC>', { silent = true })
map({ 'v', 's' }, 'ii', '<ESC>', { silent = true })

-- Stay in indent mode
map({ 'v' }, '<', '<gv', { silent = true })
map({ 'v' }, '>', '>gv', { silent = true })

-- Select current line text
map({ 'v' }, 'v', '<Esc>_vg_', { silent = true })

-- copy-paste
map({ 'n' }, '<leader>Y', '"+y$', { silent = true })
map({ 'n', 'v' }, '<leader>y', '"+y', { silent = true })
map({ 'n', 'v' }, '<leader>p', '"+p', { silent = true })
map({ 'n', 'v' }, '<leader>P', '"+P', { silent = true })

local function yank_ref(expr, with_cursor)
  return function()
    local path = vim.fn.expand(expr)
    if path == '' then
      vim.notify('No file path for buffer', vim.log.levels.WARN)
      return
    end
    local fn = require('custom.plugins.utils.fn')
    if with_cursor then
      local line, col = unpack(vim.api.nvim_win_get_cursor(0))
      fn.copy_text(string.format('%s:%d:%d', path, line, col + 1)) -- 1-based column
    else
      fn.copy_text(path)
    end
  end
end

map({ 'n' }, '<leader>yp', yank_ref('%:.', true), { desc = 'Copy cursor, file path (rel)' })
map({ 'n' }, '<leader>yP', yank_ref('%:p', true), { desc = 'Copy cursor, file path (abs)' })
map({ 'n' }, '<leader>yf', yank_ref('%:.', false), { desc = 'Copy file path (rel)' })
map({ 'n' }, '<leader>yF', yank_ref('%:p', false), { desc = 'Copy file path (abs)' })

-- miscellaneous
map({ 'n', 't' }, '<C-\\>', function()
  require('custom.plugins.utils.fn').toggle_term('float')
end, { silent = true })
map({ 'n', 'i' }, '<C-s>', function()
  require('snacks').picker.files({ hidden = true })
end, { silent = true })
