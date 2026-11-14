{ config, lib, ... }:
let
    cfg = config.goggin-os.theme;
    slots = map (n: "base${n}") [
        "00"
        "01"
        "02"
        "03"
        "04"
        "05"
        "06"
        "07"
        "08"
        "09"
        "0A"
        "0B"
        "0C"
        "0D"
        "0E"
        "0F"
    ];
    colorOptions = lib.genAttrs slots (
        slot:
        lib.mkOption {
            type = lib.types.strMatching "#[0-9a-fA-F]{6}";
            description = "Base16 ${slot} color, as #RRGGBB.";
        }
    );
    paletteType = lib.types.submodule { options = colorOptions; };
    themeType = lib.types.submodule {
        options = {
            colors = lib.mkOption {
                type = paletteType;
                description = "Complete Base16 palette.";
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
            description = "Resolved palette; override individual slots without replacing the remaining colors.";
        };
        polarity = lib.mkOption {
            type = lib.types.enum [
                "dark"
                "light"
            ];
            default = selected.polarity;
            description = "Resolved background polarity.";
        };
        wallpaper = lib.mkOption {
            type = lib.types.nullOr lib.types.path;
            default = selected.wallpaper;
            description = "Resolved wallpaper; null disables wallpaper management.";
        };
    };
    config.goggin-os.theme.themes.everforest = import ../../themes/everforest;
}
