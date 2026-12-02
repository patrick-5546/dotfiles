return {
  {
    -- https://github.com/folke/persistence.nvim
    "folke/persistence.nvim",
    opts = {
      branch = false,
    },
    config = function(_, opts)
      local persistence = require("persistence")
      persistence.setup(opts)
      -- Tools that open $EDITOR start Neovim on files, and their sessions would replace the folder's, so Neovim started
      -- on files saves none until you restore one
      local args = vim.fn.argv() --[[@as string[] ]]
      for _, arg in ipairs(args) do
        if vim.fn.isdirectory(arg) == 0 then
          persistence.stop()
          vim.api.nvim_create_autocmd("User", {
            pattern = "PersistenceLoadPost",
            once = true,
            callback = persistence.start,
          })
          break
        end
      end
    end,
  },
}
