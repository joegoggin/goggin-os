{ config, lib, ... }:
let
    theme = config.goggin-os.theme;
    c = theme.colors;
    # Standard ANSI order, then bright ANSI colors.
    ansi = [
        c.base00
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base05
        c.base03
        c.base08
        c.base0B
        c.base0A
        c.base0D
        c.base0E
        c.base0C
        c.base07
    ];
in
{
    config = lib.mkIf (theme.enable && config.programs.ghostty.enable) {
        programs.ghostty.settings = {
            background = lib.mkDefault c.base00;
            foreground = lib.mkDefault c.base05;
            cursor-color = lib.mkDefault c.base05;
            cursor-text = lib.mkDefault c.base00;
            selection-background = lib.mkDefault c.base02;
            selection-foreground = lib.mkDefault c.base05;
            palette = lib.mkDefault (lib.imap0 (i: color: "${toString i}=${color}") ansi);
        };
    };
}
