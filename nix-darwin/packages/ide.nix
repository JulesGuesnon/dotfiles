{ pkgs, pkgs-unstable }:
[
  pkgs.fd
  pkgs.luarocks
  pkgs.ripgrep
  pkgs-unstable.lazygit
  pkgs.lazydocker
  pkgs-unstable.neovim
  pkgs-unstable.nixfmt # nix formatter used by neovim (no macOS build in Mason)
  # pkgs-unstable.tree-sitter
]
