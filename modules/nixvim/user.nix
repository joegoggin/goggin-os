{ ... }:
{
  imports = [
    ./options.nix
    ./globals.nix
  ];

  programs.nixvim.enable = true;
}
