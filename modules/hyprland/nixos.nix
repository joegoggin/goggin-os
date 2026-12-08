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
    options.goggin-os.hyprland.enable = lib.mkEnableOption "the system Hyprland desktop" // {
        default = true;
    };

    config = {
        programs.hyprland = lib.mkIf cfg.enable {
            enable = lib.mkDefault true;
            withUWSM = true;
            xwayland.enable = lib.mkDefault true;
        };

        security.pam.services.hyprlock = lib.mkIf cfg.enable { };

        nixpkgs.config.allowUnfreePackages = lib.optional cfg.enable "vivaldi";
        environment.systemPackages = lib.mkIf cfg.enable [ pkgs.vivaldi ];

        # NixOS owns the compositor and portal packages. The Home Manager
        # profile supplies user settings, with a default that follows this switch.
        # mkDefault lets each user override the default without mkForce.
        home-manager.sharedModules = [
            ({ options, ... }: {
                # A user may import only the editor or development feature.
                # Check declarations, rather than values, before contributing
                # profile-specific settings. optionalAttrs omits unknown options.
                config = lib.optionalAttrs (lib.hasAttrByPath [ "goggin-os" "hyprland" "enable" ] options) {
                    goggin-os.hyprland.enable = lib.mkDefault cfg.enable;
                    goggin-os.hyprland.lock.enable = lib.mkDefault cfg.enable;
                    wayland.windowManager.hyprland = lib.mkIf cfg.enable {
                        package = lib.mkDefault null;
                        portalPackage = lib.mkDefault null;
                    };
                };
            })
        ];
    };
}
