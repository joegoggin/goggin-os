{
    config,
    lib,
    pkgs,
    ...
}:
{
    config = lib.mkIf (config.goggin-os.hyprland.enable && pkgs.stdenv.hostPlatform.isLinux) {
        programs.ghostty = {
            enable = lib.mkDefault true;
            settings = {
                theme = lib.mkDefault "Matrix";
                palette = lib.mkDefault [
                    "1=#E83151"
                    "5=#663F46"
                    "9=#E83151"
                    "13=#663F46"
                ];
                font-family = lib.mkDefault "CaskaydiaCove Nerd Font";
                font-size = lib.mkDefault 18.0;
                gtk-titlebar = lib.mkDefault false;
                background-opacity = lib.mkDefault 0.8;
                window-decoration = lib.mkDefault false;
                confirm-close-surface = lib.mkDefault false;
            };
        };
    };
}
