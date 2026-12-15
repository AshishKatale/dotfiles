M = {}

M.copy_text = function(text)
  if #text == 0 then return end
  vim.fn.setreg('"', text)
  pcall(vim.fn.setreg, '+', text)
  vim.notify('Copied: ' .. text, vim.log.levels.INFO)
end

M.search_string = function(text)
  require('snacks').picker.grep({
    search = text,
    hidden = true
  })
end

M.search_selection = function()
  local sel_start, sel_end = vim.fn.getpos('v'), vim.fn.getpos('.')
  local line_start, col_start = sel_start[2], sel_start[3]
  local line_end, col_end = sel_end[2], sel_end[3]
  if col_end < col_start then
    col_start, col_end = col_end, col_start
  end
  local visual_select = vim.api.nvim_buf_get_text(
    0, line_start - 1, col_start - 1,
    line_end - 1, col_end, {}
  )
  local text = vim.tbl_get(visual_select, 1)
  M.search_string(text)
end

M.range_format = function()
  vim.lsp.buf.format({
    async = true,
    range = {
      ['start'] = vim.api.nvim_buf_get_mark(0, '<'),
      ['end'] = vim.api.nvim_buf_get_mark(0, '>'),
    }
  })
end

M.toggle_term = function(position, cwd, cmd, title)
  position = position or 'float'
  if position == 'float' then
    require('snacks').terminal(cmd, {
      auto_close = true,
      cwd = cwd,
      win = {
        zindex = 1000,
        title = title,
        title_pos = 'center',
        position = 'float',
        border = 'rounded',
        height = 0.85,
        width = 0.85,
      }
    })
  else
    require('snacks').terminal(cmd, {
      auto_close = true,
      cwd = cwd,
      win = {
        position = position,
        wo = { winbar = '' }
      }
    })
  end
end

M.toggle_opacity = function()
  if vim.g._usr_opacity then
    vim.cmd([[
        hi! Normal guibg=#10111E
        hi! NormalFloat guibg=#10111E
        hi! TreesitterContext guibg=#181828
        hi! TreesitterContextLineNumber guibg=#181828
      ]])
    vim.g._usr_opacity = false
  else
    vim.cmd([[
        hi! Normal guibg=NONE
        hi! NormalFloat guibg=NONE
        hi! TreesitterContext guibg=NONE
        hi! TreesitterContextLineNumber guibg=NONE
      ]])
    vim.g._usr_opacity = true
  end
end

M.toggle_inlay_hints = function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end

M.toggle_codelens = function()
  vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
end

M.toggle_diagnostic = function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end

M.toggle_document_color = function()
  vim.lsp.document_color.enable(not vim.lsp.document_color.is_enabled())
end

M.toggle_color_column = function()
  vim.wo.colorcolumn = (vim.wo.colorcolumn == '81') and '' or '81'
end

M.toggle_number = function(relative)
  if relative then
    vim.wo.number, vim.wo.relativenumber = true, not vim.wo.relativenumber
  elseif vim.wo.number then
    vim.wo.number, vim.wo.relativenumber = false, false
  else
    vim.wo.number, vim.wo.relativenumber = true, true
  end
end

M.toggle_indent_guides = function(force_disable)
  local snacks = require('snacks')
  if force_disable or snacks.indent.enabled then
    snacks.indent.disable()
  else
    snacks.indent.enable()
  end
end

M.toggle_list_chars = function()
  if not vim.g._usr_listchars then
    vim.opt.listchars:append('eol:↲') -- render eol as ↴
    vim.opt.listchars:append('tab:→ ') -- render tab as →
    vim.opt.listchars:append('lead:·') -- render space as ·
    M.toggle_indent_guides(true)
    vim.g._usr_listchars = true
  else
    vim.opt.listchars:remove('eol')
    vim.opt.listchars:remove('tab')
    vim.opt.listchars:remove('lead')
    vim.opt.listchars:append('tab:  ')
    M.toggle_indent_guides(false)
    vim.g._usr_listchars = false
  end
end

M.toggle_format_on_save = function()
  if vim.g._usr_format_on_save_autocmd_id ~= nil then
    vim.api.nvim_del_autocmd(vim.g._usr_format_on_save_autocmd_id)
    vim.g._usr_format_on_save_autocmd_id = nil
    vim.notify('Disabled format on save.')
  else
    vim.g._usr_format_on_save_autocmd_id = vim.api.nvim_create_autocmd('BufWritePost', {
      callback = function()
        vim.lsp.buf.format({ async = true })
      end,
    })
    vim.notify('Enabled format on save.')
  end
end

