return {
  {
    -- https://github.com/stevearc/conform.nvim
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        -- In place of the markdown extra's Prettier and markdownlint-cli2, which reformat the extensions of Python
        -- Markdown, such as admonitions. rumdl reads each project's settings, from .rumdl.toml or pyproject.toml, or
        -- else ~/.config/rumdl/rumdl.toml
        markdown = { "rumdl", "markdown-toc" },
      },
    },
  },
}
