{ pkgs }:
[
  pkgs.fd
  pkgs.ripgrep
  pkgs.lazygit
  pkgs.lazydocker
  pkgs.neovim
  pkgs.nixfmt # nix formatter used by neovim (no macOS build in Mason)
]
