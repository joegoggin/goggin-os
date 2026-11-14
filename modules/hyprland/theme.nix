{
    config,
    lib,
    pkgs,
    ...
}:
let
    theme = config.goggin-os.theme;
    c = theme.colors;
    rgba = color: "${lib.removePrefix "#" color}ff";
in
{
    config =
        lib.mkIf
            (
                theme.enable
                && config.goggin-os.hyprland.enable
                && config.wayland.windowManager.hyprland.enable
                && pkgs.stdenv.hostPlatform.isLinux
            )
            {
                wayland.windowManager.hyprland.settings.config.general.col = {
                    active_border = lib.mkDefault "rgba(${rgba c.base0B})";
                    inactive_border = lib.mkDefault "rgba(${rgba c.base03})";
                };
                programs.fuzzel.settings.colors = lib.mkIf config.programs.fuzzel.enable (
                    lib.mapAttrs (_: color: lib.mkDefault (rgba color)) {
                        background = c.base00;
                        text = c.base05;
                        prompt = c.base0B;
                        placeholder = c.base03;
                        input = c.base05;
                        match = c.base0A;
                        selection = c.base02;
                        selection-text = c.base05;
                        selection-match = c.base0A;
                        border = c.base0B;
                    }
                );
                services.hyprpaper = lib.mkIf (theme.wallpaper != null) {
                    enable = lib.mkDefault true;
                    settings = {
                        splash = lib.mkDefault false;
                        wallpaper = lib.mkDefault [
                            {
                                monitor = "";
                                path = "${theme.wallpaper}";
                                fit_mode = "cover";
                            }
                        ];
                    };
                };
            };
}
