return {
  "benlubas/molten-nvim",
  version = "^1.0.0",
  dependencies = { "3rd/image.nvim" },
  init = function()
    -- basic Molten config
    vim.g.molten_image_provider = "image.nvim"
    vim.g.molten_output_win_max_height = 20
  end,
  config = function()
    --local molten = require("molten")

    -- Helper function to auto-import notebook outputs
    local imb = function(e)
      vim.schedule(function()
        local kernels = vim.fn.MoltenAvailableKernels()
        local try_kernel_name = function()
          local f = io.open(e.file, "r")
          local metadata = vim.json.decode(f:read("a"))["metadata"]
          f:close()
          return metadata.kernelspec.name
        end

        local ok, kernel_name = pcall(try_kernel_name)
        if not ok or not vim.tbl_contains(kernels, kernel_name) then
          kernel_name = nil
          local venv = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX")
          if venv ~= nil then
            kernel_name = string.match(venv, "/.+/(.+)")
          end
        end

        if kernel_name ~= nil and vim.tbl_contains(kernels, kernel_name) then
          vim.cmd(("MoltenInit %s"):format(kernel_name))
        end

        vim.cmd("MoltenImportOutput")
      end)
    end

    -- Automatically import output chunks from a Jupyter notebook
    vim.api.nvim_create_autocmd("BufAdd", {
      pattern = { "*.ipynb" },
      callback = imb,
    })

    -- Catch files opened directly via nvim ./file.ipynb
    vim.api.nvim_create_autocmd("BufEnter", {
      pattern = { "*.ipynb" },
      callback = function(e)
        if vim.api.nvim_get_vvar("vim_did_enter") ~= 1 then
          imb(e)
        end
      end,
    })

    -- Automatically export output chunks to a Jupyter notebook on write
    vim.api.nvim_create_autocmd("BufWritePost", {
      pattern = { "*.ipynb" },
      callback = function()
        if require("molten.status").initialized() == "Molten" then
          vim.cmd("silent MoltenExportOutput!")
        end
      end,
    })

    -- --- Python-specific tweaks ---
    vim.api.nvim_create_autocmd("BufEnter", {
      pattern = "*.py",
      callback = function(e)
        if string.match(e.file, ".otter.") then return end
        if require("molten.status").initialized() == "Molten" then
          vim.fn.MoltenUpdateOption("virt_lines_off_by_1", false)
          vim.fn.MoltenUpdateOption("virt_text_output", false)
        else
          vim.g.molten_virt_lines_off_by_1 = false
          vim.g.molten_virt_text_output = false
        end
      end,
    })

    -- Undo Python-specific tweaks when returning to Markdown/Quarto/Notebook
    vim.api.nvim_create_autocmd("BufEnter", {
      pattern = { "*.qmd", "*.md", "*.ipynb" },
      callback = function(e)
        if string.match(e.file, ".otter.") then return end
        if require("molten.status").initialized() == "Molten" then
          vim.fn.MoltenUpdateOption("virt_lines_off_by_1", true)
          vim.fn.MoltenUpdateOption("virt_text_output", true)
        else
          vim.g.molten_virt_lines_off_by_1 = true
          vim.g.molten_virt_text_output = true
        end
      end,
    })
    
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "ipynb",
      callback = function()
        vim.b.markdown_fenced_languages = nil  -- example: disable renderer features
        vim.opt_local.conceallevel = 0
      end,
    })
    local function get_kernel_name()
      -- Try to get the current venv/conda environment name
      local venv = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX")
      if venv then
        return string.match(venv, "/([^/]+)$")
      end
      return "python3"  -- fallback
    end

    -- Provide a command to create a blank new Python notebook
    local default_notebook_template = [[
      {
        "cells": [
          {
            "cell_type": "markdown",
            "metadata": {},
            "source": [
              ""
            ]
          }
        ],
        "metadata": {
          "kernelspec": {
            "display_name": "%s",
            "language": "python",
            "name": "%s"
          },
          "language_info": {
            "codemirror_mode": { "name": "ipython" },
            "file_extension": ".py",
            "mimetype": "text/x-python",
            "name": "python",
            "nbconvert_exporter": "python",
            "pygments_lexer": "ipython3"
          }
        },
        "nbformat": 4,
        "nbformat_minor": 5
      }
    ]]

    local function new_notebook(filename)
      local path = filename .. ".ipynb"
      local file = io.open(path, "w")
      if file then
        local kernel_name = get_kernel_name()
        file:write(string.format(default_notebook_template, kernel_name, "python3"))
        file:close()
        vim.cmd("edit " .. path)
      else
        print("Error: Could not open new notebook file for writing.")
      end
    end

    vim.api.nvim_create_user_command('NewNotebook', function(opts)
      new_notebook(opts.args)
    end, {
      nargs = 1,
      complete = 'file'
    })
  end,
}