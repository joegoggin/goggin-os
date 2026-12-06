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
                    active_border = lib.mkDefault "rgba(${rgba c.primary})";
                    inactive_border = lib.mkDefault "rgba(${rgba c.muted})";
                };
                programs.fuzzel.settings.colors = lib.mkIf config.programs.fuzzel.enable (
                    lib.mapAttrs (_: color: lib.mkDefault (rgba color)) {
                        background = c.background;
                        text = c.foreground;
                        prompt = c.green;
                        placeholder = c.muted;
                        input = c.foreground;
                        match = c.yellow;
                        selection = c.selection;
                        selection-text = c.foreground;
                        selection-match = c.yellow;
                        border = c.green;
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
