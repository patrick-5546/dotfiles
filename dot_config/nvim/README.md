# Neovim

My Neovim configuration, which chezmoi installs in `~/.config/nvim`. It's based on [LazyVim](https://www.lazyvim.org)
and started from its [starter](https://github.com/LazyVim/starter), whose [LICENSE](LICENSE) it keeps.

## Changes from the starter

- [`lua/config/lazy.lua`](lua/config/lazy.lua):
  - [Extras](https://www.lazyvim.org/extras): the snacks explorer and picker, Markdown, Python, chezmoi and dotfiles
  - netrw and luarocks are disabled
  - Plugin updates are notified
- [`lua/config/options.lua`](lua/config/options.lua):
  - No format on save
  - pyrefly is the Python language server
  - No swap files
  - Remote plugin providers are disabled
- [`lua/config/keymaps.lua`](lua/config/keymaps.lua):
  - `d`, `c`, `x` and their capitals delete without copying. With `<leader>` before them they cut, except for
    `<leader>c` and `<leader>x` in normal mode
  - Ctrl+Backspace deletes the previous word in insert mode
  - `y` in visual mode leaves the cursor where it was
- [`lua/config/autocmds.lua`](lua/config/autocmds.lua): `*.llc_repl` and `*.bpred` files are C++
- [`lua/plugins`](lua/plugins), a file for each plugin, named after it without `nvim-`, `vim-` or `.nvim`:
  - [`chezmoi.lua`](lua/plugins/chezmoi.lua): saving a file in chezmoi's source doesn't apply it
  - [`conform.lua`](lua/plugins/conform.lua): formats Markdown with rumdl, then markdown-toc
  - [`lint.lua`](lua/plugins/lint.lua): doesn't run markdownlint-cli2
  - [`lspconfig.lua`](lua/plugins/lspconfig.lua): Verible's problems show once, and it leaves definitions,
    references, renames, hovers, symbols and highlights to slang-server
  - [`lualine.lua`](lua/plugins/lualine.lua): shows up to 8 parts of the file's path, not 3
  - [`mason.lua`](lua/plugins/mason.lua): installs rumdl, slang-server and Verible, and not markdownlint-cli2
  - [`persistence.lua`](lua/plugins/persistence.lua):
    - A session for each folder, not each branch
    - None when Neovim starts on files, as tools that open `$EDITOR` do, until you restore one
  - [`render-markdown.lua`](lua/plugins/render-markdown.lua): nothing fills the space around code blocks' language
    names
  - [`snacks.lua`](lua/plugins/snacks.lua):
    - My fork, whose status column shows relative and absolute line numbers separately
    - Ctrl+P finds files
    - A custom dashboard header
    - Images show in image files, and inline in Markdown
    - The file and grep pickers, and the explorer, include hidden files
  - [`tmux-navigator.lua`](lua/plugins/tmux-navigator.lua): Ctrl+H, J, K and L move between Neovim windows and tmux
    panes. Not on Windows, which has no tmux
  - [`tokyonight.lua`](lua/plugins/tokyonight.lua): the night style
  - [`treesitter.lua`](lua/plugins/treesitter.lua): installs the SystemVerilog parser
