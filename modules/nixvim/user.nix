{ ... }:
{
  imports = [
    ./options.nix
    ./globals.nix
    ./keymaps.nix
    ./tmux-navigator.nix
  ];

  programs.nixvim.enable = true;
}
