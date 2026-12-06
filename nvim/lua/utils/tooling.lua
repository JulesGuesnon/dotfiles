-- Per-buffer formatter/linter selection: looks upward from the buffer's file,
-- so it stays correct after switching projects (cwd) mid-session.
local M = {}

M.markers = {
  oxlint = { ".oxlintrc.json", ".oxlintrc.jsonc", ".oxlintrc.js", "oxlint.config.ts" },
  biome = { "biome.json", "biome.jsonc" },
  eslint = { ".eslintrc.json", ".eslintrc.js", ".eslintrc.cjs", ".eslintrc.yaml", ".eslintrc.yml", "eslint.config.js", "eslint.config.mjs", "eslint.config.ts" },
}

---@param src integer|string bufnr or file path
function M.has(src, tool)
  return vim.fs.root(src, M.markers[tool]) ~= nil
end

-- biome in biome projects, oxfmt everywhere else (oxfmt replaces prettier;
-- run `oxfmt --migrate=prettier` in a project to carry over its .prettierrc options)
function M.get_formatter(src)
  if M.has(src, "biome") then return "biome" end
  return "oxfmt"
end

-- eslint only when it is configured and neither oxlint nor biome is
function M.use_eslint(src)
  return M.has(src, "eslint") and not M.has(src, "oxlint") and not M.has(src, "biome")
end

return M
