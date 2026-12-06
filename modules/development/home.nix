{
    config,
    lib,
    ...
}:
{
    imports = [ ./languages ];

    options.goggin-os.development.enable = lib.mkEnableOption "per-user development tools" // {
        default = true;
    };

    config.programs.codex = {
        enable = lib.mkDefault config.goggin-os.development.enable;
        settings = lib.mkIf config.goggin-os.development.enable {
            tui.alternate_screen = lib.mkDefault "never";
        };
    };
}
