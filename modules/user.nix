{ pkgs, ... }:
{
  imports = [ ./hyprland/user.nix ];

  programs.git.enable = true;
  programs.gh.enable = true;
  programs.neovim.enable = true;
  programs.foot.enable = true;
  programs.fuzzel.enable = true;

  home.packages = with pkgs; [ wl-clipboard ];
}
