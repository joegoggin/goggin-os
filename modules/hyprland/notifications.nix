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
                            patches = (old.patches or [ ]) ++ [
                                ./swaync-default-action.patch
                                ./swaync-group-heading.patch
                                ./swaync-empty-bell.patch
                            ];
                            postPatch = (old.postPatch or "") + ''
                                # GDK includes the Wayland seat and input serial from the click.
                                substituteInPlace src/notification/notification.vala \
                                    --replace-fail 'app.xdg_activation.get_token (this)' \
                                        'get_display ().get_app_launch_context ().get_startup_notify_id (null, null)'
                            '';
                        })
                    );
                    settings = {
                        control-center-positionX = lib.mkDefault "right";
                        control-center-positionY = lib.mkDefault "top";
                        control-center-width = lib.mkDefault 400;
                        fit-to-screen = lib.mkDefault true;
                        text-empty = lib.mkDefault "No notifications";
                        widgets = lib.mkDefault [
                            "title"
                            "notifications"
                            "dnd"
                            "inhibitors"
                        ];
                        widget-config = {
                            title.clear-all-button = lib.mkDefault true;
                            notifications.vexpand = lib.mkDefault true;
                        };
                    };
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

                            .control-center {
                                background: ${colors.background};
                                border-left: 1px solid alpha(${colors.muted}, 0.55);
                                border-radius: 0;
                            }

                            .control-center .widget-title {
                                margin: 0;
                                padding: 12px 16px;
                                border-bottom: 1px solid alpha(${colors.muted}, 0.35);
                                border-radius: 0;
                            }

                            .control-center .widget-title > label {
                                color: ${colors.primary};
                                font-size: 1.35rem;
                                font-weight: 700;
                            }

                            .control-center .widget-title > button,
                            .control-center .widget-dnd,
                            .control-center .widget-inhibitors {
                                background: ${colors.surface};
                                color: ${colors.foreground};
                            }

                            .control-center .widget-dnd,
                            .control-center .widget-inhibitors {
                                margin: 0;
                                padding: 10px 16px;
                                border-top: 1px solid alpha(${colors.muted}, 0.35);
                                border-radius: 0;
                            }

                            .control-center .widget-dnd switch:checked {
                                background: ${colors.primary};
                            }

                            .control-center .widget-dnd switch:checked slider {
                                background: ${colors.background};
                            }

                            .control-center .control-center-list-placeholder,
                            .control-center .notification .time {
                                color: ${colors.foregroundDim};
                            }

                            .control-center .notification-group .notification-group-headers {
                                margin: 5px 16px 2px;
                            }

                            .control-center .notification-group-headers .notification-group-header,
                            .control-center .notification-group-headers .notification-group-icon {
                                color: ${colors.primary};
                            }

                            .control-center .notification-group-headers .notification-group-header {
                                font-size: 0.9rem;
                                font-weight: 600;
                            }

                            .control-center .notification-group-headers .notification-group-icon {
                                -gtk-icon-size: 16px;
                            }

                            .control-center .notification-row .notification-background {
                                padding: 0 12px;
                            }

                            .control-center .notification-row .notification-background .notification {
                                background: ${colors.background};
                                border: none;
                                border-bottom: 1px solid alpha(${colors.muted}, 0.3);
                                border-radius: 0;
                                box-shadow: none;
                            }

                            .control-center .notification-row .notification-background .notification.critical {
                                border-left: 3px solid ${colors.red};
                            }

                            .control-center .notification .notification-default-action {
                                padding: 8px;
                                border-radius: 0;
                            }

                            .control-center .notification .summary {
                                font-weight: 600;
                            }

                            .control-center .widget-title > button:hover,
                            .control-center .notification .notification-default-action:hover {
                                background: ${colors.selection};
                            }

                            .control-center button:focus-visible,
                            .control-center switch:focus-visible {
                                outline: 2px solid ${colors.primary};
                                outline-offset: -2px;
                            }
                        ''
                    );
                };
            };
}
