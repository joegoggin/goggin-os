{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.development.languages.python;
in
{
    options.goggin-os.development.languages.python = {
        enable = lib.mkEnableOption "python development tools" // {
            default = true;
        };
        packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [ pkgs.python3 ];
            description = "Packages installed for python when development and this language are enabled. Assign a list to replace this language's defaults; use home.packages for additions.";
        };
    };

    config = lib.mkIf (config.goggin-os.development.enable && cfg.enable) {
        # Python supplies the interpreter and standard library, including venv.
        home.packages = cfg.packages;
    };
}
