{
    config,
    lib,
    pkgs,
    ...
}:
let
    theme = config.goggin-os.theme;
    colors = theme.colors;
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
                        modules-right = lib.mkDefault [ "wireplumber" ];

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
                                visible = lib.mkDefault "";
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

                            #workspaces button, #wireplumber {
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

                            #wireplumber, #clock {
                                padding: 0 8px;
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
