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
    ghosttyModules = [
        modules.ghostty
        {
            programs.ghostty = {
                enable = true;
                package = if pkgs.stdenv.hostPlatform.isLinux then pkgs.ghostty else null;
            };
        }
    ];
    ghostty = mkHome ghosttyModules;
    ghosttyDisabled = mkHome [ modules.ghostty ];
    ghosttyCustomized = mkHome [
        modules.ghostty
        { programs.ghostty.settings.font-size = 16; }
    ];
    ghosttyCombined = mkHome (ghosttyModules ++ [ modules.hyprland ]);
    editor = mkHome [ modules.nixvim ];
    yazi = mkHome [ modules.yazi ];
    yaziDisabled = mkHome [
        modules.yazi
        { goggin-os.yazi.enable = false; }
    ];
    yaziNativeDisabled = mkHome [
        modules.yazi
        { programs.yazi.enable = false; }
    ];
    yaziCustomized = mkHome [
        modules.yazi
        { programs.yazi.settings.mgr.show_hidden = false; }
    ];
    tmux = mkHome [ modules.tmux ];
    tmuxDisabled = mkHome [
        modules.tmux
        { goggin-os.tmux.enable = false; }
    ];
    tmuxCustom = mkHome [
        modules.tmux
        { goggin-os.theme.colors.primary = "#123456"; }
    ];
    tmuxUnstyled = mkHome [
        modules.tmux
        { goggin-os.theme.enable = false; }
    ];
    tmuxConfig = home: home.config.xdg.configFile."tmux/tmux.conf".text;
    development = mkHome [ modules.development ];
    desktop = mkHome [ modules.hyprland ];
    default = mkHome [ modules.default ];
    combined = mkHome [
        modules.default
        modules.zsh
        modules.ghostty
        modules.nixvim
        modules.yazi
        modules.tmux
        modules.development
        modules.hyprland
    ];
    paths = home: lib.sort builtins.lessThan (map (p: p.outPath) home.config.home.packages);
    mappings = home: map (m: { inherit (m) mode key; }) home.config.programs.nixvim.keymaps;
    tests = [
        tmux.config.programs.tmux.enable
        default.config.programs.tmux.enable
        (!tmuxDisabled.config.programs.tmux.enable)
        (!(tmuxDisabled.config.xdg.configFile ? "tmux/tmux.conf"))
        (lib.hasInfix "bg=#123456" (tmuxConfig tmuxCustom))
        (lib.hasInfix "status-style \"default\"" (tmuxConfig tmuxUnstyled))
        (tmuxConfig default == tmuxConfig combined)
        ghostty.config.programs.ghostty.enable
        (!ghostty.config.wayland.windowManager.hyprland.enable)
        (!(lib.hasAttrByPath [ "goggin-os" "hyprland" ] ghostty.config))
        (ghostty.config.xdg.configFile ? "ghostty/config")
        (!ghosttyDisabled.config.programs.ghostty.enable)
        (!(ghosttyDisabled.config.xdg.configFile ? "ghostty/config"))
        (ghosttyCustomized.config.programs.ghostty.settings.font-size == [ 16 ])
        (!(ghosttyCustomized.config.programs.ghostty.settings ? theme))
        (ghostty.config.programs.ghostty.settings == ghosttyCombined.config.programs.ghostty.settings)
        (paths ghostty == paths ghosttyCombined)
        yazi.config.programs.yazi.enable
        yazi.config.programs.bash.enable
        (!yazi.config.programs.git.enable)
        (!(lib.hasAttrByPath [ "programs" "nixvim" ] yazi.config))
        (yazi.config.programs.yazi.settings.mgr.show_hidden)
        (!yaziCustomized.config.programs.yazi.settings.mgr.show_hidden)
        (yaziCustomized.config.programs.yazi.settings.tasks.suppress_preload)
        (yazi.config.programs.yazi.plugins.git.settings.order == 1500)
        (yazi.config.xdg.configFile ? "yazi/init.lua")
        (!yaziDisabled.config.programs.yazi.enable)
        (!(yaziDisabled.config.xdg.configFile ? "yazi/yazi.toml"))
        (!yaziDisabled.config.programs.bash.enable)
        (!yaziNativeDisabled.config.programs.yazi.enable)
        (!(yaziNativeDisabled.config.xdg.configFile ? "yazi/plugins/tmux-session.yazi"))
        (default.config.programs.yazi.keymap == combined.config.programs.yazi.keymap)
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
    ghosttyIsolated = true;
    editorIsolated = true;
    developmentIsolated = true;
    desktopOptIn = true;
    coimportsDeduplicated = true;
    editorActivation = builtins.unsafeDiscardStringContext editor.activationPackage.drvPath;
}
