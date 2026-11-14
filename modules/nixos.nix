{ lib, pkgs, ... }:
{

    nix.settings.experimental-features = [
        "nix-command"
        "flakes"
    ];

    home-manager = {
        useGlobalPkgs = lib.mkDefault true;
        useUserPackages = lib.mkDefault true;
    };

    programs.zsh.enable = lib.mkDefault true;
    environment.pathsToLink = [ "/share/zsh" ];

    environment.systemPackages = with pkgs; [
        git
        nano
    ];
    fonts.packages = with pkgs; [
        dejavu_fonts
        nerd-fonts.caskaydia-cove
    ];
    fonts.fontconfig.defaultFonts.monospace = lib.mkDefault [ "CaskaydiaCove Nerd Font" ];
}
