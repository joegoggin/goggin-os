{ config, lib, ... }:
let
    theme = config.goggin-os.theme;
    c = theme.colors;
    # Standard ANSI order, then bright ANSI colors.
    ansi = [
        c.background
        c.red
        c.green
        c.yellow
        c.blue
        c.purple
        c.cyan
        c.foreground
        c.muted
        c.red
        c.green
        c.yellow
        c.blue
        c.purple
        c.cyan
        c.foregroundBright
    ];
in
{
    config = lib.mkIf (theme.enable && config.programs.ghostty.enable) {
        programs.ghostty.settings = {
            background = lib.mkDefault c.background;
            foreground = lib.mkDefault c.foreground;
            cursor-color = lib.mkDefault c.foreground;
            cursor-text = lib.mkDefault c.background;
            selection-background = lib.mkDefault c.selection;
            selection-foreground = lib.mkDefault c.foreground;
            palette = lib.mkDefault (lib.imap0 (i: color: "${toString i}=${color}") ansi);
        };
    };
}
