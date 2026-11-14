{ lib, ... }:
{
    wayland.windowManager.hyprland.settings.on._args = lib.mkDefault [
        "hyprland.start"
        (lib.generators.mkLuaInline ''function() hl.exec_cmd("ghostty") end'')
    ];
}
