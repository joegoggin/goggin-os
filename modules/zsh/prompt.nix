{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.zsh;
    theme = config.goggin-os.theme;
    c = theme.colors;
    active = cfg.enable && config.programs.zsh.enable;
    colorSlots = {
        "0" = "background";
        "1" = "red";
        "2" = "green";
        "3" = "yellow";
        "4" = "blue";
        "5" = "purple";
        "6" = "cyan";
        "7" = "foreground";
        "8" = "muted";
        "67" = "blue";
        "76" = "green";
        "196" = "red";
        "208" = "orange";
        "232" = "background";
        "240" = "selection";
        "242" = "muted";
        "250" = "foregroundDim";
        "254" = "foreground";
        "255" = "foregroundBright";
    };
    indices = builtins.attrNames colorSlots;
    prompt =
        builtins.replaceStrings
            ((map (index: "@color_${index}@") indices) ++ [ "@color_primary@" "@color_secondary@" ])
            (
                (map (index: if theme.enable then c.${colorSlots.${index}} else index) indices)
                ++ [
                    (if theme.enable then c.primary else "2")
                    (if theme.enable then c.secondary else "4")
                ]
            )
            (builtins.readFile ./p10k.zsh.in);
in
{
    config = lib.mkMerge [
        (lib.mkIf (active && cfg.prompt.enable) {
            xdg.configFile."goggin-os/zsh/p10k.zsh".text = lib.mkDefault prompt;
            programs.zsh.initContent = lib.mkMerge [
                (lib.mkOrder 500 ''
                    if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
                        source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
                    fi
                '')
                (lib.mkOrder 1000 ''
                    source ${config.xdg.configFile."goggin-os/zsh/p10k.zsh".source}
                    typeset -g POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
                    source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
                '')
            ];
        })
        (lib.mkIf (active && theme.enable) {
            programs.zsh = {
                autosuggestion.highlight = lib.mkDefault "fg=${c.muted}";
                syntaxHighlighting.styles = lib.mapAttrs (_: lib.mkDefault) {
                    command = "fg=${c.green}";
                    builtin = "fg=${c.green}";
                    alias = "fg=${c.green}";
                    function = "fg=${c.green}";
                    single-quoted-argument = "fg=${c.yellow}";
                    double-quoted-argument = "fg=${c.yellow}";
                    dollar-quoted-argument = "fg=${c.yellow}";
                    unknown-token = "fg=${c.red},bold";
                    comment = "fg=${c.muted}";
                };
            };
        })
    ];
}
