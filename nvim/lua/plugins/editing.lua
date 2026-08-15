return {
  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    init = function()
      -- vim.g.nvim_surround_no_mappings = true
    end,
    -- config = function()
    --   require("nvim-surround").setup()
    --   vim.keymap.set("i", "<C-g>l", "<Plug>(nvim-surround-insert)")
    --   vim.keymap.set("i", "<C-g>L", "<Plug>(nvim-surround-insert-line)")
    --   vim.keymap.set("n", "yl",  "<Plug>(nvim-surround-normal)")
    --   vim.keymap.set("n", "yll", "<Plug>(nvim-surround-normal-cur)")
    --   vim.keymap.set("n", "yL",  "<Plug>(nvim-surround-normal-line)")
    --   vim.keymap.set("n", "yLL", "<Plug>(nvim-surround-normal-cur-line)")
    --   vim.keymap.set("x", "L",   "<Plug>(nvim-surround-visual)")
    --   vim.keymap.set("x", "gL",  "<Plug>(nvim-surround-visual-line)")
    --   vim.keymap.set("n", "dl",  "<Plug>(nvim-surround-delete)")
    --   vim.keymap.set("n", "cl",  "<Plug>(nvim-surround-change)")
    --   vim.keymap.set("n", "cL",  "<Plug>(nvim-surround-change-line)")
    -- end,
  },
}
