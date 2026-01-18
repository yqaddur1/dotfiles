local hydras_dir = vim.fn.stdpath("config") .. "/lua/yousef/core/hydras/"
local files = vim.fn.globpath(hydras_dir, "*.lua", true, true)

for _, file in ipairs(files) do
  if not file:match("init%.lua$") then
    local mod = file
      :gsub(vim.fn.stdpath("config") .. "/lua/", "")
      :gsub("%.lua$", "")
      :gsub("/", ".")

    local ok, hydra_module = pcall(require, mod)
    if not ok then
      vim.notify("Failed to load Hydra module: " .. mod .. "\n" .. tostring(hydra_module), vim.log.levels.ERROR)
    else
      -- Only call setup if it exists and is a function
      if type(hydra_module) == "table" and type(hydra_module.setup) == "function" then
        local ok2, err = pcall(hydra_module.setup)
        if not ok2 then
          vim.notify("Error running setup for Hydra: " .. mod .. "\n" .. err, vim.log.levels.ERROR)
        end
      end
      -- If hydra_module is not a table, just ignore it (your hydra file runs immediately)
    end
  end
end