local tooling = require("utils.tooling")

local function only_if(tool_check, markers)
  return function(bufnr, on_dir)
    if tool_check(bufnr) then
      on_dir(vim.fs.root(bufnr, markers))
    end
  end
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = true },
      servers = {
        ["*"] = {
          capabilities = {
            workspace = { didChangeWatchedFiles = { dynamicRegistration = true } },
          },
          -- bypass the picker, jump straight to the definition
          keys = {
            { "gd", vim.lsp.buf.definition, desc = "Goto Definition", has = "definition" },
          },
        },
        -- oxlint: root from the oxc extra (needs an .oxlintrc.json); lspconfig turns on
        -- type-aware linting by itself when the config mentions typescript
        -- biome only in projects with a biome config
        biome = {
          root_dir = only_if(function(b) return tooling.has(b, "biome") end, tooling.markers.biome),
        },
        -- eslint only when configured and neither oxlint nor biome is (same rule as before)
        eslint = {
          root_dir = only_if(tooling.use_eslint, tooling.markers.eslint),
        },
        cssls = {},
        -- Swift: lspconfig's native config (prefers buildServer.json from xcode-build-server,
        -- then *.xcodeproj / Package.swift). sourcekit-lsp comes from Xcode, not Mason.
        sourcekit = {
          mason = false,
          filetypes = { "swift", "objc", "objcpp" },
        },
      },
    },
  },
}
