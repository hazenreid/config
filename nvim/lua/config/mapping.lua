local lsp = require("config.lsp.common")

local modes = {"n", "v", "o"}

---BASE-----------------------------
-- cursor
vim.keymap.set(modes, "s", "h")
vim.keymap.set(modes, "S", "^")
vim.keymap.set(modes, "t", "j")
vim.keymap.set(modes, "T", "L")
vim.keymap.set(modes, "r", "k")
vim.keymap.set(modes, "R", "H")
vim.keymap.set(modes, "e", "l")
vim.keymap.set(modes, "E", "$")
vim.keymap.set(modes, "j", "b")
vim.keymap.set(modes, "J", "ge")
vim.keymap.set(modes, "u", "e")
vim.keymap.set(modes, "U", "w")
vim.keymap.set(modes, "w", "t")
vim.keymap.set(modes, "W", "T")
vim.keymap.set(modes, "m", "%")
-- modes
vim.keymap.set(modes, "l", "s")
vim.keymap.set(modes, "L", "R")
vim.keymap.set({'n', 'o'}, "<Space>", "v")
vim.keymap.set('v', "<Space>", function()
  local mode = vim.fn.mode()
  if mode == 'v' then
    vim.api.nvim_feedkeys('V', 'n', false)
  elseif mode == 'V' then
    vim.api.nvim_feedkeys('\x16', 'n', false)
  else
    vim.api.nvim_feedkeys('v', 'n', false)
  end
end)
-- Editing
vim.keymap.set(modes, "<Backspace>", "x")
vim.keymap.set(modes, "x", "u")
vim.keymap.set(modes, "X", "<c-r>")
vim.keymap.set(modes, "v", ":join<CR>")
vim.keymap.set(modes, "V", ":join!<CR>")
-- Etc
vim.keymap.set(modes, "b", "g;")
vim.keymap.set(modes, "B", "g,")
vim.keymap.set(modes, "k", function()
  vim.diagnostic.jump({count=1, float=true})
end)
vim.keymap.set(modes, "K", function()
  vim.diagnostic.jump({count=-1, float=true})
end)
vim.keymap.set(modes, "<c-y>", function()
  vim.cmd('normal! "zy')
  vim.fn.system({ "tmux", "load-buffer", "-" }, vim.fn.getreg("z"))
end)
vim.keymap.set(modes, "<c-p>", function()
  require("telescope.builtin").registers()
end)
vim.keymap.set(modes, "<Tab>", vim.lsp.buf.hover)
vim.keymap.set("i", "<CR>", function()
  lsp.completion_confirm("<CR>")
end)
vim.keymap.set('i', '<Tab>', function()
  if vim.snippet.active({ direction = 1 }) then
    vim.snippet.jump(1)
  else
    lsp.completion_next("<Tab>")
  end
end)
vim.keymap.set({ 'i', 's' }, '<S-Tab>', function()
  if vim.snippet.active({ direction = -1 }) then
    vim.snippet.jump(-1)
  end
end)
vim.keymap.set(modes, "h", "za")
vim.keymap.set(modes, "H", "zR")
vim.keymap.set(modes, "+", "<c-a>")
vim.keymap.set(modes, "-", "<c-x>")
vim.keymap.set(modes, "<c-n>", ":noh<CR>")
------------------------------------

---Leader---------------------------
local function leader_map(lhs, rhs)
	local run = function()
		if type(rhs) == "function" then
			rhs()
		else
			vim.cmd(rhs)
		end
	end

	vim.keymap.set({"n", "v", "o"}, "<leader>" .. lhs, run)
	vim.keymap.set("i", "<leader>" .. lhs, function()
		vim.cmd("stopinsert")
		run()
	end)
