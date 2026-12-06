-- Checks that Neovim is ready to use the first time it starts after the
-- dotfiles install: lazy.nvim installs the plugins, Mason installs the tools
-- and language servers, nvim-treesitter builds the parsers, the language
-- servers start for Python, Markdown and SystemVerilog files, and conform
-- formats Markdown with rumdl. The test scripts run it on a new Python file:
--   nvim --headless check.py -S check-nvim.lua
-- It reports what it checked and the problems it finds on stderr, and exits
-- with status 1 if there are any.

local report = {} ---@type string[]
local function say(message)
  report[#report + 1] = message
end

local problems = {} ---@type string[]
local function problem(message)
  problems[#problems + 1] = message
end

-- Waits until done() returns true, for at most the given number of minutes
local function wait(minutes, done)
  return vim.wait(minutes * 60 * 1000, done, 1000)
end

-- Opening the file can already have started Mason's installs, so record their
-- errors before they can fail. An error here would stop the check from
-- running, so it's reported instead
local install_errors = {} ---@type table<string, string>
local watching, watch_error = pcall(function()
  require("mason-registry"):on("package:install:failed", function(pkg, err)
    install_errors[pkg.name] = type(err) == "string" and err or vim.inspect(err)
  end)
end)
if not watching then
  problem("Can't watch Mason's installs: " .. watch_error)
end

local function check_plugins()
  local count, installed = 0, 0
  for _, plugin in pairs(require("lazy.core.config").plugins) do
    if plugin._.cond ~= false then
      count = count + 1
      if not plugin._.installed then
        problem("lazy.nvim didn't install " .. plugin.name)
      elseif require("lazy.core.plugin").has_errors(plugin) then
        problem("lazy.nvim couldn't install or build " .. plugin.name)
      else
        installed = installed + 1
      end
    end
  end
  say(("lazy.nvim installed %d of %d plugins"):format(installed, count))
end

-- An install that failed while Neovim started, before this file could watch
-- it, is only in Mason's log
local function logged_install_error(name)
  local log = io.open(vim.fs.joinpath(vim.fn.stdpath("log"), "mason.log"))
  if not log then
    return nil
  end
  local marker = ("Installation failed for Package(name=%s) error="):format(name)
  local logged ---@type string?
  for line in log:lines() do
    local start = line:find(marker, 1, true)
    if start then
      logged = line:sub(start + #marker):gsub("^'(.*)'$", "%1"):gsub("\\n", " ")
    end
  end
  log:close()
  return logged
end

local function check_mason()
  local registry = require("mason-registry")
  -- mason-lspconfig only installs the language servers when Neovim has a UI, so
  -- do what it does in a terminal
  require("mason-lspconfig.features.ensure_installed")()
  -- LazyVim's tools, and the language servers it has mason-lspconfig install
  local names = vim.deepcopy(LazyVim.opts("mason.nvim").ensure_installed or {})
  local server_packages = require("mason-lspconfig.mappings").get_mason_map().lspconfig_to_package
  for _, server in ipairs(require("mason-lspconfig.settings").current.ensure_installed) do
    names[#names + 1] = server_packages[server] or server
  end

  local packages = {} ---@type table<string, Package>
  for _, name in ipairs(names) do
    if registry.has_package(name) then
      packages[name] = registry.get_package(name)
    else
      problem("Mason's registry doesn't have " .. name)
    end
  end
  -- The installs start once Mason's registry is up to date, which is after
  -- startup when it needs an update, so wait for them to start, then to finish
  wait(2, function()
    return vim.iter(packages):all(function(name, pkg)
      return pkg:is_installed() or pkg:is_installing() or install_errors[name] ~= nil
    end)
  end)
  wait(10, function()
    return vim.iter(packages):all(function(_, pkg)
      return not pkg:is_installing()
    end)
  end)

  local installed = {} ---@type string[]
  for _, pkg in pairs(packages) do
    if pkg:is_installed() then
      installed[#installed + 1] = pkg.name
    else
      local reason = install_errors[pkg.name]
        or (pkg:is_installing() and "timed out")
        or logged_install_error(pkg.name)
        or "didn't start"
      problem(("Mason didn't install %s: %s"):format(pkg.name, reason))
    end
  end
  table.sort(installed)
  say("Mason installed " .. table.concat(installed, ", "))
end

local function check_parsers()
  -- The parsers LazyVim installs. Their dependencies only have queries
  local langs = require("nvim-treesitter.config").norm_languages(
    LazyVim.opts("nvim-treesitter").ensure_installed,
    { unsupported = true, dependencies = true }
  )
  -- LazyVim's list of installed parsers, which it updates once they've all
  -- installed. A parser's file exists while nvim-treesitter copies it into
  -- place, and loading it then can crash Neovim
  local function missing()
    local installed = LazyVim.treesitter.get_installed()
    return vim.tbl_filter(function(lang)
      return not installed[lang]
    end, langs)
  end
  wait(10, function()
    return #missing() == 0
  end)

  local missed = missing()
  for _, lang in ipairs(missed) do
    problem(("nvim-treesitter didn't install the %s parser"):format(lang))
  end
  for _, lang in ipairs(langs) do
    if not vim.list_contains(missed, lang) then
      local ok, loaded, err = pcall(vim.treesitter.language.add, lang)
      if not (ok and loaded) then
        problem(("Neovim can't load the %s parser: %s"):format(lang, ok and err or loaded))
      end
    end
  end
  say(("nvim-treesitter installed %d of %d parsers"):format(#langs - #missed, #langs))
end

-- The language servers that should start for each file. check.py is open
-- already, and opening the others, which don't exist, makes new files
local servers = {
  { file = "check.py", names = { vim.g.lazyvim_python_lsp or "pyright", vim.g.lazyvim_python_ruff or "ruff" } },
  { file = "check.md", names = { "rumdl" } },
  { file = "check.sv", names = { "slang_server", "verible" } },
}

local function check_language_servers()
  for _, file in ipairs(servers) do
    if vim.fn.expand("%:t") ~= file.file then
      vim.cmd.edit(file.file)
    end
    local buf = vim.api.nvim_get_current_buf()
    local function started(name)
      return vim.iter(vim.lsp.get_clients({ bufnr = buf, name = name })):any(function(client)
        return client.initialized
      end)
    end
    wait(2, function()
      return vim.iter(file.names):all(started)
    end)

    for _, name in ipairs(file.names) do
      if started(name) then
        say(("The %s language server started for %s"):format(name, file.file))
      else
        problem(("The %s language server didn't start for %s"):format(name, vim.api.nvim_buf_get_name(buf)))
      end
    end
  end
end

-- Formats Markdown with rumdl through conform, as <leader>cf does, but without
-- falling back to rumdl's language server, which would hide a problem
local function check_formatting()
  vim.cmd.edit("check.md")
  local buf = vim.api.nvim_get_current_buf()
  local conform = require("conform")
  local formatters = vim.tbl_map(function(formatter)
    return formatter.name
  end, conform.list_formatters_to_run(buf))
  if not vim.list_contains(formatters, "rumdl") then
    local listed = #formatters > 0 and table.concat(formatters, ", ") or "nothing"
    problem(("conform would format Markdown with %s, not rumdl"):format(listed))
    return
  end

  -- rumdl removes the second blank line
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "# Check", "", "", "Text" })
  local format_error ---@type string?
  conform.format({ bufnr = buf, lsp_format = "never", timeout_ms = 60 * 1000 }, function(err)
    format_error = err
  end)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  if format_error then
    problem("conform couldn't format Markdown with rumdl: " .. format_error)
  elseif not vim.deep_equal(lines, { "# Check", "", "Text" }) then
    problem("rumdl didn't format Markdown as expected: " .. vim.inspect(lines))
  else
    say("conform formatted Markdown with rumdl")
  end
end

local function check()
  check_plugins()
  check_mason()
  check_parsers()
  check_language_servers()
  check_formatting()
end

-- Runs once startup finishes, like a session where you open a file
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = vim.schedule_wrap(function()
    local ok, err = xpcall(check, debug.traceback)
    if not ok then
      problem("The check failed: " .. err)
    end
    if #problems == 0 then
      say("Neovim is ready to use")
    end
    vim.list_extend(report, problems)

    -- On stderr, since the test scripts only show lazy.nvim's install log on
    -- stdout if the check fails. Neovim's messages, which are also on stderr,
    -- don't end with a newline, so the report starts with one
    io.stderr:write("\n", table.concat(report, "\n"), "\n")
    vim.cmd(#problems == 0 and "qall!" or "cquit")
  end),
})
