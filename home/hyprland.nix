{ lib, ... }:
let
  lua = lib.generators.mkLuaInline;
  toLua = lib.generators.toLua { };
  call = name: argument: lua "hl.${name}(${toLua argument})";
  callWithoutArgs = name: lua "hl.${name}()";
  bind = key: action: { _args = [ key action ]; };
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    package = null;
    portalPackage = null;
    systemd.enable = false;

    settings = {
      monitor = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      };

      config = {
        general = { gaps_in = 4; gaps_out = 8; border_size = 2; layout = "dwindle"; };
        input.follow_mouse = 1;
        misc = { disable_hyprland_logo = true; force_default_wallpaper = 0; };
      };

      bind = [
        (bind "SUPER + Return" (call "dsp.exec_cmd" "foot"))
        (bind "SUPER + D" (call "dsp.exec_cmd" "fuzzel"))
        (bind "SUPER + Q" (callWithoutArgs "dsp.window.close"))
        (bind "SUPER + SHIFT + E" (call "dsp.exec_cmd" "uwsm stop"))
        (bind "SUPER + V" (call "dsp.window.float" { action = "toggle"; }))
        { _args = [ "SUPER + mouse:272" (callWithoutArgs "dsp.window.drag") { mouse = true; } ]; }
        { _args = [ "SUPER + mouse:273" (callWithoutArgs "dsp.window.resize") { mouse = true; } ]; }
      ]
      ++ map (direction: bind "SUPER + ${direction}" (call "dsp.focus" { inherit direction; })) [ "left" "right" "up" "down" ]
      ++ lib.concatMap (workspace: [
        (bind "SUPER + ${toString workspace}" (call "dsp.focus" { inherit workspace; }))
        (bind "SUPER + SHIFT + ${toString workspace}" (call "dsp.window.move" { inherit workspace; }))
      ]) (lib.range 1 9);

      on._args = [
        "hyprland.start"
        (lua ''function() hl.exec_cmd("foot") end'')
      ];
    };
  };
}
