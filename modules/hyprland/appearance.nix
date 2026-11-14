{ lib, ... }:
{
    wayland.windowManager.hyprland.settings.config = {
        general = {
            gaps_in = lib.mkDefault 4;
            gaps_out = lib.mkDefault 8;
            border_size = lib.mkDefault 2;
        };
        misc = {
            disable_hyprland_logo = lib.mkDefault true;
            force_default_wallpaper = lib.mkDefault 0;
        };
    };
}
