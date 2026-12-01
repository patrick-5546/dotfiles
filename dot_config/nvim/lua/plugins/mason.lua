return {
  {
    -- https://github.com/williamboman/mason.nvim
    "mason-org/mason.nvim",
    -- registry: https://mason-registry.dev/registry/list
    opts = function(_, opts)
      -- rumdl lints and formats Markdown instead: see conform.lua and nvim-lint.lua
      opts.ensure_installed = vim.tbl_filter(function(name)
        return name ~= "markdownlint-cli2"
      end, opts.ensure_installed or {})
      -- The language servers that Mason installs start by themselves, through mason-lspconfig
      vim.list_extend(opts.ensure_installed, {
        "rumdl", -- Markdown
        "verible", -- SystemVerilog
      })
    end,
  },
}
