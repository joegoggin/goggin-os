{ config, lib, ... }:
let
    cfg = config.goggin-os.tailscale;
in
{
    options.goggin-os.tailscale = {
        enable = lib.mkEnableOption "Tailscale";
        mosh.enable = lib.mkEnableOption "Mosh over Tailscale";
    };

    config = lib.mkMerge [
        (lib.mkIf cfg.enable {
            services.tailscale.enable = true;
        })
        (lib.mkIf cfg.mosh.enable {
            assertions = [
                {
                    assertion = cfg.enable;
                    message = "goggin-os.tailscale.mosh.enable requires goggin-os.tailscale.enable.";
                }
            ];

            programs.mosh = {
                enable = true;
                openFirewall = false;
            };

            networking.firewall.interfaces.tailscale0.allowedUDPPortRanges = [
                {
                    from = 60000;
                    to = 61000;
                }
            ];
        })
    ];
}
