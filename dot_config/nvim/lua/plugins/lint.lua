return {
  {
    -- https://github.com/mfussenegger/nvim-lint
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        -- rumdl's language server lints Markdown (see mason.lua), and nvim-lint's own rumdl linter would show each
        -- problem twice
        markdown = {},
      },
    },
  },
}
