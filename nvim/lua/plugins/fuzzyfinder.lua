return {
	{
		'nvim-telescope/telescope.nvim',
		dependencies = {
			'nvim-lua/plenary.nvim',
      "nvim-telescope/telescope-file-browser.nvim",
		},
    config = function()
      local fb_actions = require("telescope._extensions.file_browser.actions")
      require("telescope").setup{
        defaults = {
          get_selection_window = function()
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              local buf = vim.api.nvim_win_get_buf(win)
              if vim.api.nvim_get_option_value("buftype", { buf = buf }) == "" then
                return win
              end
            end
            return 0
          end,
          mappings = {
            i = {
              ["<esc>"] = "close",
            },
            n = {
              ["t"] = "move_selection_next",
              ["r"] = "move_selection_previous",
              ["e"] = "select_default",
              ["/"] = function()
                vim.api.nvim_feedkeys(
                  vim.api.nvim_replace_termcodes("i", true, false, true),
                  "n",
                  false
                )
              end,
            },
          },
          prompt_prefix = "/ ",
          path_display = {
            filename_first = {
                reverse_directories = true
            }
          },
        },
        pickers = {
          buffers = {
            initial_mode = "normal",
            mappings = {
              n = {
                ["s"] = "delete_buffer",
              }
            }
          }
        },
        extensions = {
          file_browser = {
            hijack_netrw = true,
            initial_mode = "normal",
            grouped = true,
            hide_parent_dir = true,
            sorting_strategy = "ascending",
            mappings = {
              n = {
                ["s"] = fb_actions.goto_parent_dir,
                ["."] = fb_actions.toggle_hidden,
                ["c"] = fb_actions.create,
                ["n"] = fb_actions.rename,
              }
            }
          },
        },
      }

      require("telescope").load_extension("file_browser")

      vim.api.nvim_create_autocmd("VimEnter", {
        callback = function ()
          if vim.fn.argc() == 0 and vim.bo.buftype == "" then
            vim.schedule(function()
              require("telescope").extensions.file_browser.file_browser()
            end)
          end
        end
      })
    end,
  }
}
