return {
  {
    -- https://github.com/neovim/nvim-lspconfig
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        verible = {
          on_init = function(client)
            local capabilities = client.server_capabilities
            -- Verible publishes its diagnostics, and also answers requests for them, so Neovim would show each one
            -- twice. Neovim only requests them from a server that says it answers
            capabilities.diagnosticProvider = nil
            -- slang-server answers these from slang's analysis of the whole project; Verible only knows the open
            -- files, and its answers would repeat slang-server's, so gd would list the definition twice rather than
            -- jump to it
            capabilities.definitionProvider = nil
            capabilities.documentHighlightProvider = nil
            capabilities.documentSymbolProvider = nil
            capabilities.hoverProvider = nil
            capabilities.referencesProvider = nil
            capabilities.renameProvider = nil
          end,
        },
      },
    },
  },
}
