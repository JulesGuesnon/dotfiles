{ pkgs }:
[
  pkgs.fnm
  pkgs.rustup
  pkgs.jdk21
  # bun and uv are installed once by their official installers (installOnce in flake.nix)
  # and then self-updated with `bun upgrade` / `uv self update`
]
