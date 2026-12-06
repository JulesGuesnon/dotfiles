-- Language servers and most tools are installed by LazyVim and its extras.
-- Anything installed in Mason auto-starts, so only list extra tools here.
return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      vim.list_extend(opts.ensure_installed, {
        "rust-analyzer", -- rustup's shim is broken on this machine, use Mason's
        "swiftlint",
        -- nixfmt (nix formatter) has no macOS build in Mason: install it with Nix (pkgs.nixfmt)
        "statix", -- used by the nix extra (linter)
      })
      -- the rust extra adds the codelldb debugger; drop it (no debugger setup)
      opts.ensure_installed = vim.tbl_filter(function(t) return t ~= "codelldb" end, opts.ensure_installed)
      opts.ui = { border = "rounded" }
    end,
  },
}
