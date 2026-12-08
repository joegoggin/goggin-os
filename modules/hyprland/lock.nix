{
    config,
    lib,
    pkgs,
    ...
}:
let
    desktop = config.goggin-os.hyprland;
    cfg = desktop.lock;
    theme = config.goggin-os.theme;
    colors = theme.colors;
    wallpaperEnabled = theme.enable && theme.wallpaper != null;
    rgba = color: alpha: "rgba(${lib.removePrefix "#" color}${alpha})";
    centered = {
        monitor = "";
        halign = "center";
        valign = "center";
    };
    locker = pkgs.writeShellApplication {
        name = "goggin-os-lock";
        runtimeInputs = [ pkgs.util-linux ];
        text = ''
            exec flock --nonblock --no-fork \
                "$XDG_RUNTIME_DIR/goggin-os-lock-$HYPRLAND_INSTANCE_SIGNATURE" \
                ${
                    if config.programs.hyprlock.package == null then
                        "hyprlock"
                    else
                        lib.getExe config.programs.hyprlock.package
                }
        '';
    };
    lockCommand = lib.getExe locker;
in
{
    options.goggin-os.hyprland.lock = {
        enable = lib.mkEnableOption "Hyprland screen locking (requires system PAM configuration)";
        idleTimeoutSeconds = lib.mkOption {
            type = lib.types.ints.positive;
            default = 900;
            description = "Seconds of inactivity before locking the Hyprland session.";
        };
    };

    config =
        lib.mkIf
            (
                desktop.enable
                && cfg.enable
                && pkgs.stdenv.hostPlatform.isLinux
                && config.wayland.windowManager.hyprland.enable
            )
            {
                programs.hyprlock = {
                    enable = lib.mkDefault true;
                    settings = {
                        background = {
                            monitor = "";
                            color = rgba colors.background "ff";
                        }
                        // lib.optionalAttrs wallpaperEnabled { path = "${theme.wallpaper}"; };
                        shape =
                            lib.optional wallpaperEnabled (
                                centered
                                // {
                                    size = "100%, 100%";
                                    color = "rgba(00000040)";
                                    rounding = 0;
                                    zindex = 0;
                                }
                            )
                            ++ [
                                (
                                    centered
                                    // {
                                        size = "320, 96";
                                        color = rgba colors.surface "bf";
                                        border_color = rgba colors.muted "ff";
                                        border_size = 1;
                                        rounding = 11;
                                        zindex = 1;
                                    }
                                )
                            ];
                        label = centered // {
                            text = "$DESC";
                            color = rgba colors.foreground "ff";
                            font_size = 14;
                            position = "0, 23";
                            zindex = 2;
                        };
                        input-field = centered // {
                            size = "294, 36";
                            position = "0, -15";
                            rounding = 9;
                            outline_thickness = 2;
                            inner_color = rgba colors.background "ff";
                            outer_color = rgba colors.primary "ff";
                            font_color = rgba colors.foreground "ff";
                            fail_color = rgba colors.red "ff";
                            fail_text = "Unlock failed";
                            placeholder_text = "Password";
                            fade_on_empty = false;
                            zindex = 2;
                        };
                    };
                };
                services.hypridle = {
                    enable = lib.mkDefault true;
                    settings = {
                        general = {
                            lock_cmd = lockCommand;
                            before_sleep_cmd = lockCommand;
                            inhibit_sleep = 3;
                        };
                        listener = [
                            {
                                timeout = cfg.idleTimeoutSeconds;
                                on-timeout = lockCommand;
                            }
                        ];
                    };
                };
                wayland.windowManager.hyprland.settings.bind = [
                    {
                        _args = [
                            "SUPER + L"
                            (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${lib.generators.toLua { } lockCommand})")
                        ];
                    }
                ];
            };
}
