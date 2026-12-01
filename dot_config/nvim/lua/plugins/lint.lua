return {
  {
    -- https://github.com/mfussenegger/nvim-lint
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        -- None, to drop the markdown extra's markdownlint-cli2. rumdl's language server lints Markdown instead (see
        -- mason.lua), so nvim-lint's own rumdl linter would show each problem twice
        markdown = {},
      },
    },
  },
}
