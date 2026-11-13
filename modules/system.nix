{ pkgs, ... }:
{
    imports = [
        ./hyprland/system.nix
        ./development/system.nix
    ];

    nix.settings.experimental-features = [
        "nix-command"
        "flakes"
    ];

    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;

    environment.systemPackages = with pkgs; [
        git
        nano
    ];
    fonts.packages = with pkgs; [ dejavu_fonts ];
}
