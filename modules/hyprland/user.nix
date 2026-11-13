{ ... }:
{
    imports = [
        ./appearance.nix
        ./layout.nix
        ./input.nix
        ./monitors.nix
        ./keymaps.nix
        ./startup.nix
    ];

    wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        package = null;
        portalPackage = null;
        systemd.enable = false;
    };
}
