{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.programs.yazi;
    toggleWatch = pkgs.writeShellApplication {
        name = "yazi-toggle-watch-state";
        runtimeInputs = [ pkgs.coreutils ];
        text = builtins.readFile ./toggle-watch-state.sh;
    };
    shellIntegration = builtins.readFile ./shell-integration.sh;
in
{
    imports = [
        ../theme/home.nix
        ./theme.nix
    ];

    options.goggin-os.yazi.enable = lib.mkEnableOption "the configured Yazi file manager" // {
        default = true;
    };

    config = lib.mkMerge [
        { programs.yazi.enable = lib.mkDefault config.goggin-os.yazi.enable; }
        (lib.mkIf cfg.enable {
            programs.yazi = {
                # The custom wrapper adds tmux handoff to the usual cwd behavior.
                enableBashIntegration = false;
                enableZshIntegration = false;
                extraPackages =
                    with pkgs;
                    [
                        git
                        tmux
                        mediainfo
                        exiftool
                    ]
                    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.xdg-utils ];
                plugins = {
                    git = {
                        package = lib.mkDefault pkgs.yaziPlugins.git;
                        setup = lib.mkDefault true;
                        settings = lib.mkDefault { order = 1500; };
                    };
                    tmux-session = lib.mkDefault ./plugins/tmux-session.yazi;
                };
                settings = {
                    mgr = {
                        show_hidden = lib.mkDefault true;
                        mouse_events = lib.mkDefault [
                            "click"
                            "scroll"
                        ];
                    };
                    tasks.suppress_preload = lib.mkDefault true;
                    plugin.prepend_fetchers = [
                        {
                            url = "*";
                            run = "git";
                            group = "git";
                        }
                        {
                            url = "*/";
                            run = "git";
                            group = "git";
                        }
                    ];
                };
                keymap.mgr.prepend_keymap = [
                    {
                        on = "s";
                        run = "plugin tmux-session";
                        desc = "Choose or create tmux session";
                    }
                    {
                        on = "t";
                        run = "shell -- ${lib.getExe toggleWatch} %h";
                        desc = "Toggle watched state";
                    }
                    {
                        on = "T";
                        run = "tab_create --current";
                        desc = "Create a new tab with CWD";
                    }
                    {
                        on = [
                            "g"
                            "p"
                        ];
                        run = "cd ~/Projects";
                        desc = "Go ~/Projects";
                    }
                    {
                        on = [
                            "g"
                            "t"
                        ];
                        run = "cd ~/Templates";
                        desc = "Go ~/Templates";
                    }
                ];
                keymap.input.prepend_keymap = [
                    {
                        on = "u";
                        run = "undo";
                        desc = "Undo the last operation";
                    }
                ];
            };
            programs.bash = {
                enable = lib.mkDefault true;
                initExtra = shellIntegration;
            };
            programs.zsh.initContent = lib.mkIf config.programs.zsh.enable shellIntegration;
            programs.zoxide.enable = lib.mkDefault true;
            home.packages = [ pkgs.tmux ];
        })
    ];
}
