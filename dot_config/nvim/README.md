# Neovim

My Neovim configuration, based on [LazyVim](https://www.lazyvim.org) and started from its
[starter](https://github.com/LazyVim/starter), whose [LICENSE](LICENSE) this keeps. chezmoi installs it in
`~/.config/nvim` on Linux, macOS and Windows.

- [`lua/config/lazy.lua`](lua/config/lazy.lua): installs [lazy.nvim](https://lazy.folke.io), which loads LazyVim, the
  [extras](https://www.lazyvim.org/extras) I use, and my plugin specs
- [`lua/config`](lua/config): my options, keymaps and autocmds, on top of LazyVim's
- [`lua/plugins`](lua/plugins): a file for each plugin that I add or change, named after it without `nvim-`, `vim-` or
  `.nvim`
- [`lazy-lock.json`](lazy-lock.json): the plugins' versions, which `:Lazy update` updates

[Mason](https://github.com/mason-org/mason.nvim) installs the language servers, linters and formatters that LazyVim and
the extras use, and these, in [`lua/plugins/mason.lua`](lua/plugins/mason.lua):

- [rumdl](https://github.com/rvben/rumdl) for Markdown, instead of markdownlint-cli2. It reads each project's
  `.rumdl.toml`, or `[tool.rumdl]` in `pyproject.toml`
- [Verible](https://github.com/chipsalliance/verible) for SystemVerilog and Verilog

Their language servers lint as you type. Format on save is off, so format with `<leader>cf`.

CI checks that Neovim is ready to use the first time it starts on a new machine with each OS:
[`.github/check-nvim.lua`](../../.github/check-nvim.lua).
