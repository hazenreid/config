vim.opt.viewoptions = {"folds", "cursor"}
vim.opt.foldlevelstart = 99

local from_quickfix = false
local qf_wins = {}
local skip_loadview = false

vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  callback = function()
    from_quickfix = true
  end,
})

vim.api.nvim_create_autocmd("WinClosed", {
  callback = function(args)
    qf_wins[tonumber(args.match)] = nil
  end,
})

vim.api.nvim_create_autocmd({"BufLeave", "BufWinLeave", "VimLeavePre"}, {
  callback = function()
    if vim.bo.buftype == "" then
      vim.cmd("silent! mkview!")
    end
  end,
})

vim.api.nvim_create_autocmd("BufWinEnter", {
  callback = function()
    local win = vim.api.nvim_get_current_win()

    if vim.bo.buftype == "quickfix" then
      local is_new = not qf_wins[win]
      qf_wins[win] = true
      if is_new then
        skip_loadview = true
        vim.cmd("wincmd p")
        skip_loadview = false
      end
      return
    end

    if skip_loadview or vim.bo.buftype ~= "" then return end

    local is_qf = from_quickfix
    from_quickfix = false

    vim.schedule(function()
      vim.schedule(function()
        if is_qf then
          local pos = vim.api.nvim_win_get_cursor(win)
          vim.cmd("silent! loadview")
          vim.api.nvim_win_set_cursor(win, pos)
        else
          vim.cmd("silent! loadview")
        end
      end)
    end)
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = require("config.lsp.common").get_languages(),
  callback = function()
    if not pcall(vim.treesitter.start) then return end
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    vim.opt_local.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.opt_local.foldmethod = 'expr'
  end,
})
