vim.cmd("let g:netrw_liststyle = 3")

local opt = vim.opt

opt.relativenumber = true
opt.number = true

-- tabs & indentation
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true

opt.wrap = false

-- search settings
opt.ignorecase = true
opt.smartcase = true

opt.cursorline = true

opt.termguicolors = true
opt.background = "dark"
opt.signcolumn = "yes"

opt.backspace = "indent,eol,start"

opt.clipboard:append("unnamedplus")

opt.splitright = true
opt.splitbelow = true

-- MOLTEN CONFIG
vim.g.molten_auto_open_output = false
vim.g.molten_image_provider = "image.nvim"
vim.g.molten_wrap_output = true
vim.g.molten_virt_text_output = true
vim.g.molten_virt_lines_off_by_1 = true
vim.g.python3_host_prog = vim.fn.expand("~/.virtualenvs/neovim/bin/python3")

-- Only set up JUPYTER_PATH and fix kernel if a .venv exists
local cwd = vim.fn.getcwd()
local venv_path = cwd .. "/.venv"

if vim.fn.isdirectory(venv_path) == 1 then
  vim.env.JUPYTER_PATH = table.concat({
    venv_path .. "/share/jupyter/kernels/python3",  -- add your venv kernels
  }, ":")

  -- Automatically update the kernel JSON to point to the current project's .venv Python
  local function fix_venv_kernel(kernel_name)
    local kernel_dir = vim.env.JUPYTER_PATH or vim.fn.expand("~") .. "/Library/Jupyter/kernels/" .. kernel_name
    local kernel_json = kernel_dir .. "/kernel.json"

    -- Path to the current project's venv Python
    local venv_python = venv_path .. "/bin/python3"

    -- Read kernel.json
    local f = io.open(kernel_json, "r")
    if not f then
      vim.notify("Kernel JSON not found: " .. kernel_json, vim.log.levels.ERROR)
      return
    end
    local content = f:read("*a")
    f:close()

    -- Decode JSON
    local ok, kernel = pcall(vim.fn.json_decode, content)
    if not ok then
      vim.notify("Failed to decode kernel.json: " .. kernel_json, vim.log.levels.ERROR)
      return
    end

    -- Only update if needed
    if kernel.argv[1] ~= venv_python then
      kernel.argv[1] = venv_python  -- JSON is 1-based in Lua table

      -- Write back
      local f = io.open(kernel_json, "w")
      if not f then
        vim.notify("Failed to write kernel.json: " .. kernel_json, vim.log.levels.ERROR)
        return
      end
      f:write(vim.fn.json_encode(kernel))
      f:close()

      vim.notify("Updated kernel JSON for " .. kernel_name .. " → " .. venv_python)
    end
  end

  -- Only fix the `.venv` kernel
  fix_venv_kernel(".venv")
end