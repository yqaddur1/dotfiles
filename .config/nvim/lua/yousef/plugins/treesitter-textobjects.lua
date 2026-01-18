return {
  "nvim-treesitter/nvim-treesitter-textobjects",
  branch = "main",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  config = function()
    local ts_textobjects = require("nvim-treesitter-textobjects")

    ts_textobjects.setup({
      select = {
        enable = true,
        lookahead = true,
        selection_modes = {
          ["@code_cell.outer"] = "V",  -- linewise
          ["@code_cell.inner"] = "v",  -- charwise
        },
        include_surrounding_whitespace = false,
      },

      move = {
        enable = true,
        set_jumps = true, -- add to jumplist
      },

      swap = {
        enable = true,
        swap_next = {
          ["<leader>sbl"] = "@code_cell.outer",
        },
        swap_previous = {
          ["<leader>sbh"] = "@code_cell.outer",
        },
      },
    })

    local ts_select = require("nvim-treesitter-textobjects.select")
    local ts_move = require("nvim-treesitter-textobjects.move")
    local ts_repeat_move = require("nvim-treesitter-textobjects.repeatable_move")

    -- textobject keymaps for code cells
    vim.keymap.set({ "x", "o" }, "ic", function()
      ts_select.select_textobject("@code_cell.inner", "textobjects")
    end, { desc = "Select inner code cell" })

    vim.keymap.set({ "x", "o" }, "ac", function()
      ts_select.select_textobject("@code_cell.outer", "textobjects")
    end, { desc = "Select around code cell" })

    -- move between cells
    vim.keymap.set({ "n", "x", "o" }, "]b", function()
      ts_move.goto_next_start("@code_cell.outer", "textobjects")
    end, { desc = "Go to next code cell start" })

    vim.keymap.set({ "n", "x", "o" }, "[b", function()
      ts_move.goto_previous_start("@code_cell.outer", "textobjects")
    end, { desc = "Go to previous code cell start" })

    -- make movement repeatable with ; and ,
    vim.keymap.set({ "n", "x", "o" }, ";", ts_repeat_move.repeat_last_move_next, { desc = "Repeat last move forward" })
    vim.keymap.set({ "n", "x", "o" }, ",", ts_repeat_move.repeat_last_move_previous, { desc = "Repeat last move backward" })
  end,
}