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
                    package = lib.mkDefault (
                        pkgs.swaynotificationcenter.overrideAttrs (old: {
                            patches = (old.patches or [ ]) ++ [ ./swaync-default-action.patch ];
                            postPatch = (old.postPatch or "") + ''
                                # GDK includes the Wayland seat and input serial from the click.
                                substituteInPlace src/notification/notification.vala \
                                    --replace-fail 'app.xdg_activation.get_token (this)' \
                                        'get_display ().get_app_launch_context ().get_startup_notify_id (null, null)'
                            '';
                        })
                    );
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
