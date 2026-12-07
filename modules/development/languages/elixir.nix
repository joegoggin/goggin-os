{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.development.languages.elixir;
in
{
    options.goggin-os.development.languages.elixir = {
        enable = lib.mkEnableOption "elixir development tools" // {
            default = true;
        };
        packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = [
                pkgs.beamPackages.elixir
                pkgs.beamPackages.erlang
            ];
            description = "Packages installed for elixir when development and this language are enabled. Assign a list to replace this language's defaults; use home.packages for additions.";
        };
    };

    config = lib.mkIf (config.goggin-os.development.enable && cfg.enable) {
        # Elixir includes Mix and IEx; Erlang supplies the underlying runtime.
        home.packages = cfg.packages;
    };
}
