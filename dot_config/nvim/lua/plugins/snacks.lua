return {
  {
    -- https://github.com/patrick-5546/snacks.nvim: my fork of https://github.com/folke/snacks.nvim, whose
    -- statuscolumn separates the relative and absolute line numbers
    "patrick-5546/snacks.nvim",
    keys = {
      -- mimic vs code quick open
      { "<C-p>", LazyVim.pick("files"), desc = "Find Files (Root Dir)" },
      -- { "<C-p>", function() Snacks.picker.smart() end, desc = "Smart Find Files" },
    },
    opts = {
      dashboard = {
        preset = {
          -- generated using https://patorjk.com/software/taag/#p=display&v=0&f=ANSI%20Shadow&t=VIMTRICK
          header = [[
██╗   ██╗██╗███╗   ███╗████████╗██████╗ ██╗ ██████╗██╗  ██╗
██║   ██║██║████╗ ████║╚══██╔══╝██╔══██╗██║██╔════╝██║ ██╔╝
██║   ██║██║██╔████╔██║   ██║   ██████╔╝██║██║     █████╔╝ 
╚██╗ ██╔╝██║██║╚██╔╝██║   ██║   ██╔══██╗██║██║     ██╔═██╗ 
 ╚████╔╝ ██║██║ ╚═╝ ██║   ██║   ██║  ██║██║╚██████╗██║  ██╗
  ╚═══╝  ╚═╝╚═╝     ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝ ╚═════╝╚═╝  ╚═╝
          ]],
        },
      },
      -- show images in image files and inline in markdown; needs Ghostty
      -- (kitty graphics protocol) and tmux allow-passthrough
      image = { enabled = true },
      picker = {
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = {
            hidden = true,
            -- layout = {
            --   layout = {
            --     position = "right",
            --   },
            -- },
          },
        },
        formatters = {
          file = {
            truncate = 60,
          },
        },
      },
    },
  },
}