M.lazy_git = function()
  local is_inside_git_work_tree = vim.system(
    { 'git', 'rev-parse', '--is-inside-work-tree' }, { text = true }
  ):wait().code == 0

  if is_inside_git_work_tree then
    vim.cmd('tabnew term://lazygit')
    vim.cmd('set filetype=lazygit')
    vim.keymap.set({ 't' }, [[<C-\>]], [[<C-\><C-n>0M]], { silent = true, buf = 0 })
    vim.keymap.set({ 'n' }, 'q', vim.cmd.startinsert, { silent = true, buf = 0 })
    vim.keymap.del({ 't' }, 'ii', { buf = 0 })

    local function toggle_opts(on)
      vim.api.nvim_set_option_value('laststatus', on and 3 or 0, { scope = 'local' })
      vim.api.nvim_set_option_value('cmdheight', on and 1 or 0, { scope = 'local' })
      vim.api.nvim_set_option_value('ruler', on, { scope = 'local' })
    end

    toggle_opts(false)
    vim.api.nvim_create_autocmd('BufEnter', {
      callback = function() toggle_opts(false) end,
      buffer = 0,
    })

    vim.api.nvim_create_autocmd('BufUnload', {
      callback = function() toggle_opts(true) end,
      buffer = 0,
    })
  else
    vim.notify('Error: lazygit must be run inside a git repository',
      vim.log.levels.ERROR, { history = false })
  end
end

M.scratch_buffer = function()
  if vim.g._usr_scratch and
      (vim.g._usr_scratch:win_valid() or vim.g._usr_scratch:buf_valid()) then
    vim.g._usr_scratch:toggle()
    return
  end

  vim.g._usr_scratch = require('snacks').win({
    width = 0.85,
    height = 0.85,
    border = 'rounded',
    title = ' Scratch Buffer ',
    title_pos = 'center',
    fixbuf = true,
    scratch_ft = vim.bo.filetype,
    keys = {
      { '<C-q>', function(self) self:toggle() end,      desc = 'hide' },
      { '<C-_>', function(self) self:toggle_help() end, desc = 'help' },
      {
        '<M-q>',
        function(self) vim.api.nvim_buf_delete(self.buf, { force = true }) end,
        desc = 'close'
      },
    },
    wo = {
      spell = false,
      wrap = false,
      number = true,
      relativenumber = true,
      signcolumn = 'yes',
    },
  })
end

M.set_filetype = function()
  local filetypes = vim.fn.getcompletion('', 'filetype')
  require('snacks').picker.select(filetypes, {
    prompt = 'Set Filetype',
  }, function(choice)
    if not choice then return end
    vim.cmd.setfiletype(choice)
  end)
end

M.show_file_info = function(item, disk)
  local cmd =
      [[ stat -c "%n|%F|%s|%W|%X|%Y|%Z|%a|%A|%i|%h|%g|%G|%u|%U"]] .. ' "' .. item.file .. '" ' .. '|' ..
      [[ while IFS='|' read file type size btime atime mtime ctime nperm perm ino links gid grp uid owner;
     do
    ]]

  if disk then
    cmd = cmd .. [[
       disk="Disk: $(du -sh "$file" | cut -f1)"
    ]]
  end

  cmd = cmd .. [[
         echo "Type   : $type"
         echo "Perms  : $perm ($nperm) Inode: $ino "
         echo "Size   : $(numfmt --to=iec $size)  "$disk"  Links: $links"
         echo "Owner  : $owner($uid)  Group: $grp($gid)"
         echo "Birth  : $(date -d @$btime '+%d %h %Y, %I:%M:%S %p')"
         echo "Access : $(date -d @$atime '+%d %h %Y, %I:%M:%S %p')"
         echo "Modify : $(date -d @$mtime '+%d %h %Y, %I:%M:%S %p')"
         echo "Change : $(date -d @$ctime '+%d %h %Y, %I:%M:%S %p')"
       done
    ]]
  local output = vim.system({ 'sh', '-c', cmd }, {
    text = true
  }):wait()

  if output.code > 0 or #output.stderr > 0 then
    vim.notify('Error: running stat on file\n' .. output.stderr,
      vim.log.levels.ERROR, { history = false })
    return
  end

  local lines = vim.split(output.stdout, '\n')
  if lines[#lines] == '' then table.remove(lines) end
  local max_line_length = vim.iter(lines)
      :map(function(l) return #l, nil end)
      :fold(0, function(acc, v)
        ---@cast v integer
        return math.max(v, acc)
      end)

  require('snacks').win({
    text = lines,
    anchor = 'NE',
    title_pos = 'center',
    title = ' ' .. vim.fn.fnamemodify(item.file, ':t') .. ' ',
    backdrop = false,
    relative = 'cursor',
    height = #lines,
    width = max_line_length + 4,
    fixbuf = true,
    scratch_ft = 'help',
    border = 'rounded',
    minimal = true,
    row = #lines / -2,
    col = -1,
    bo = { modifiable = false },
    wo = { signcolumn = 'yes:1' },
  })
end

return M;
