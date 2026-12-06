{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.theme;
    colorRoles = {
        background = "Main background and terminal black.";
        surface = "Raised surfaces and inactive UI backgrounds.";
        selection = "Selection background.";
        muted = "Muted text, comments, inactive borders, and terminal bright black.";
        foregroundDim = "Secondary foreground.";
        foreground = "Main foreground, cursor fill, and terminal white.";
        foregroundLight = "Light foreground.";
        foregroundBright = "Brightest foreground and terminal bright white.";
        red = "Errors, deletions, and red accents.";
        orange = "Constants, archive files, and orange accents.";
        yellow = "Warnings, search matches, and yellow accents.";
        green = "Success, active borders, controls, and green accents.";
        cyan = "Paths, hints, and cyan/aqua accents.";
        blue = "Directories, information, and blue accents.";
        purple = "Keywords, media, and purple accents.";
        primary = "Main theme accent.";
        secondary = "Supporting theme accent.";
        accent = "Additional syntax accent used by the Base16 editor integration.";
    };
    colorOptions = lib.mapAttrs (
        name: role:
        lib.mkOption {
            type = lib.types.strMatching "#[0-9a-fA-F]{6}";
            description = "${role} Color as #RRGGBB.";
        }
    ) colorRoles;
    paletteType = lib.types.submodule (
        { config, ... }:
        {
            options = colorOptions // {
                primary = colorOptions.primary // {
                    default = config.green;
                };
                secondary = colorOptions.secondary // {
                    default = config.blue;
                };
            };
        }
    );
    themeType = lib.types.submodule {
        options = {
            colors = lib.mkOption {
                type = paletteType;
                description = "Complete named color palette.";
            };
            polarity = lib.mkOption {
                type = lib.types.enum [
                    "dark"
                    "light"
                ];
                default = "dark";
                description = "Theme background polarity.";
            };
            wallpaper = lib.mkOption {
                type = lib.types.nullOr lib.types.path;
                default = null;
                description = "Wallpaper copied into the Nix store, or null to leave it unmanaged.";
            };
        };
    };
    selected =
        cfg.themes.${cfg.name}
            or (throw "goggin-os.theme.name: unknown theme '${cfg.name}'. Available themes: ${lib.concatStringsSep ", " (builtins.attrNames cfg.themes)}");
in
{
    options.goggin-os.theme = {
        enable = lib.mkEnableOption "shared application colors and desktop wallpaper" // {
            default = true;
        };
        name = lib.mkOption {
            type = lib.types.str;
            default = "everforest";
            description = "Name of a registered GogginOS theme.";
        };
        themes = lib.mkOption {
            type = lib.types.attrsOf themeType;
            default = { };
            description = "Named themes; add a complete palette and optional wallpaper here.";
        };
        colors = lib.mkOption {
            type = lib.types.submodule {
                options = lib.mapAttrs (
                    slot: option: option // { default = selected.colors.${slot}; }
                ) colorOptions;
            };
            default = { };
            description = "Resolved palette; override individual colors without replacing the remaining colors.";
        };
        polarity = lib.mkOption {
            type = lib.types.enum [
                "dark"
                "light"
            ];
            default = selected.polarity;
            description = "Resolved background polarity.";
        };
        cursor = {
            enable = lib.mkEnableOption "palette-matched desktop mouse cursors" // {
                default = true;
            };
            size = lib.mkOption {
                type = lib.types.ints.positive;
                default = 24;
                description = "Mouse cursor size in logical pixels.";
            };
            fill = lib.mkOption {
                type = lib.types.strMatching "#[0-9a-fA-F]{6}";
                default = if cfg.polarity == "dark" then cfg.colors.background else cfg.colors.foreground;
                description = "Mouse cursor fill color.";
            };
            outline = lib.mkOption {
                type = lib.types.strMatching "#[0-9a-fA-F]{6}";
                default = if cfg.polarity == "dark" then cfg.colors.foreground else cfg.colors.background;
                description = "Mouse cursor outline color.";
            };
            accent = lib.mkOption {
                type = lib.types.strMatching "#[0-9a-fA-F]{6}";
                default = cfg.colors.green;
                description = "Mouse cursor activity accent color.";
            };
        };
        wallpaper = lib.mkOption {
            type = lib.types.nullOr lib.types.path;
            default = selected.wallpaper;
            description = "Resolved wallpaper; null disables wallpaper management.";
        };
    };
    config = {
        goggin-os.theme.themes.everforest = import ../../themes/everforest;
        dconf.settings."org/gnome/desktop/interface".color-scheme = lib.mkIf (
            cfg.enable && pkgs.stdenv.hostPlatform.isLinux
        ) (lib.mkDefault "prefer-${cfg.polarity}");
    };
}
