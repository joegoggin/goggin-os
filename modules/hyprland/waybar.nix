{
    config,
    lib,
    pkgs,
    ...
}:
let
    theme = config.goggin-os.theme;
    colors = theme.colors;
    notificationsEnabled = config.services.swaync.enable && config.services.swaync.package != null;
    swayncClient = lib.getExe' config.services.swaync.package "swaync-client";
    toggleNotifications = "${swayncClient} --skip-wait --toggle-panel";
    notificationModule = {
        return-type = lib.mkDefault "json";
        restart-interval = lib.mkDefault 2;
        exec-on-event = lib.mkDefault false;
        on-click = lib.mkDefault toggleNotifications;
    };
    layout = import ./workspace-layout.nix {
        inherit lib;
        inherit (config.goggin-os.hyprland) monitors;
    };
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
                home.packages = lib.mkIf config.programs.waybar.enable [ pkgs.nerd-fonts.caskaydia-cove ];
                fonts.fontconfig.enable = lib.mkIf config.programs.waybar.enable (lib.mkDefault true);

                programs.waybar = {
                    enable = lib.mkDefault true;
                    systemd.enable = lib.mkDefault true;

                    settings.mainBar = {
                        position = lib.mkDefault "top";
                        height = lib.mkDefault 28;
                        modules-left = lib.mkDefault [ "hyprland/workspaces" ];
                        modules-center = lib.mkDefault [ "clock" ];
                        modules-right = lib.mkDefault (
                            [ "wireplumber" ] ++ lib.optional notificationsEnabled "group/notifications"
                        );

                        "group/notifications" = lib.mkIf notificationsEnabled {
                            orientation = lib.mkDefault "horizontal";
                            modules = lib.mkDefault [ "custom/notifications" "custom/notification-count" ];
                        };

                        "custom/notifications" = lib.mkIf notificationsEnabled (
                            notificationModule
                            // {
                                exec = lib.mkDefault ''
                                    ${swayncClient} --subscribe-waybar | ${lib.getExe pkgs.jq} --unbuffered -c '
                                        if (.alt | startswith("dnd-"))
                                        then .text = "" | .tooltip = "Do Not Disturb on"
                                        else .text = "󰂚" | .tooltip = "Open notification center"
                                        end
                                    '
                                '';
                            }
                        );

                        "custom/notification-count" = lib.mkIf notificationsEnabled (
                            notificationModule
                            // {
                                exec = lib.mkDefault ''
                                    ${swayncClient} --subscribe-waybar | ${lib.getExe pkgs.jq} --unbuffered -c '
                                        if .text == "0" or (.alt | startswith("dnd-")) then .text = "" else . end
                                    '
                                '';
                                hide-empty-text = lib.mkDefault true;
                                tooltip-format = lib.mkDefault "Open notification center";
                            }
                        );

                        "hyprland/workspaces" = {
                            all-outputs = lib.mkDefault false;
                            sort-by = lib.mkDefault "number";
                            persistent-only = lib.mkDefault true;
                            persistent-workspaces = lib.mkDefault (
                                builtins.listToAttrs (
                                    map (group: {
                                        name = if group.output == "" then "*" else group.output;
                                        value = group.workspaces;
                                    }) layout
                                )
                            );
                            format = lib.mkDefault "{icon}";
                            format-icons = {
                                default = lib.mkDefault "";
                                active = lib.mkDefault "";
                            };
                        };
                        wireplumber = {
                            format = lib.mkDefault "{icon}  {volume}%";
                            format-icons = lib.mkDefault [
                                ""
                                ""
                                ""
                            ];
                            format-muted = lib.mkDefault "󰖁  Muted";
                        };
                        clock = {
                            format = lib.mkDefault "{:%a, %b %d · %I:%M %p}";
                            tooltip-format = lib.mkDefault "{:%A, %B %d, %Y}";
                        };
                    };

                    style = lib.mkDefault (
                        ''
                            window#waybar {
                                background: alpha(#292b2e, 0.8);
                            }

                            #workspaces button, #wireplumber, #custom-notifications {
                                font-family: "CaskaydiaCove Nerd Font", sans-serif;
                            }

                            #workspaces button,
                            #workspaces button:hover,
                            #workspaces button:active,
                            #workspaces button:focus,
                            #workspaces button.active,
                            #workspaces button.visible,
                            #workspaces button.urgent {
                                padding: 0 8px;
                                color: inherit;
                                background: none;
                                border: none;
                                box-shadow: none;
                                outline-style: none;
                                text-shadow: none;
                            }

                            #wireplumber, #clock, #custom-notifications {
                                padding: 0 8px;
                            }

                            #custom-notification-count {
                                min-width: 18px;
                                min-height: 18px;
                                margin: 5px 8px 5px 0;
                                border-radius: 999px;
                                background-color: ${if theme.enable then colors.red else "#e5484d"};
                                color: #171717;
                                font-size: 11px;
                                font-weight: bold;
                            }
                        ''
                        + lib.optionalString theme.enable ''
                            window#waybar {
                                background: alpha(${colors.background}, 0.8);
                                color: ${colors.foreground};
                            }

                            #wireplumber.muted {
                                color: ${colors.foregroundDim};
                            }
                        ''
                    );
                };
            };
}
