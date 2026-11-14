{ lib, ... }:
{
    wayland.windowManager.hyprland.settings.monitor = {
        output = lib.mkDefault "";
        mode = lib.mkDefault "preferred";
        position = lib.mkDefault "auto";
        scale = lib.mkDefault 1;
    };
}
