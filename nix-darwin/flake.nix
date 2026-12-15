{
  description = "Jules' macOS setup (nix-darwin)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nix-darwin, ... }:
    let
      # What belongs to one machine only: its user, its own apps and tools (see local.example.nix).
      # Never tracked, and a git flake only sees tracked files: hence `path:` in the rebuild command.
      local =
        if builtins.pathExists ./local.nix then
          ./local.nix
        else
          throw ''
            nix-darwin/local.nix was not found.
            New machine: copy local.example.nix to local.nix and set the user.
            Otherwise the flake was not given as a path. Rebuild with:
              sudo darwin-rebuild switch --flake path:$HOME/.config/nix-darwin#default
          '';

      configuration =
        { pkgs, config, ... }:
        let
          user = config.system.primaryUser;
          home = "/Users/${user}";

          args = { inherit pkgs; };
          packages =
            (import ./packages/base.nix args)
            ++ (import ./packages/terminal.nix args)
            ++ (import ./packages/apps.nix args)
            ++ (import ./packages/langs.nix args)
            ++ (import ./packages/ide.nix args)
            ++ (import ./packages/utils.nix args);

          zshInit = import ./zshInit.nix {
            inherit pkgs;
            brewPrefix = config.homebrew.prefix;
          };

          # Tools whose config lives in ~/.config (T3 Code: same paths in its provider settings)
          configDirs = {
            XDG_CONFIG_HOME = "${home}/.config";
            CLAUDE_CONFIG_DIR = "${home}/.config/claude";
            CODEX_HOME = "${home}/.config/codex";
          };

          # Installed once if missing, then updated by hand, never by a rebuild:
          # bun upgrade, uv self update, claude update, bun add -g <package>@latest
          installOnce = pkgs.writeShellScript "install-once" ''
            export PATH="$HOME/.bun/bin:$HOME/.local/bin:${pkgs.git}/bin:${pkgs.curl}/bin:/usr/bin:/bin"
            export CLAUDE_CONFIG_DIR="${configDirs.CLAUDE_CONFIG_DIR}"
            export CODEX_HOME="${configDirs.CODEX_HOME}"

            [ -x "$HOME/.bun/bin/bun" ] || curl -fsSL https://bun.sh/install | bash
            [ -x "$HOME/.local/bin/uv" ] || curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
            [ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash

            # In ~/.bun/bin, not in one node version: found whatever node fnm selects
            bun_global() { [ -x "$HOME/.bun/bin/$1" ] || bun add -g "$2"; }
            bun_global codex @openai/codex
            bun_global pi @earendil-works/pi-coding-agent
            bun_global agent-browser agent-browser

            # Run by bun: a new machine has no node yet
            [ -d "$HOME/.agent-browser/browsers" ] || bun "$HOME/.bun/bin/agent-browser" install
            [ -d "$HOME/.agents/skills/agent-browser" ] || bun x --bun skills add vercel-labs/agent-browser -g -y -s agent-browser -a codex

            # Claude Code has its own skills folder: link it to that one copy
            skill="$CLAUDE_CONFIG_DIR/skills/agent-browser"
            [ -e "$skill" ] || [ -L "$skill" ] || {
              mkdir -p "$(dirname "$skill")" && ln -s "$HOME/.agents/skills/agent-browser" "$skill"
            }

            # A failed download must not fail the rebuild
            exit 0
          '';
        in
        {

          homebrew = {
            enable = true;
            onActivation = {
              # brew update by hand: on a rebuild it cost 1.5s
              autoUpdate = false;
              upgrade = true;
              # A formula/cask removed from the lists below stays installed until a cleanup by hand
              # (as a rebuild step it cost 1.7s, brew cleanup included)
              cleanup = "none";
            };
            taps = [
              "ardia-browser/tap"
            ];
            casks = [
              "docker-desktop"
              "fluidvoice"
              "raycast"
              "ghostty"
              "gcloud-cli"
              "ardia-browser/tap/ardia"
            ];
            brews = [
              "xcode-build-server" # not in nixpkgs
              "mole" # nixpkgs' mole is a different tool
              "awscli" # nixpkgs lags several releases
              "fnox" # nixpkgs lags several releases
              "hidapi" # qmk
              "make" # qmk
              "python@3.14"
            ];
          };

          # Read by every brew, the rebuild's brew bundle included: environment.variables would
          # miss it, sudo drops the shell's environment
          environment.etc."homebrew/brew.env".text = ''
            HOMEBREW_NO_ANALYTICS=1
          '';

          environment.systemPackages = packages;

          environment.variables = {
            EDITOR = "nvim";
            VISUAL = "nvim";
            GIT_EDITOR = "nvim";
            JAVA_HOME = "${pkgs.jdk21}";
            # On purpose: /tmp instead of the per-user folder macOS gives by default
            TMPDIR = "/tmp";
          }
          // configDirs;

          # Apps started from the Dock do not read the shell's environment
          launchd.user.envVariables = configDirs;

          # Installed at /Library/Fonts/Nix\ Fonts/
          fonts.packages = [
            pkgs.nerd-fonts.fira-code
          ];

          nix = {
            settings = {
              experimental-features = "nix-command flakes";
              builders-use-substitutes = true;
            };
            # Each rebuild keeps the previous system for rollback: drop the ones older than 30 days
            gc = {
              automatic = true;
              options = "--delete-older-than 30d";
            };
            # Hard-links identical files in the store
            optimise.automatic = true;
            # Hidden users Nix builds as, one per build running at once: at most 10 here (one per core).
            # Each rebuild checks every one of them: 32 by default cost about 1s.
            nrBuildUsers = 10;
          };

          # Touch ID instead of the password for sudo
          security.pam.services.sudo_local.touchIdAuth = true;

          programs.zsh = {
            enable = true;
            enableCompletion = true;
            # compinit runs once, in interactiveShellInit, before fzf-tab
            enableGlobalCompInit = false;
            enableBashCompletion = true;
            enableAutosuggestions = true;
            enableSyntaxHighlighting = true;
            inherit (zshInit) shellInit interactiveShellInit promptInit;
            enableFzfCompletion = true;
            enableFzfHistory = true;
          };

          # The platform the configuration will be used on.
          nixpkgs.hostPlatform = "aarch64-darwin";

          system = {
            activationScripts.postActivation.text = ''
              sudo --user=${user} --set-home ${installOnce} || true
            '';

            defaults = import ./system.nix;

            # Building it evaluates a second whole system: 1.2s per rebuild after an edit.
            # When needed: nix run github:nix-darwin/nix-darwin#darwin-uninstaller
            tools.darwin-uninstaller.enable = false;

            # Used for backwards compatibility, please read the changelog before changing.
            # $ darwin-rebuild changelog
            stateVersion = 5;
          };
        };
    in
    {
      # sudo darwin-rebuild switch --flake path:$HOME/.config/nix-darwin#default
      darwinConfigurations."default" = nix-darwin.lib.darwinSystem {
        modules = [
          configuration
          local
        ];
      };
    };
}
