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
                goggin-os.hyprland.lock.enable = linux;
            } extra
        );
    default = all { };
    custom = all {
        goggin-os.theme = {
            name = "custom";
            themes.custom = {
                polarity = "light";
                colors = lib.mapAttrs (_: _: "#123456") (
                    builtins.removeAttrs base.colors [
                        "primary"
                        "secondary"
                    ]
                );
            };
        };
    };
    distinct = all {
        goggin-os.theme.colors = {
            background = "#000001";
            surface = "#000002";
            selection = "#000003";
            muted = "#000004";
            foregroundDim = "#000005";
            foreground = "#000006";
            foregroundLight = "#000007";
            foregroundBright = "#000008";
            red = "#000009";
            orange = "#00000A";
            yellow = "#00000B";
            green = "#00000C";
            cyan = "#00000D";
            blue = "#00000E";
            purple = "#00000F";
            accent = "#000010";
        };
    };
    override = all {
        goggin-os.theme.colors.green = "#ABCDEF";
        goggin-os.theme.colors.primary = "#123456";
    };
    polarityOverride = all { goggin-os.theme.polarity = "light"; };
    native = all {
        dconf.settings."org/gnome/desktop/interface".color-scheme = "default";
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
    desktopPolarity = home: (c home).dconf.settings."org/gnome/desktop/interface".color-scheme or null;
    palette = home: (c home).programs.nixvim.colorschemes.base16.colorscheme;
    report = home: builtins.unsafeDiscardStringContext home.activationPackage.drvPath;
    expectedBase16 = {
        base00 = "#2D353B";
        base01 = "#343F44";
        base02 = "#3D484D";
        base03 = "#859289";
        base04 = "#9DA9A0";
        base05 = "#D3C6AA";
        base06 = "#D3C6AA";
        base07 = "#D3C6AA";
        base08 = "#E67E80";
        base09 = "#E69875";
        base0A = "#DBBC7F";
        base0B = "#A7C080";
        base0C = "#83C092";
        base0D = "#7FBBB3";
        base0E = "#D699B6";
        base0F = "#E69875";
    };
    tests = [
        (
            if linux then
                (c default).programs.hyprlock.settings.background.path == "${base.wallpaper}"
            else
                true
        )
        (
            if linux then
                (c override).programs.hyprlock.settings.input-field.outer_color == "rgba(123456ff)"
            else
                true
        )
        (
            if linux then
                (c noWallpaper).programs.hyprlock.settings.background == {
                    monitor = "";
                    color = "rgba(2D353Bff)";
                }
            else
                true
        )
        (if linux then !((c disabled).programs.hyprlock.settings.background ? path) else true)
        ((c default).goggin-os.theme.colors.primary == "#A7C080")
        ((c default).goggin-os.theme.colors.secondary == "#7FBBB3")
        ((c custom).goggin-os.theme.colors.primary == (c custom).goggin-os.theme.colors.green)
        ((c custom).goggin-os.theme.colors.secondary == (c custom).goggin-os.theme.colors.blue)
        ((c default).programs.ghostty.settings.background == [ base.colors.background ])
        (builtins.length (c default).programs.ghostty.settings.palette == 16)
        (palette default == expectedBase16)
        (
            builtins.attrValues (palette distinct) == [
                "#000001"
                "#000002"
                "#000003"
                "#000004"
                "#000005"
                "#000006"
                "#000007"
                "#000008"
                "#000009"
                "#00000A"
                "#00000B"
                "#00000C"
                "#00000D"
                "#00000E"
                "#00000F"
                "#000010"
            ]
        )
        ((c default).programs.yazi.theme.mgr.cwd.fg == base.colors.cyan)
        (!(lib.hasAttrByPath [ "app" "overall" "bg" ] (c default).programs.yazi.theme))
        (builtins.any (
            rule: (rule.url or null) == "*/" && rule.fg == (c override).goggin-os.theme.colors.primary
        ) (c override).programs.yazi.theme.filetype.rules)
        ((c override).programs.yazi.theme.icon.prepend_conds == [
            {
                "if" = "dir & !link & !orphan & !sticky & !dummy & hovered";
                text = "";
                fg = "#123456";
            }
            {
                "if" = "dir & !link & !orphan & !sticky & !dummy";
                text = "";
                fg = "#123456";
            }
        ])
        (lib.hasSuffix "/wallpaper.png" (toString (c default).goggin-os.theme.wallpaper))
        ((c custom).programs.ghostty.settings.background == [ "#123456" ])
        ((palette custom).base0B == "#123456")
        ((c custom).programs.nixvim.opts.background == "light")
        ((c custom).programs.yazi.theme.mgr.cwd.fg == "#123456")
        ((c custom).goggin-os.theme.wallpaper == null)
        ((c override).programs.ghostty.settings.background == [ base.colors.background ])
        (builtins.elem "2=#ABCDEF" (c override).programs.ghostty.settings.palette)
        ((palette override).base0B == "#ABCDEF")
        ((palette override).base00 == base.colors.background)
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
        (invalid { goggin-os.theme.colors.background = "bad"; })
        (invalid { goggin-os.theme.colors.base0B = "#ABCDEF"; })
        (invalid {
            goggin-os.theme = {
                name = "legacy";
                themes.legacy.colors = expectedBase16;
            };
        })
        (invalid {
            goggin-os.theme = {
                name = "incomplete";
                themes.incomplete.colors.background = "#000000";
            };
        })
    ]
    ++ lib.optionals linux [
        (desktopPolarity default == "prefer-dark")
        (desktopPolarity custom == "prefer-light")
        (desktopPolarity polarityOverride == "prefer-light")
        (desktopPolarity native == "default")
        (desktopPolarity disabled == null)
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
            == "rgba(123456ff)"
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
