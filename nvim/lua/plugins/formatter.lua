local tooling = require("utils.tooling")

-- formatter chosen per buffer from the project's config files (see utils/tooling.lua)
local function pick(bufnr)
  return { tooling.get_formatter(bufnr) }
end

local web = {
  "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc",
  "html", "css", "scss", "less", "vue", "markdown", "yaml", "graphql", "handlebars", "svg", "xml",
}

return {
  "stevearc/conform.nvim",
  optional = true,
  opts = function(_, opts)
    opts.formatters_by_ft = opts.formatters_by_ft or {}
    for _, ft in ipairs(web) do
      opts.formatters_by_ft[ft] = pick -- replaces whatever extras appended
    end
    opts.formatters_by_ft.swift = { "swift" } -- Apple's `swift format`, ships with Xcode
  end,
}
