{ pkgs, brewPrefix }:
{
  # /etc/zshenv: read by every zsh, scripts and agents included. Environment only.
  shellInit = ''
    export LANG=en_US.UTF-8
    export PNPM_HOME="$HOME/Library/pnpm"

    # -U: an entry added twice (nested shells) is kept once
    typeset -U path
    path=($HOME/.local/bin $HOME/.bun/bin $HOME/.cargo/bin $PNPM_HOME ${brewPrefix}/bin ${brewPrefix}/sbin $path)
  '';

  # /etc/zshrc: interactive shells only
  interactiveShellInit = ''
    # History, as oh-my-zsh had it: nix-darwin's 2000 would truncate it
    HISTSIZE=50000
    SAVEHIST=10000
    setopt EXTENDED_HISTORY HIST_EXPIRE_DUPS_FIRST HIST_IGNORE_SPACE HIST_VERIFY
    zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'

    # Homebrew: its variables and its completions, which compinit reads below
    eval "$(${brewPrefix}/bin/brew shellenv zsh)"

    # The only compinit: fzf-tab needs it before, autosuggestions after
    autoload -U compinit && compinit
    source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
    [ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

    source ${pkgs.zsh-history-substring-search}/share/zsh-history-substring-search/zsh-history-substring-search.zsh
    bindkey '^[[A' history-substring-search-up
    bindkey '^[[B' history-substring-search-down

    # In zshrc, not zprofile: the --use-on-cd hook is not inherited by subshells
    eval "$(fnm env --use-on-cd --shell zsh)"

    # Homebrew and fnm put themselves first: tools installed in ~ win over both
    path=($HOME/.local/bin $HOME/.bun/bin $HOME/.cargo/bin $PNPM_HOME $path)

    # Secrets, read from the keychain by fnox
    eval "$(fnox export --format shell)"

    alias c='cd $(git rev-parse --show-toplevel)'
    alias n='nvim .'
    alias ls=eza
    alias l='ls -la'
    # path: so that the untracked local.nix is part of the build
    alias drb='sudo darwin-rebuild switch --flake path:$HOME/.config/nix-darwin#default'

    cdn ()
    {
      cd $1 && nvim .
    }

    dclean ()
    {
      docker rm $(docker ps -aq)
    }
  '';

  promptInit = ''
    eval "$(starship init zsh)"
  '';
}
