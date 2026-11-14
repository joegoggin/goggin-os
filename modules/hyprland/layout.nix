{ lib, ... }:
{
    wayland.windowManager.hyprland.settings.config.general.layout = lib.mkDefault "dwindle";
}
