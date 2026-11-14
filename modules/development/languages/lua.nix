{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.development.languages.lua;
in
{
    options.goggin-os.development.languages.lua = {
        enable = lib.mkEnableOption "lua development tools" // {
            default = true;
        };
        packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = with pkgs; [
                lua
                luarocks
            ];
            description = "Packages installed for lua when development and this language are enabled. Assign a list to replace this language's defaults; use home.packages for additions.";
        };
    };

    config = lib.mkIf (config.goggin-os.development.enable && cfg.enable) {
        # Run Lua programs and manage Lua packages with LuaRocks.
        home.packages = cfg.packages;
    };
}
