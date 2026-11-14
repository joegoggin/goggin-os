{
    home-manager,
    modules,
    pkgs,
}:
let
    inherit (pkgs) lib;
    linux = pkgs.stdenv.hostPlatform.isLinux;
    base = import ../themes/everforest;
    mkHome =
        selected: extra:
        home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = selected ++ [
                {
                    home.username = "theme-test";
                    home.homeDirectory = if linux then "/home/theme-test" else "/Users/theme-test";
                    home.stateVersion = "26.05";
                    programs.ghostty.package = null;
                    programs.ghostty.systemd.enable = false;
                }
                extra
            ];
        };
    apps = [
        modules.ghostty
        modules.nixvim
        modules.yazi
        modules.hyprland
    ];
    all =
        extra:
        mkHome apps (
            lib.recursiveUpdate {
                programs.ghostty.enable = true;
                goggin-os.hyprland.enable = linux;
            } extra
        );
    default = all { };
    custom = all {
        goggin-os.theme = {
            name = "custom";
            themes.custom = {
                polarity = "light";
                colors = lib.mapAttrs (_: _: "#123456") base.colors;
            };
        };
    };
    override = all { goggin-os.theme.colors.base0B = "#ABCDEF"; };
    native = all {
        programs.ghostty.settings.background = "#010203";
        programs.nixvim.colorschemes.base16.colorscheme.base00 = "#010203";
        programs.yazi.theme.mgr.cwd.fg = "#010203";
        programs.fuzzel.settings.colors.background = "010203ff";
        wayland.windowManager.hyprland.settings.config.general.col.active_border = "rgba(010203ff)";
        services.hyprpaper.enable = false;
    };
    disabled = all { goggin-os.theme.enable = false; };
    noWallpaper = all { goggin-os.theme.wallpaper = null; };
    noApps = mkHome apps {
        programs.ghostty.enable = false;
        programs.nixvim.enable = false;
        programs.yazi.enable = false;
        goggin-os.hyprland.enable = false;
    };
    isolated = mkHome [ modules.theme ] { };
    combined =
        mkHome
            (
                apps
                ++ [
                    modules.theme
                    modules.default
                ]
            )
            {
                programs.ghostty.enable = true;
                goggin-os.hyprland.enable = linux;
            };
    invalid =
        extra:
        !(builtins.tryEval (
            builtins.deepSeq (mkHome [ modules.theme ] extra).config.goggin-os.theme.colors true
        )).success;
    c = home: home.config;
    palette = home: (c home).programs.nixvim.colorschemes.base16.colorscheme;
    report = home: builtins.unsafeDiscardStringContext home.activationPackage.drvPath;
    tests = [
        ((c default).programs.ghostty.settings.background == [ base.colors.base00 ])
        (builtins.length (c default).programs.ghostty.settings.palette == 16)
        (palette default == base.colors)
        ((c default).programs.yazi.theme.mgr.cwd.fg == base.colors.base0C)
        (lib.hasSuffix "/wallpaper.png" (toString (c default).goggin-os.theme.wallpaper))
        ((c custom).programs.ghostty.settings.background == [ "#123456" ])
        ((palette custom).base0B == "#123456")
        ((c custom).programs.nixvim.opts.background == "light")
        ((c custom).programs.yazi.theme.mgr.cwd.fg == "#123456")
        ((c custom).goggin-os.theme.wallpaper == null)
        ((c override).programs.ghostty.settings.background == [ base.colors.base00 ])
        (builtins.elem "2=#ABCDEF" (c override).programs.ghostty.settings.palette)
        ((palette override).base0B == "#ABCDEF")
        ((palette override).base00 == base.colors.base00)
        ((c override).programs.yazi.theme.mode.normal_main.bg == "#ABCDEF")
        ((c native).programs.ghostty.settings.background == [ "#010203" ])
        ((palette native).base00 == "#010203")
        ((c native).programs.yazi.theme.mgr.cwd.fg == "#010203")
        (!((c disabled).programs.ghostty.settings ? background))
        (!(c disabled).programs.nixvim.colorschemes.base16.enable)
        ((c disabled).programs.yazi.theme == { })
        (!(c disabled).services.hyprpaper.enable)
        (!(c noWallpaper).services.hyprpaper.enable)
        (!((c noApps).programs.ghostty.settings ? background))
        (!(c noApps).programs.nixvim.colorschemes.base16.enable)
        ((c noApps).programs.yazi.theme == { })
        (!(c noApps).services.hyprpaper.enable)
        (!(c isolated).programs.ghostty.enable)
        (!((c isolated).goggin-os ? hyprland))
        ((c combined).programs.ghostty.settings == (c default).programs.ghostty.settings)
        (palette combined == palette default)
        (invalid { goggin-os.theme.name = "missing"; })
        (invalid { goggin-os.theme.colors.base00 = "bad"; })
        (invalid {
            goggin-os.theme = {
                name = "incomplete";
                themes.incomplete.colors.base00 = "#000000";
            };
        })
    ]
    ++ lib.optionals linux [
        ((c default).programs.fuzzel.settings.colors.background == "2D353Bff")
        ((c custom).programs.fuzzel.settings.colors.background == "123456ff")
        ((c override).programs.fuzzel.settings.colors.border == "ABCDEFff")
        ((c native).programs.fuzzel.settings.colors.background == "010203ff")
        (
            (c default).wayland.windowManager.hyprland.settings.config.general.col.active_border
            == "rgba(A7C080ff)"
        )
        (
            (c custom).wayland.windowManager.hyprland.settings.config.general.col.active_border
            == "rgba(123456ff)"
        )
        (
            (c override).wayland.windowManager.hyprland.settings.config.general.col.active_border
            == "rgba(ABCDEFff)"
        )
        (
            (c native).wayland.windowManager.hyprland.settings.config.general.col.active_border
            == "rgba(010203ff)"
        )
        (builtins.hasContext (builtins.head (c default).services.hyprpaper.settings.wallpaper).path)
        (c default).services.hyprpaper.enable
        (!(c native).services.hyprpaper.enable)
        (
            (c default).services.hyprpaper.settings.wallpaper == [
                {
                    monitor = "";
                    path = "${base.wallpaper}";
                    fit_mode = "cover";
                }
            ]
        )
        ((c default).systemd.user.services.hyprpaper.Unit.PartOf == [ (c default).wayland.systemd.target ])
        ((c disabled).programs.fuzzel.settings == { })
    ];
in
assert lib.assertMsg (lib.all (x: x) tests) "Shared theme integration failed";
{
    default = report default;
    custom = report custom;
    override = report override;
    native = report native;
    disabled = report disabled;
    noWallpaper = report noWallpaper;
    noApps = report noApps;
}
