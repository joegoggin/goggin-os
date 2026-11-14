{
    config,
    lib,
    pkgs,
    ...
}:
let
    theme = config.goggin-os.theme;
    cursor = theme.cursor;
    pointer = config.home.pointerCursor;
    package = import ../theme/cursor-package.nix {
        inherit pkgs;
        inherit (cursor) fill outline accent;
    };
    active =
        theme.enable
        && cursor.enable
        && config.goggin-os.hyprland.enable
        && config.wayland.windowManager.hyprland.enable
        && pkgs.stdenv.hostPlatform.isLinux;
in
{
    config = lib.mkIf active {
        home.pointerCursor = {
            enable = lib.mkDefault true;
            package = lib.mkDefault package;
            name = lib.mkDefault package.themeName;
            size = lib.mkDefault cursor.size;
            gtk.enable = lib.mkDefault true;
            x11.enable = lib.mkDefault true;
        };
        gtk.enable = lib.mkDefault true;
        wayland.windowManager.hyprland.settings = lib.mkIf pointer.enable {
            config.cursor.enable_hyprcursor = lib.mkDefault false;
            env = [
                {
                    _args = [
                        "XCURSOR_THEME"
                        pointer.name
                    ];
                }
                {
                    _args = [
                        "XCURSOR_SIZE"
                        (toString pointer.size)
                    ];
                }
            ];
        };
        home.activation.gogginCursor = lib.mkIf pointer.enable (
            lib.hm.dag.entryAfter [ "linkGeneration" ] ''
                if [ -z "''${XDG_RUNTIME_DIR:-}" ]; then
                    export XDG_RUNTIME_DIR="/run/user/$(${pkgs.coreutils}/bin/id -u)"
                fi
                if [ -d "$XDG_RUNTIME_DIR/hypr" ]; then
                    ${pkgs.hyprland}/bin/hyprctl instances -j |
                        ${pkgs.jq}/bin/jq -r '.[].instance' |
                        while IFS= read -r instance; do
                            run ${pkgs.hyprland}/bin/hyprctl -i "$instance" setcursor ${lib.escapeShellArg pointer.name} ${toString pointer.size} ||
                                echo "Could not update the running Hyprland cursor; it will apply on the next session." >&2
                        done
                fi
            ''
        );
    };
}
