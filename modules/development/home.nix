{
    config,
    lib,
    pkgs,
    ...
}:
{
    imports = [ ./languages ];

    options.goggin-os.development.enable = lib.mkEnableOption "per-user development tools" // {
        default = true;
    };

    config.home.packages = lib.mkIf config.goggin-os.development.enable [ pkgs.codex ];
}
