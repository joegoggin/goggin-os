{
    home-manager,
    modules,
    pkgs,
}:
let
    inherit (pkgs) lib;
    mkHome =
        selected:
        home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = selected ++ [
                {
                    home.username = "feature-test";
                    home.homeDirectory =
                        if pkgs.stdenv.hostPlatform.isLinux then "/home/feature-test" else "/Users/feature-test";
                    home.stateVersion = "26.05";
                }
            ];
        };
    editor = mkHome [ modules.nixvim ];
    development = mkHome [ modules.development ];
    desktop = mkHome [ modules.hyprland ];
    default = mkHome [ modules.default ];
    combined = mkHome [
        modules.default
        modules.nixvim
        modules.development
        modules.hyprland
    ];
    paths = home: lib.sort builtins.lessThan (map (p: p.outPath) home.config.home.packages);
    mappings = home: map (m: { inherit (m) mode key; }) home.config.programs.nixvim.keymaps;
    tests = [
        editor.config.programs.nixvim.enable
        (!editor.config.programs.git.enable)
        (!editor.config.programs.gh.enable)
        (!(lib.hasAttrByPath [ "goggin-os" "development" ] editor.config))
        (!(lib.hasAttrByPath [ "programs" "nixvim" ] development.config))
        (!development.config.programs.git.enable)
        (development.config.home.sessionVariables ? RUST_SRC_PATH)
        (!desktop.config.wayland.windowManager.hyprland.enable)
        (!desktop.config.programs.git.enable)
        (!(lib.hasAttrByPath [ "goggin-os" "development" ] desktop.config))
        (paths default == paths combined)
        (mappings default == mappings combined)
    ];
in
assert lib.assertMsg (lib.all (x: x) tests) "Feature isolation or deduplication failed";
{
    editorIsolated = true;
    developmentIsolated = true;
    desktopOptIn = true;
    coimportsDeduplicated = true;
    editorActivation = builtins.unsafeDiscardStringContext editor.activationPackage.drvPath;
}
