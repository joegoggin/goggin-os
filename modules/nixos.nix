{
    config,
    lib,
    pkgs,
    ...
}:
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
    users.users = lib.mapAttrs (name: home: {
        shell = lib.mkIf (
            config.users.users.${name}.isNormalUser
            && (home.goggin-os.zsh.enable or false)
            && home.programs.zsh.enable
            && config.programs.zsh.enable
        ) (lib.mkOverride 999 pkgs.zsh);
    }) config.home-manager.users;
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
