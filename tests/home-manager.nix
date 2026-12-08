# Evaluation tests run for each supported platform without activating a home.
{
    home-manager,
    module,
    pkgs,
}:
let
    inherit (pkgs) lib;
    isLinux = pkgs.stdenv.hostPlatform.isLinux;
    mkHome =
        extra:
        home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
                module
                {
                    home.username = "config-test";
                    home.homeDirectory = if isLinux then "/home/config-test" else "/Users/config-test";
                    home.stateVersion = "26.05";
                    targets.genericLinux.enable = isLinux;
                }
                extra
            ];
        };
    default = mkHome { };
    withoutDevelopment = mkHome { goggin-os.development.enable = false; };
    withoutNixvim = mkHome { goggin-os.nixvim.enable = false; };
    minimal = mkHome {
        goggin-os = {
            development.enable = false;
            nixvim.enable = false;
            yazi.enable = false;
            zsh.enable = false;
            hyprland.enable = false;
        };
    };
    desktop = mkHome { goggin-os.hyprland.enable = true; };
    lockedDesktop = mkHome {
        goggin-os.hyprland = {
            enable = true;
            lock = {
                enable = true;
                idleTimeoutSeconds = 60;
            };
        };
    };
    valid = home: lib.all (assertion: assertion.assertion) home.config.assertions;
    summarize = home: {
        # Force activation evaluation to catch unavailable packages and conflicts.
        # The path is a report value, not a build dependency of this check.
        activation = builtins.unsafeDiscardStringContext home.activationPackage.drvPath;
        nixvim = home.config.programs.nixvim.enable;
        development = home.config.goggin-os.development.enable;
        desktop = home.config.wayland.windowManager.hyprland.enable;
    };
    workspaceSettings = home: home.config.wayland.windowManager.hyprland.settings;
    workspaceBar = home: home.config.programs.waybar.settings.mainBar."hyprland/workspaces";
    workspaceLayoutTest =
        keys:
        let
            count = builtins.length keys;
            outputs = map (index: "DP-${toString index}") (lib.range 1 count);
            home = mkHome {
                goggin-os.hyprland = {
                    enable = true;
                    monitors = map (output: { inherit output; }) outputs;
                };
            };
            settings = workspaceSettings home;
            expectedKeys = lib.remove null keys;
            monitorBinds = lib.filter (
                bind:
                builtins.elem (builtins.head bind._args) [
                    "ALT + Y"
                    "ALT + U"
                    "ALT + I"
                    "ALT + O"
                ]
            ) settings.bind;
            expectedSlots = lib.imap0 (index: output: {
                name = output;
                value = lib.range (index * 5 + 1) (index * 5 + 5);
            }) outputs;
        in
        valid home
        && map (monitor: monitor.output) settings.monitor == outputs ++ [ "" ]
        && map (bind: builtins.head bind._args) monitorBinds == map (key: "ALT + ${key}") expectedKeys
        &&
            map (bind: (builtins.elemAt bind._args 1).expr) monitorBinds
            == map (output: "hl.dsp.focus(" + lib.generators.toLua { } { monitor = output; } + ")") (
                lib.optionals (expectedKeys != [ ]) outputs
            )
        &&
            settings.workspace_rule == lib.concatMap (
                group:
                map (id: {
                    workspace = toString id;
                    monitor = group.name;
                    default = id == builtins.head group.value;
                    persistent = true;
                }) group.value
            ) expectedSlots
        && (workspaceBar home).persistent-workspaces == builtins.listToAttrs expectedSlots;
    tests = [
        (valid default)
        (valid withoutDevelopment)
        (valid withoutNixvim)
        (valid minimal)
        default.config.programs.zsh.enable
        (!minimal.config.programs.zsh.enable)
        default.config.programs.nixvim.enable
        default.config.programs.git.enable
        default.config.programs.gh.enable
        (!default.config.wayland.windowManager.hyprland.enable)
        (!default.config.programs.foot.enable)
        (!default.config.programs.ghostty.enable)
        (!(default.config.xdg.configFile ? "ghostty/config"))
        (!minimal.config.programs.ghostty.enable)
        (!default.config.programs.fuzzel.enable)
        (default.config.home.sessionVariables ? RUST_SRC_PATH)
        (!(withoutDevelopment.config.home.sessionVariables ? RUST_SRC_PATH))
        withoutDevelopment.config.programs.nixvim.enable
        (!withoutNixvim.config.programs.nixvim.enable)
        (!(withoutNixvim.config.xdg.configFile ? "nvim/init.lua"))
        (!minimal.config.programs.yazi.enable)
        minimal.config.programs.git.enable
        minimal.config.programs.gh.enable
        (if isLinux then desktop.config.programs.ghostty.enable else true)
        (!desktop.config.programs.hyprlock.enable)
        (!desktop.config.services.hypridle.enable)
        (if isLinux then valid lockedDesktop else true)
        (
            if isLinux then
                (builtins.head lockedDesktop.config.services.hypridle.settings.listener).timeout == 60
            else
                true
        )
        (if isLinux then !desktop.config.programs.foot.enable else true)
        (if isLinux then desktop.config.programs.ghostty.settings.font-size == [ 18.0 ] else true)
        (if isLinux then valid desktop else !(builtins.tryEval desktop.activationPackage.drvPath).success)
        (if isLinux then desktop.config.wayland.windowManager.hyprland.package != null else true)
    ]
    ++ lib.optionals isLinux [
        (
            map (rule: rule.workspace) (workspaceSettings desktop).workspace_rule == [
                "1"
                "2"
                "3"
                "4"
                "5"
            ]
        )
        (
            (workspaceBar desktop).persistent-workspaces == {
                "*" = [
                    1
                    2
                    3
                    4
                    5
                ];
            }
        )
        (workspaceLayoutTest [ null ])
        (workspaceLayoutTest [
            "U"
            "I"
        ])
        (workspaceLayoutTest [
            "U"
            "I"
            "O"
        ])
        (workspaceLayoutTest [
            "Y"
            "U"
            "I"
            "O"
        ])
    ];
in
assert lib.assertMsg (lib.all (test: test) tests) "GogginOS Home Manager portability tests failed";
{
    default = summarize default;
    withoutDevelopment = summarize withoutDevelopment;
    withoutNixvim = summarize withoutNixvim;
    minimal = summarize minimal;
    desktop = if isLinux then summarize desktop else "correctly rejected on macOS";
}
