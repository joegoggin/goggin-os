{ lib, ... }:
{
    imports = [
        ../theme/home.nix
        ./theme.nix
    ];
    programs.ghostty.settings = {
        font-family = lib.mkDefault "CaskaydiaCove Nerd Font";
        font-size = lib.mkDefault 18.0;
        gtk-titlebar = lib.mkDefault false;
        background-opacity = lib.mkDefault 0.8;
        window-decoration = lib.mkDefault false;
        confirm-close-surface = lib.mkDefault false;
    };
}
