{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.development.languages.javascript-typescript;
in
{
    options.goggin-os.development.languages.javascript-typescript = {
        enable = lib.mkEnableOption "javascript-typescript development tools" // {
            default = true;
        };
        packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = with pkgs; [
                nodejs
                typescript
            ];
            description = "Packages installed for javascript-typescript when development and this language are enabled. Assign a list to replace this language's defaults; use home.packages for additions.";
        };
    };

    config = lib.mkIf (config.goggin-os.development.enable && cfg.enable) {
        # Run JavaScript with Node, manage packages with npm, and compile
        # TypeScript with tsc.
        home.packages = cfg.packages;
    };
}
