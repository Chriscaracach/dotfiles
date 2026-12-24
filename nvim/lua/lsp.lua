-- Mason installs servers/formatters; nvim-lspconfig ships their default configs.
-- Per-server overrides live in ../lsp/<name>.lua
require("mason").setup()

local tools = {
  "lua-language-server", "stylua",
  "vtsls", "eslint-lsp", "prettier",
  "html-lsp", "css-lsp", "json-lsp", "yaml-language-server",
  "basedpyright", "ruff",
}

local registry = require("mason-registry")
registry.refresh(function()
  for _, name in ipairs(tools) do
    local ok, pkg = pcall(registry.get_package, name)
    if ok and not pkg:is_installed() and not pkg:is_installing() then pkg:install() end
  end
end)

vim.lsp.enable({
  "lua_ls", "vtsls", "eslint", "html", "cssls", "jsonls", "yamlls", "basedpyright", "ruff",
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    -- Applies snippets and auto-imports from accepted completion items
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf)
    end
    -- basedpyright handles hover for Python
    if client.name == "ruff" then client.server_capabilities.hoverProvider = false end
  end,
})

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2, source = "if_many" },
  float = { source = "if_many" },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.INFO] = "",
      [vim.diagnostic.severity.HINT] = "󰌵",
    },
  },
})
