{
    home-manager,
    modules,
    pkgs,
}:
let
    inherit (pkgs) lib;
    linux = pkgs.stdenv.hostPlatform.isLinux;
    mkHome =
        extra:
        home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
                modules.hyprland
                {
                    home.username = "cursor-test";
                    home.homeDirectory = if linux then "/home/cursor-test" else "/Users/cursor-test";
                    home.stateVersion = "26.05";
                    goggin-os.hyprland.enable = lib.mkDefault linux;
                    programs.ghostty.enable = false;
                }
                extra
            ];
        };
    default = mkHome { };
    custom = mkHome {
        goggin-os.theme.colors = {
            foreground = "#123456";
            background = "#654321";
            green = "#AABBCC";
        };
    };
    light = mkHome {
        goggin-os.theme = {
            polarity = "light";
            colors = {
                foreground = "#29313A";
                background = "#F5F1E8";
            };
        };
    };
    override = mkHome {
        goggin-os.theme.cursor = {
            fill = "#112233";
            outline = "#DDEEFF";
            accent = "#778899";
            size = 32;
        };
    };
    native = mkHome (
        lib.optionalAttrs linux {
            home.pointerCursor = {
                package = pkgs.vanilla-dmz;
                name = "Vanilla-DMZ";
                size = 48;
            };
        }
    );
    disabled = mkHome { goggin-os.theme.cursor.enable = false; };
    themeDisabled = mkHome { goggin-os.theme.enable = false; };
    desktopDisabled = mkHome { goggin-os.hyprland.enable = false; };
    pointerDisabled = mkHome { home.pointerCursor.enable = false; };
    c = x: x.config;
    pointer = x: (c x).home.pointerCursor;
    pointerEnabled = x: ((pointer x).enable or false);
    report = x: builtins.unsafeDiscardStringContext x.activationPackage.drvPath;
    tests = [
        ((c default).goggin-os.theme.cursor.fill == "#2D353B")
        ((c custom).goggin-os.theme.cursor.fill == "#654321")
        ((c custom).goggin-os.theme.cursor.outline == "#123456")
        ((c custom).goggin-os.theme.cursor.accent == "#AABBCC")
        ((c light).goggin-os.theme.cursor.fill == "#29313A")
        ((c light).goggin-os.theme.cursor.outline == "#F5F1E8")
        ((c override).goggin-os.theme.cursor.size == 32)
        (!pointerEnabled disabled)
        (!pointerEnabled themeDisabled)
        (!pointerEnabled desktopDisabled)
    ]
    ++ (
        if linux then
            [
                (pointer default).enable
                ((pointer default).size == 24)
                (
                    (pointer default).package.palette == {
                        fill = "#2D353B";
                        outline = "#D3C6AA";
                        accent = "#A7C080";
                    }
                )
                ((pointer custom).name != (pointer default).name)
                ((pointer custom).package.palette.fill == "#654321")
                ((pointer override).package.palette.fill == "#112233")
                ((pointer override).package.palette.outline == "#DDEEFF")
                ((pointer override).package.palette.accent == "#778899")
                ((pointer override).size == 32)
                ((pointer native).name == "Vanilla-DMZ")
                ((pointer native).size == 48)
                ((pointer native).package == pkgs.vanilla-dmz)
                (builtins.elem {
                    _args = [
                        "XCURSOR_THEME"
                        "Vanilla-DMZ"
                    ];
                } (c native).wayland.windowManager.hyprland.settings.env)
                (!((c default).wayland.windowManager.hyprland.settings.config.cursor.enable_hyprcursor))
                (pointer default).gtk.enable
                (pointer default).x11.enable
                (!(pointer pointerDisabled).enable)
                (!((c pointerDisabled).home.activation ? gogginCursor))
                ((c default).home.activation.gogginCursor.data != "")
            ]
        else
            [ (!pointerEnabled default) ]
    );
in
assert lib.assertMsg (lib.all (x: x) tests) "Palette-matched cursor configuration failed";
{
    default = report default;
    custom = report custom;
    native = report native;
    disabled = report disabled;
    themeDisabled = report themeDisabled;
    desktopDisabled = report desktopDisabled;
}
