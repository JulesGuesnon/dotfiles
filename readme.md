# dotfiles

My `~/.config`: the macOS system ([nix-darwin](https://github.com/nix-darwin/nix-darwin)) and the config of the tools I use.

## New Mac

1. Install [Nix](https://nixos.org/download/).
2. Install [Homebrew](https://brew.sh/). nix-darwin drives it but does not install it.
3. Clone this repo as `~/.config` (move an existing `~/.config` aside first):

   ```sh
   git clone https://github.com/JulesGuesnon/dotfiles ~/.config
   ```

4. Describe this machine: copy `nix-darwin/local.example.nix` to `nix-darwin/local.nix` and set the user.
5. Build the system:

   ```sh
   sudo nix --extra-experimental-features "nix-command flakes" run nix-darwin/master#darwin-rebuild -- switch --flake path:$HOME/.config/nix-darwin#default
   ```

6. Log out and back in, so apps started from the Dock get the config paths.
7. Install a node version: `fnm install --lts`. `pi`, `codex` and `agent-browser` run on it.
8. Sign in: `claude`, `codex`, `gh auth login`. Secrets are not in this repo: they live in the keychain, read by fnox (`~/.config/fnox`).

## Day to day

`drb` applies a change made in `nix-darwin/`.

What every machine gets goes in the tracked files. What one machine gets (its user, a company VPN, an SSO tool) goes in `nix-darwin/local.nix`, which git never sees: on a work laptop, `git status` only shows what can be pushed. To share something later, move its line from `local.nix` to a tracked file.

The rebuild installs these once and never updates them:

| Tool | Update |
| --- | --- |
| bun | `bun upgrade` |
| uv | `uv self update` |
| claude | `claude update` |
| codex, pi, agent-browser | `bun add -g <package>@latest` |
| agent-browser skill | `bunx skills update -g` |

## What is where

| Path | What |
| --- | --- |
| `nix-darwin/flake.nix` | System: Homebrew casks and formulas, environment, macOS settings, the install-once script |
| `nix-darwin/packages/` | Nix packages, by theme |
| `nix-darwin/local.nix` | This machine only, not tracked. `local.example.nix` is its template |
| `nix-darwin/zshInit.nix` | The whole zsh setup. `~/.zshrc` only holds what stays on one machine |
| `nvim/`, `ghostty/`, `aerospace/`, `git/`, `starship.toml` | Config of each tool |
| `claude/`, `codex/` | Instructions and settings of the coding agents. Their data is not tracked |

`.gitignore` ignores everything, then lists what is tracked.
