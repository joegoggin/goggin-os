{
    config,
    lib,
    pkgs,
    ...
}:
let
    enabled =
        pkgs.stdenv.hostPlatform.isLinux
        && config.goggin-os.hyprland.enable
        && config.wayland.windowManager.hyprland.enable
        && config.services.swaync.enable
        && config.programs.ghostty.enable
        && config.programs.ghostty.package != null
        && config.programs.codex.enable;
    tmux = config.programs.tmux;
    python = pkgs.python3.withPackages (packages: [ packages.markdown-it-py ]);
    # Official white Blossom from the OpenAI brand asset archive.
    icon = pkgs.runCommand "openai-blossom.png" { nativeBuildInputs = [ pkgs.librsvg ]; } ''
        rsvg-convert --keep-aspect-ratio --width 64 --height 64 \
            --output "$out" ${./openai-blossom.svg}
    '';
    wrapCodex =
        package:
        pkgs.symlinkJoin {
            name = "codex-with-desktop-notifications-${lib.getVersion package}";
            version = lib.getVersion package;
            paths = [ package ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            meta = package.meta;
            postBuild = ''
                rm "$out/bin/codex"
                makeWrapper ${lib.getExe python} "$out/bin/codex" \
                    --add-flags "${./codex-notifications.py} ${icon} ${lib.getExe package}" \
                    --prefix PATH : "${
                        lib.makeBinPath [
                            (if tmux.package != null then tmux.package else pkgs.tmux)
                            config.programs.ghostty.package
                            pkgs.libnotify
                            pkgs.systemd
                        ]
                    }"
            '';
        };
in
{
    options.programs.codex.package = lib.mkOption {
        apply = package: if enabled && package != null then wrapCodex package else package;
    };

    config = lib.mkIf enabled {
        programs.codex = {
            settings.tui = {
                notifications = lib.mkDefault [
                    "agent-turn-complete"
                    "approval-requested"
                    "plan-mode-prompt"
                    "async-question"
                ];
                notification_condition = lib.mkDefault "unfocused";
                notification_method = lib.mkDefault "osc9";
            };
        };
        programs.ghostty.settings.desktop-notifications = lib.mkDefault true;
        wayland.windowManager.hyprland.settings.window_rule = [
            {
                name = "ghostty-focus-on-activate";
                match.class = "com[.]mitchellh[.]ghostty";
                focus_on_activate = true;
            }
        ];
        programs.tmux.extraConfig = lib.mkIf tmux.enable (
            lib.mkAfter ''
                set -s focus-events on
            ''
        );
    };
}
