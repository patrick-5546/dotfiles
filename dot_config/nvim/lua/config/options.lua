-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Disable autoformat
vim.g.autoformat = false

-- LSP Server to use for Python.
vim.g.lazyvim_python_lsp = "pyrefly"

-- No swap files, so a killed nvim doesn't leave "swap file already exists" prompts
vim.opt.swapfile = false

-- Disable unused remote plugin providers (silences :checkhealth warnings)
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
