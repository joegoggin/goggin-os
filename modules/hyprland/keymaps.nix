{ config, lib, pkgs, ... }:
let
    lua = lib.generators.mkLuaInline;
    toLua = lib.generators.toLua { };
    call = name: argument: lua "hl.${name}(${toLua argument})";
    callWithoutArgs = name: lua "hl.${name}()";
    bind = key: action: {
        _args = [
            key
            action
        ];
    };
    volume = pkgs.writeShellApplication {
        name = "hyprland-volume";
        runtimeInputs = [ pkgs.wireplumber pkgs.util-linux config.services.swayosd.package ];
        text = ''
            export LC_ALL=C
            exec 9>"$XDG_RUNTIME_DIR/hyprland-volume.lock"
            flock 9

            sink=@DEFAULT_AUDIO_SINK@
            case "$1" in
                up) wpctl set-volume --limit 1.0 "$sink" 5%+ ;;
                down) wpctl set-volume --limit 1.0 "$sink" 5%- ;;
                mute) wpctl set-mute "$sink" toggle ;;
                *) exit 2 ;;
            esac

            status=$(wpctl get-volume "$sink")
            [[ $status =~ ^Volume:[[:space:]]([0-9]+)\.([0-9]{2})([[:space:]]\[MUTED\])?$ ]] || exit 1
            percent=$((10#''${BASH_REMATCH[1]} * 100 + 10#''${BASH_REMATCH[2]}))
            percent=$((percent > 100 ? 100 : percent))
            printf -v progress '%d.%02d' "$((percent / 100))" "$((percent % 100))"
            label="$percent%"
            icon="sink-volume-high-symbolic"
            if [[ -n ''${BASH_REMATCH[3]} ]]; then
                label=Muted
                icon="sink-volume-muted-symbolic"
                progress=0.0
            fi
            swayosd-client --custom-progress "$progress" --custom-progress-text "$label" --custom-icon "$icon"
        '';
    };
    volumeBind = key: action: repeating: {
        _args = [
            key
            (call "dsp.exec_cmd" "${lib.getExe volume} ${action}")
            { inherit repeating; }
        ];
    };
in
{
    wayland.windowManager.hyprland.settings.bind = [
        (volumeBind "XF86AudioRaiseVolume" "up" true)
        (volumeBind "XF86AudioLowerVolume" "down" true)
        (volumeBind "XF86AudioMute" "mute" false)
        (bind "ALT + Return" (call "dsp.exec_cmd" "ghostty"))
        (bind "ALT + Space" (call "dsp.exec_cmd" "fuzzel"))
        (bind "ALT + V" (call "dsp.exec_cmd" "vivaldi"))
        (bind "SUPER + Q" (callWithoutArgs "dsp.window.close"))
        (bind "ALT + SHIFT + C" (callWithoutArgs "dsp.window.close"))
        (bind "SUPER + SHIFT + E" (call "dsp.exec_cmd" "uwsm stop"))
        (bind "SUPER + V" (call "dsp.window.float" { action = "toggle"; }))
        {
            _args = [
                "SUPER + mouse:272"
                (callWithoutArgs "dsp.window.drag")
                { mouse = true; }
            ];
        }
        {
            _args = [
                "SUPER + mouse:273"
                (callWithoutArgs "dsp.window.resize")
                { mouse = true; }
            ];
        }
    ]
    ++ lib.concatLists (
        lib.mapAttrsToList
            (key: direction: [
                (bind "ALT + ${key}" (call "dsp.focus" { inherit direction; }))
                (bind "ALT + SHIFT + ${key}" (call "dsp.window.move" { inherit direction; }))
            ])
            {
                H = "left";
                J = "down";
                K = "up";
                L = "right";
            }
    )
    ++ lib.concatMap (workspace: [
        (bind "SUPER + ${toString workspace}" (call "dsp.focus" { inherit workspace; }))
        (bind "SUPER + SHIFT + ${toString workspace}" (call "dsp.window.move" { inherit workspace; }))
    ]) (lib.range 1 9);
}
