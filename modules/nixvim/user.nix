{ ... }:
{
  imports = [
    ./options.nix
    ./globals.nix
    ./keymaps.nix
  ];

  programs.nixvim.enable = true;
}
