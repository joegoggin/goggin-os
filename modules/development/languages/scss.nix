{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.development.languages.scss;
in
{
    options.goggin-os.development.languages.scss = {
        enable = lib.mkEnableOption "scss development tools" // {
            default = true;
        };
        packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [ pkgs.dart-sass ];
            description = "Packages installed for scss when development and this language are enabled. Assign a list to replace this language's defaults; use home.packages for additions.";
        };
    };

    config = lib.mkIf (config.goggin-os.development.enable && cfg.enable) {
        # Compile Sass and SCSS stylesheets to CSS.
        home.packages = cfg.packages;
    };
}
