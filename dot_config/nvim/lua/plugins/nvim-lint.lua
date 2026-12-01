return {
  {
    -- https://github.com/mfussenegger/nvim-lint
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        -- rumdl's language server lints Markdown, in place of the markdown extra's markdownlint-cli2: see mason.lua
        markdown = {},
      },
    },
  },
}