end
local function normal_win_attach(picker_opts)
  local current_win = vim.api.nvim_get_current_win()
  local target_win = current_win
  local buf = vim.api.nvim_win_get_buf(current_win)
  if vim.api.nvim_get_option_value("buftype", { buf = buf }) ~= "" then
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local b = vim.api.nvim_win_get_buf(win)
      if vim.api.nvim_get_option_value("buftype", { buf = b }) == "" then
        target_win = win
        break
      end
    end
  end

  picker_opts.attach_mappings = function(prompt_bufnr, _)
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    actions.select_default:replace(function()
      local selection = action_state.get_selected_entry()
      actions.close(prompt_bufnr)
      if selection then
        vim.api.nvim_set_current_win(target_win)
        vim.cmd("edit " .. vim.fn.fnameescape(selection.path or selection[1]))
      end
    end)
    return true
  end
  return picker_opts
end
local function jump_in_cwd(direction)
  local jumplist, current_pos = unpack(vim.fn.getjumplist())
  local cwd = vim.fn.getcwd()
  local step = direction == "back" and -1 or 1
  local i = current_pos + step
  while i >= 0 and i < #jumplist do
    local entry = jumplist[i + 1]
    local filepath = vim.api.nvim_buf_get_name(entry.bufnr)
    if vim.startswith(filepath, cwd .. "/") then
      local count = math.abs(i - current_pos)
      local key = direction == "back" and "<C-o>" or "<C-i>"
      vim.api.nvim_feedkeys(
        vim.api.nvim_replace_termcodes(tostring(count) .. key, true, false, true),
        "n", false
      )
      return
    end
    i = i + step
  end
end
-- Windows
leader_map("s", "wincmd h")
leader_map("t", "wincmd j")
leader_map("r", "wincmd k")
leader_map("e", "wincmd l")
leader_map("h", "split")
leader_map("H", "vsplit")
leader_map("+", "resize +5")
leader_map("-", "resize -5")
leader_map("/", "vertical resize -5")
leader_map("*", "vertical resize +5")
leader_map("=", "wincmd =")
-- Cursor
leader_map("b", function() jump_in_cwd("back") end)
leader_map("B", function() jump_in_cwd("forward") end)
leader_map("k", function()
  if not pcall(vim.cmd, "cnext") then vim.cmd("cfirst") end
end)
leader_map("K", function()
  if not pcall(vim.cmd, "cprev") then vim.cmd("clast") end
end)
-- Etc
leader_map("n", function()
  require("telescope").extensions.file_browser.file_browser(
    normal_win_attach({ path = vim.fn.expand("%:p:h"), select_buffer = true })
  )
end)
leader_map("u", function()
  local aerial = require("aerial")
  if aerial.is_open() then
    aerial.close()
  else
    aerial.open({ focus = true })
  end
end)
leader_map("f", function()
  require("telescope.builtin").find_files(normal_win_attach({}))
end)
leader_map("l", function()
  require("telescope.builtin").buffers()
end)
vim.keymap.set("i", "<leader><Tab>", function()
  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes("<C-x><C-o>", true, false, true),
    "n",
    false
  )
end)
leader_map("q", function()
  local current_win = vim.api.nvim_get_current_win()

  for _, win in ipairs(vim.fn.getwininfo()) do
    if win.quickfix == 1 then
      vim.cmd("cclose")
      return
    end
  end

  vim.cmd("copen")
  vim.api.nvim_set_current_win(current_win)
end)
leader_map("c", function()
  local real_wins = vim.tbl_filter(function(win)
    local buf = vim.api.nvim_win_get_buf(win)
    return vim.api.nvim_get_option_value("buftype", { buf = buf }) == ""
  end, vim.api.nvim_list_wins())
  if #real_wins <= 1 then
    vim.cmd("wqall")
  else
    vim.cmd("close")
  end
end)
------------------------------------

---GoTo-----------------------------
vim.keymap.set(modes, "gi", vim.lsp.buf.incoming_calls)
vim.keymap.set(modes, "go", vim.lsp.buf.outgoing_calls)
vim.keymap.set(modes, "g<Space>", vim.lsp.buf.implementation)
vim.keymap.set(modes, "gd", vim.lsp.buf.definition)
vim.keymap.set(modes, "gD", vim.lsp.buf.declaration)
vim.keymap.set(modes, "gr", vim.lsp.buf.references)
vim.keymap.set(modes, "gn", vim.lsp.buf.rename)
vim.keymap.set(modes, "gk", vim.lsp.buf.code_action)
------------------------------------
