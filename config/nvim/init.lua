-- Function to safely load modules
local function load_module(module_name)
    local ok, mod = pcall(require, module_name)
    if not ok then
        print("Error loading module '" .. module_name .. "':")
        print(mod)  -- Print the error message
        return nil
    end
    return mod
end

-- Leader must be set before lazy.nvim loads any plugin
vim.g.mapleader = " "

-- Load modules with error handling
load_module('config.lazy')
load_module('settings')
load_module('mappings')
