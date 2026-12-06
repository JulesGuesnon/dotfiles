-- neo-tree itself comes from the `editor.neo-tree` extra; these are your overrides
return {
  "nvim-neo-tree/neo-tree.nvim",
  keys = {
    { "<leader>e", function() require("neo-tree.command").execute({ toggle = true, dir = vim.uv.cwd() }) end, desc = "Explorer NeoTree (cwd)" },
    { "<leader>E", function() require("neo-tree.command").execute({ toggle = true, dir = LazyVim.root() }) end, desc = "Explorer NeoTree (root)" },
  },
  opts = {
    window = {
      mappings = {
        ["Y"] = {
          function(state)
            vim.fn.setreg("+", state.tree:get_node():get_id(), "c")
          end,
          desc = "Copy Path to Clipboard",
        },
        ["P"] = {
          function(state)
            local src = vim.fn.getreg("+")
            local node = state.tree:get_node()
            local target = node.type == "directory" and node.path or vim.fs.dirname(node.path)
            local res = vim.system({ "cp", "-R", src, target }):wait()
            if res.code ~= 0 then
              vim.notify("Paste failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
            end
            require("neo-tree.sources.manager").refresh(state.name)
          end,
          desc = "Paste from Clipboard",
        },
      },
    },
  },
}
