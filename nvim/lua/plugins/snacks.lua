local exclude = { ".git", "node_modules", ".cache", "target", "build", "dist" }

local function lazydocker()
  Snacks.terminal("lazydocker", {
    win = { position = "float", border = "rounded", title = " LazyDocker ", title_pos = "center", width = 0.9, height = 0.9 },
  })
end

return {
  "folke/snacks.nvim",
  ---@type snacks.Config
  opts = {
    image = { enabled = true },
    terminal = {
      win = { position = "float", border = "rounded", title = "Terminal", title_pos = "center" },
    },
    picker = {
      sources = {
        files = { hidden = true, exclude = exclude },
        grep = { hidden = true, exclude = exclude },
        projects = {
          -- folders whose sub-folders are projects
          dev = { "~/Dev" },
          projects = { "~/.config/nvim" },
          max_depth = 1,
        },
      },
    },
  },
  keys = {
    { "<leader><space>", function() Snacks.picker.files({ hidden = true }) end, desc = "Find Files (cwd)" },
    { "<leader>p", function() Snacks.picker.projects() end, desc = "Open projects" },
    { "<leader>k", lazydocker, desc = "LazyDocker" },
  },
}
