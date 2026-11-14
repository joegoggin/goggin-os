{ lib, ... }:
{
    wayland.windowManager.hyprland.settings.config.input.follow_mouse = lib.mkDefault 1;
}
