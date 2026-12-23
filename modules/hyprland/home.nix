{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.hyprland;
in
{
    imports = [
        ../ghostty/home.nix
        ./theme.nix
        ./cursor.nix
        ./appearance.nix
        ./layout.nix
        ./input.nix
        ./monitors.nix
        ./keymaps.nix
        ./imv.nix
        ./notifications.nix
        ./codex-notifications.nix
        ./lock.nix
        ./waybar.nix
    ];

    # Standalone Home Manager defaults to portable tools only. NixOS supplies
    # a per-user default through home-manager.sharedModules.
    options.goggin-os.hyprland.enable = lib.mkEnableOption "the Linux Hyprland desktop";

    config = lib.mkMerge [
        {
            assertions = [
                {
                    assertion = !cfg.enable || pkgs.stdenv.hostPlatform.isLinux;
                    message = "goggin-os.hyprland.enable requires Linux; disable it on macOS.";
                }
            ];
        }
        (lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isLinux) {
            wayland.windowManager.hyprland = {
                enable = lib.mkDefault true;
                configType = "lua";
                # UWSM manages session lifetime on both NixOS and standalone Linux.
                systemd.enable = false;
            };

            programs.ghostty.enable = lib.mkDefault true;
            programs.fuzzel.enable = lib.mkDefault true;
            services.swayosd.enable = lib.mkDefault true;
            home.packages = with pkgs; [
                bluetui
                wl-clipboard
                uwsm
            ];

            xdg.desktopEntries.bluetui =
                lib.mkIf (config.programs.ghostty.enable && config.programs.ghostty.package != null)
                    {
                        name = "Bluetooth";
                        exec = "${lib.getExe config.programs.ghostty.package} -e ${lib.getExe pkgs.bluetui}";
                        terminal = false;
                        icon = "bluetooth";
                        categories = [ "Settings" ];
                    };
        })
    ];
}
