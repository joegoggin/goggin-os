{ lib, ... }:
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
in
{
    wayland.windowManager.hyprland.settings.bind = [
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
