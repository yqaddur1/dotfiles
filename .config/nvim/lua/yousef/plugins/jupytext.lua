return {
  "GCBallesteros/jupytext.nvim",
  dependencies = { "quarto-dev/quarto-nvim" },
  ft = { "markdown", "quarto", "python" },
  lazy = false,
  config = function()
    require("jupytext").setup({
      style = "quarto",
      output_extension = "qmd",
      force_ft = "quarto",
    })
  end,
}
