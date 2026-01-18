local function keys(str)
  return function()
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(str, true, false, true), "m", true)
  end
end

local hydra = require("hydra")
hydra({
  name = "QuartoNavigator",
 
  hint = [[
   _j_/_k_: move down/up   _r_: run cell
   _l_: run line   _R_: run above
   ^ ^     <ESC>/q: exit ]],
  config = {
    color = "pink",
    invoke_on_body = true,
    hint = { float_opts = { border = "rounded" } },
  },
  mode = { "n" },
  body = "<localleader>j",
  heads = {
    { "j", keys("]b") },
    { "k", keys("[b") },
    { "r", function()
        -- move cursor into the code cell body
        vim.cmd("normal! j")
        require("quarto.runner").run_cell()
      end,
      { desc = "Run cell" }
    },
    { "l", function()
      vim.cmd("normal! j")
      require("quarto.runner").run_line()
    end,
      { desc = "Run line" }
    },
    { "R", function()
        vim.cmd("normal! j")
        require("quarto.runner").run_above()
      end,
      { desc = "Run above" }
    },
    { "<esc>", nil, { exit = true } },
    { "q", nil, { exit = true } },
  },
})