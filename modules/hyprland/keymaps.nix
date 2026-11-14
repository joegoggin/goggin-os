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
        (bind "SUPER + Return" (call "dsp.exec_cmd" "ghostty"))
        (bind "SUPER + D" (call "dsp.exec_cmd" "fuzzel"))
        (bind "SUPER + Q" (callWithoutArgs "dsp.window.close"))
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
    ++ map (direction: bind "SUPER + ${direction}" (call "dsp.focus" { inherit direction; })) [
        "left"
        "right"
        "up"
        "down"
    ]
    ++ lib.concatMap (workspace: [
        (bind "SUPER + ${toString workspace}" (call "dsp.focus" { inherit workspace; }))
        (bind "SUPER + SHIFT + ${toString workspace}" (call "dsp.window.move" { inherit workspace; }))
    ]) (lib.range 1 9);
}
