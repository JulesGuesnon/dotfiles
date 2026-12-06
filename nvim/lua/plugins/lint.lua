-- No custom `config`: LazyVim's config creates the lint-on-save/read/insert-leave autocmds.
return {
  "mfussenegger/nvim-lint",
  opts = {
    linters_by_ft = {
      swift = { "swiftlint" },
    },
  },
}
