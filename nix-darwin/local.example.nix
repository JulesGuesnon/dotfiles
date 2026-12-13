# Copy to local.nix: what belongs to one machine only. local.nix is never tracked.
# A regular nix-darwin module: its lists and shell lines are added to the shared ones.
# No secret here: each rebuild copies this folder to /nix/store, readable by every user.
{ pkgs, ... }:
{
  # The macOS account that owns ~/.config
  system.primaryUser = "your-user";

  # homebrew.taps = [ "company/tap" ];
  # homebrew.casks = [ "company-vpn" ];
  # homebrew.brews = [ "company/tap/sso-cli" ];
  # environment.systemPackages = [ pkgs.kubectl ];
  # environment.variables.AWS_PROFILE = "company-dev";
  # programs.zsh.interactiveShellInit = ''
  #   alias sso='sso-cli login'
  # '';
}
