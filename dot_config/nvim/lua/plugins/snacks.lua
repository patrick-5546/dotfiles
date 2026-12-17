-- The browser that mmdc draws Mermaid diagrams in
for _, chrome in ipairs({
  "google-chrome-stable",
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
}) do
  if vim.fn.executable(chrome) == 1 then
    vim.env.PUPPETEER_EXECUTABLE_PATH = vim.fn.exepath(chrome)
    break
  end
end

return {
  {
    -- https://github.com/patrick-5546/snacks.nvim: my fork of https://github.com/folke/snacks.nvim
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
      -- needs Ghostty (kitty graphics protocol) and tmux allow-passthrough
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
      },
    },
  },
}
