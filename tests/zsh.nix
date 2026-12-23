{
    home-manager,
    modules,
    pkgs,
}:
let
    inherit (pkgs) lib;
    mkHome =
        extra:
        home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
                modules.zsh
                {
                    home.username = "zsh-test";
                    home.homeDirectory =
                        if pkgs.stdenv.hostPlatform.isLinux then "/home/zsh-test" else "/Users/zsh-test";
                    home.stateVersion = "26.05";
                }
                extra
            ];
        };
    default = mkHome { };
    custom = mkHome {
        goggin-os.theme.colors = {
            primary = "#123456";
            secondary = "#654321";
            background = "#112233";
            foreground = "#ABCDEF";
        };
    };
    named = mkHome {
        goggin-os.theme = {
            name = "custom";
            themes.custom.colors = (import ../themes/everforest).colors // {
                primary = "#8844AA";
            };
        };
    };
    native = mkHome {
        programs.zsh = {
            enableCompletion = false;
            autosuggestion.highlight = "fg=#010203";
            syntaxHighlighting.styles.command = "fg=#010203";
        };
    };
    promptDisabled = mkHome { goggin-os.zsh.prompt.enable = false; };
    disabled = mkHome { goggin-os.zsh.enable = false; };
    nativeDisabled = mkHome { programs.zsh.enable = false; };
    themeDisabled = mkHome { goggin-os.theme.enable = false; };
    c = home: home.config;
    prompt = home: (c home).xdg.configFile."goggin-os/zsh/p10k.zsh".text;
    report = home: builtins.unsafeDiscardStringContext home.activationPackage.drvPath;
    tests = [
        (c default).programs.zsh.enable
        (c default).programs.zsh.autosuggestion.enable
        (c default).programs.zsh.syntaxHighlighting.enable
        (c default).programs.zsh.enableCompletion
        ((c default).programs.zsh.oh-my-zsh.plugins == [ "git" ])
        (!(c default).programs.bash.enable)
        (!((c default).goggin-os ? yazi))
        (!((c default).goggin-os ? development))
        (lib.hasInfix "POWERLEVEL9K_DIR_BACKGROUND='#A7C080'" (prompt default))
        (lib.hasInfix "POWERLEVEL9K_DIR_BACKGROUND='#123456'" (prompt custom))
        (lib.all
            (
                state:
                lib.hasInfix "POWERLEVEL9K_VCS_${state}_BACKGROUND='#7FBBB3'" (prompt default)
                && lib.hasInfix "POWERLEVEL9K_VCS_${state}_BACKGROUND='#654321'" (prompt custom)
                && lib.hasInfix "POWERLEVEL9K_VCS_${state}_BACKGROUND='4'" (prompt themeDisabled)
            )
            [ "CLEAN" "UNTRACKED" ]
        )
        (lib.hasInfix "POWERLEVEL9K_OS_ICON_FOREGROUND='#112233'" (prompt custom))
        (lib.hasInfix "meta='%F{#ABCDEF}'" (prompt custom))
        (lib.hasInfix "POWERLEVEL9K_DIR_BACKGROUND='#8844AA'" (prompt named))
        (lib.hasInfix "POWERLEVEL9K_STATUS_OK_FOREGROUND='#A7C080'" (prompt named))
        (lib.all
            (
                key:
                lib.hasInfix "POWERLEVEL9K_DIR_${key}='#2D353B'" (prompt default)
                && lib.hasInfix "POWERLEVEL9K_DIR_${key}='#112233'" (prompt custom)
                && lib.hasInfix "POWERLEVEL9K_DIR_${key}='0'" (prompt themeDisabled)
            )
            [
                "FOREGROUND"
                "SHORTENED_FOREGROUND"
                "ANCHOR_FOREGROUND"
            ]
        )
        (lib.hasInfix "POWERLEVEL9K_DIR_ANCHOR_BOLD=true" (prompt default))
        (lib.hasInfix "POWERLEVEL9K_TRANSIENT_PROMPT=always" (prompt default))
        (lib.hasInfix "POWERLEVEL9K_INSTANT_PROMPT=verbose" (prompt default))
        (lib.hasInfix "POWERLEVEL9K_TIME_FORMAT='%D{%I:%M:%S %p}'" (prompt default))
        (!(lib.hasInfix "@color_" (prompt default)))
        ((c default).programs.zsh.autosuggestion.highlight == "fg=#859289")
        (!(c native).programs.zsh.enableCompletion)
        ((c native).programs.zsh.autosuggestion.highlight == "fg=#010203")
        ((c native).programs.zsh.syntaxHighlighting.styles.command == "fg=#010203")
        (c promptDisabled).programs.zsh.enable
        (!((c promptDisabled).xdg.configFile ? "goggin-os/zsh/p10k.zsh"))
        (!(lib.hasInfix "powerlevel10k" (c promptDisabled).programs.zsh.initContent))
        (!(c disabled).programs.zsh.enable)
        (!((c disabled).xdg.configFile ? "goggin-os/zsh/p10k.zsh"))
        (!(c nativeDisabled).programs.zsh.enable)
        (!((c nativeDisabled).xdg.configFile ? "goggin-os/zsh/p10k.zsh"))
        (lib.hasInfix "POWERLEVEL9K_DIR_BACKGROUND='2'" (prompt themeDisabled))
        (lib.hasInfix "meta='%F{7}'" (prompt themeDisabled))
        (!(lib.hasInfix "#A7C080" (prompt themeDisabled)))
    ];
    syntaxCheck =
        pkgs.runCommand "zsh-prompt-syntax-check"
            {
                nativeBuildInputs = [
                    pkgs.zsh
                    pkgs.python3
                    pkgs.git
                ];
            }
            ''
                zsh -n ${pkgs.writeText "goggin-zshrc" (c default).programs.zsh.initContent}
                zsh -n ${(c default).xdg.configFile."goggin-os/zsh/p10k.zsh".source}
                zsh -n ${(c themeDisabled).xdg.configFile."goggin-os/zsh/p10k.zsh".source}
                python3 ${./zsh-smoke.py} ${pkgs.zsh}/bin/zsh ${pkgs.writeText "goggin-zshrc" (c default).programs.zsh.initContent} ${pkgs.oh-my-zsh}/share/oh-my-zsh ${(c default).home.homeDirectory}
                touch "$out"
            '';
in
assert lib.assertMsg (lib.all (x: x) tests) "Zsh prompt configuration failed";
{
    evaluations = {
        default = report default;
        custom = report custom;
        named = report named;
        native = report native;
        promptDisabled = report promptDisabled;
        disabled = report disabled;
        nativeDisabled = report nativeDisabled;
        themeDisabled = report themeDisabled;
    };
    inherit syntaxCheck;
}
