{
    config,
    lib,
    pkgs,
    ...
}:
let
    desktop = config.goggin-os.hyprland;
    cfg = desktop.lock;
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
                            color = "rgb(272e33)";
                        };
                        input-field = {
                            monitor = "";
                            size = "280, 54";
                            halign = "center";
                            valign = "center";
                            fade_on_empty = false;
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
