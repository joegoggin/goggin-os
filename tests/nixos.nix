# Linux-only module evaluations: no fixture is activated or built.
{
    nixpkgs,
    modules,
    homeModules,
    pkgs,
}:
let
    inherit (pkgs) lib;
    mkSystem =
        selected: extra:
        nixpkgs.lib.nixosSystem {
            system = pkgs.stdenv.hostPlatform.system;
            modules = selected ++ [
                {
                    system.stateVersion = "26.05";
                    boot.loader.grub.enable = false;
                    fileSystems."/" = {
                        device = "none";
                        fsType = "tmpfs";
                    };
                }
                extra
            ];
        };
    docker = mkSystem [ modules.docker ] { goggin-os.docker.composePackage = pkgs.hello; };
    desktop = mkSystem [ modules.hyprland ] {
        users.users.desktop-test.isNormalUser = true;
        home-manager.users.desktop-test = {
            imports = [ homeModules.hyprland ];
            home.stateVersion = "26.05";
            programs.ghostty = {
                enable = false;
                settings.font-size = 16;
            };
            wayland.windowManager.hyprland.settings = {
                config.general.gaps_in = 12;
                monitor.scale = 2;
                on._args = [
                    "hyprland.start"
                    (lib.generators.mkLuaInline "function() end")
                ];
                bind = [
                    {
                        _args = [
                            "SUPER + X"
                            (lib.generators.mkLuaInline "hl.dsp.window.close()")
                        ];
                    }
                ];
            };
        };
    };
    default = mkSystem [ modules.default ] {
        users.users.feature-test.isNormalUser = true;
        home-manager.users.feature-test = {
            imports = [ homeModules.nixvim ];
            home.stateVersion = "26.05";
        };
    };
    combined = mkSystem [ modules.default modules.docker modules.hyprland ] {
        users.users.feature-test.isNormalUser = true;
        home-manager.users.feature-test = {
            imports = [ homeModules.nixvim ];
            home.stateVersion = "26.05";
        };
    };
    shells =
        (mkSystem [ modules.default ] {
            users.defaultUserShell = pkgs.fish;
            programs.fish.enable = true;
            users.users = {
                managed.isNormalUser = true;
                preferred = {
                    isNormalUser = true;
                    shell = pkgs.bashInteractive;
                };
                disabled.isNormalUser = true;
                unmanaged.isNormalUser = true;
            };
            home-manager.users =
                let
                    zsh = {
                        imports = [ homeModules.zsh ];
                        home.stateVersion = "26.05";
                    };
                in
                {
                    managed = zsh;
                    preferred = zsh;
                    disabled = zsh // {
                        goggin-os.zsh.enable = false;
                    };
                };
        }).config.users.users;
    desktopUser = desktop.config.home-manager.users.desktop-test;
    idle = desktopUser.services.hypridle.settings;
    user = default.config.home-manager.users.feature-test;
    packages =
        system: lib.sort builtins.lessThan (map (p: p.outPath) system.config.environment.systemPackages);
    tests = [
        docker.config.virtualisation.docker.enable
        (!docker.config.programs.hyprland.enable)
        (!(docker.options ? home-manager))
        (lib.any (p: p.outPath == pkgs.hello.outPath) docker.config.environment.systemPackages)
        desktop.config.programs.hyprland.enable
        (desktop.config.security.pam.services ? hyprlock)
        (!(docker.config.security.pam.services ? hyprlock))
        desktopUser.programs.hyprlock.enable
        desktopUser.services.hypridle.enable
        (idle.general.inhibit_sleep == 3)
        (idle.general.before_sleep_cmd == idle.general.lock_cmd)
        ((builtins.head idle.listener).timeout == 900)
        ((builtins.head idle.listener).on-timeout == idle.general.lock_cmd)
        (
            desktop.config.home-manager.users.desktop-test.wayland.windowManager.hyprland.settings.config.general.gaps_in
            == 12
        )
        (
            desktop.config.home-manager.users.desktop-test.wayland.windowManager.hyprland.settings.config.general.gaps_out
            == 8
        )
        (
            desktop.config.home-manager.users.desktop-test.wayland.windowManager.hyprland.settings.monitor.scale
            == 2
        )
        (
            desktop.config.home-manager.users.desktop-test.wayland.windowManager.hyprland.settings.monitor.mode
            == "preferred"
        )
        (lib.all
            (
                key:
                lib.any (
                    bind: builtins.head bind._args == key
                ) desktop.config.home-manager.users.desktop-test.wayland.windowManager.hyprland.settings.bind
            )
            [
                "XF86AudioRaiseVolume"
                "XF86AudioLowerVolume"
                "XF86AudioMute"
                "SUPER + X"
                "SUPER + L"
            ]
        )
        desktop.config.home-manager.users.desktop-test.services.swayosd.enable
        (
            builtins.length desktop.config.home-manager.users.desktop-test.wayland.windowManager.hyprland.settings.on._args
            == 2
        )
        (!desktop.config.home-manager.users.desktop-test.programs.ghostty.enable)
        (!(desktop.config.home-manager.users.desktop-test.xdg.configFile ? "ghostty/config"))
        (desktop.config.home-manager.users.desktop-test.programs.ghostty.settings.font-size == [ 16 ])
        (!(desktop.config.home-manager.users.desktop-test.programs.ghostty.settings ? background))
        (!desktop.config.virtualisation.docker.enable)
        (shells.managed.shell.outPath == pkgs.zsh.outPath)
        (shells.preferred.shell.outPath == pkgs.bashInteractive.outPath)
        (shells.disabled.shell.outPath == pkgs.fish.outPath)
        (shells.unmanaged.shell.outPath == pkgs.fish.outPath)
        user.programs.nixvim.enable
        (!user.wayland.windowManager.hyprland.enable)
        (!user.programs.ghostty.enable)
        (!(lib.hasAttrByPath [ "goggin-os" "hyprland" ] user))
        (packages default == packages combined)
        (lib.all (a: a.assertion) default.config.assertions)
        (lib.all (a: a.assertion) combined.config.assertions)
    ];
in
assert lib.assertMsg (lib.all (x: x) tests) "NixOS feature exports failed";
{
    dockerIsolated = true;
    desktopIsolated = true;
    editorOnlyUser = true;
    composeReplacement = true;
    desktopOverrides = true;
    coimportsDeduplicated = true;
}
