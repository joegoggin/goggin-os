{
    config,
    lib,
    pkgs,
    ...
}:
let
    theme = config.goggin-os.theme;
    colors = theme.colors;
in
{
    config =
        lib.mkIf
            (
                pkgs.stdenv.hostPlatform.isLinux
                && config.goggin-os.hyprland.enable
                && config.wayland.windowManager.hyprland.enable
            )
            {
                services.swaync = {
                    enable = lib.mkDefault true;
                    style = lib.mkIf theme.enable (
                        lib.mkDefault ''
                            :root {
                                --cc-bg: ${colors.background};
                                --noti-border-color: ${colors.muted};
                                --noti-bg-darker: ${colors.background};
                                --noti-bg-hover: ${colors.selection};
                                --noti-bg-focus: ${colors.selection};
                                --noti-close-bg: ${colors.surface};
                                --noti-close-bg-hover: ${colors.selection};
                                --text-color: ${colors.foreground};
                                --text-color-disabled: ${colors.foregroundDim};
                                --bg-selected: ${colors.primary};
                            }

                            .notification-row .notification-background .notification {
                                background: ${colors.surface};
                            }

                            .notification-row .notification-background .notification.critical {
                                border-color: ${colors.red};
                            }
                        ''
                    );
                };
            };
}
