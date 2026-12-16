return {
  {
    -- https://github.com/nvim-treesitter/nvim-treesitter
    "nvim-treesitter/nvim-treesitter",
    -- defaults: https://www.lazyvim.org/plugins/treesitter#nvim-treesitter
    opts = {
      -- Added to LazyVim's parsers, which it installs on startup. Opening a file doesn't install its parser
      ensure_installed = {
        "latex", -- snacks.nvim finds the math in Markdown with it
        "systemverilog", -- also Verilog's
      },
    },
  },
}
