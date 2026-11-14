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
        "0" = "base00";
        "1" = "base08";
        "2" = "base0B";
        "3" = "base0A";
        "4" = "base0D";
        "5" = "base0E";
        "6" = "base0C";
        "7" = "base05";
        "8" = "base03";
        "67" = "base0D";
        "76" = "base0B";
        "196" = "base08";
        "208" = "base09";
        "232" = "base00";
        "240" = "base02";
        "242" = "base03";
        "250" = "base04";
        "254" = "base05";
        "255" = "base07";
    };
    indices = builtins.attrNames colorSlots;
    prompt = builtins.replaceStrings (map (index: "@color_${index}@") indices) (map (
        index: if theme.enable then c.${colorSlots.${index}} else index
    ) indices) (builtins.readFile ./p10k.zsh.in);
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
                autosuggestion.highlight = lib.mkDefault "fg=${c.base03}";
                syntaxHighlighting.styles = lib.mapAttrs (_: lib.mkDefault) {
                    command = "fg=${c.base0B}";
                    builtin = "fg=${c.base0B}";
                    alias = "fg=${c.base0B}";
                    function = "fg=${c.base0B}";
                    single-quoted-argument = "fg=${c.base0A}";
                    double-quoted-argument = "fg=${c.base0A}";
                    dollar-quoted-argument = "fg=${c.base0A}";
                    unknown-token = "fg=${c.base08},bold";
                    comment = "fg=${c.base03}";
                };
            };
        })
    ];
}
