-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.g.autoformat = false

vim.g.lazyvim_python_lsp = "pyrefly"

-- So a killed nvim doesn't leave "swap file already exists" prompts
vim.opt.swapfile = false

-- Nothing uses these remote plugin providers, and :checkhealth warns about them
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
