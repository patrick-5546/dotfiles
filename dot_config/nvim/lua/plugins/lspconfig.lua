return {
  {
    -- https://github.com/neovim/nvim-lspconfig
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- rumdl's language server does its job
        marksman = { enabled = false },
        verible = {
          -- Verible publishes its diagnostics, and also answers requests for them, so Neovim would show each one
          -- twice. Neovim only requests them from a server that says it answers
          on_init = function(client)
            client.server_capabilities.diagnosticProvider = nil
          end,
        },
      },
    },
  },
}
