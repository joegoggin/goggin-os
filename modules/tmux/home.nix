{
    config,
    lib,
    pkgs,
    ...
}:
let
    aliases = {
        tn = lib.mkDefault "tmux new-session -s";
        ta = lib.mkDefault "tmux attach-session -t";
    };
    theme = config.goggin-os.theme;
    c = theme.colors;
    colors =
        if theme.enable then
            {
                bar = "bg=${c.background},fg=${c.foreground}";
                active = "bg=${c.primary},fg=${c.background},bold";
                inactive = "bg=${c.secondary},fg=${c.background}";
            }
        else
            {
                bar = "default";
                active = "reverse,bold";
                inactive = "default";
            };
    clipboard = lib.getExe (
        pkgs.writeShellApplication {
            name = "tmux-copy";
            text =
                if pkgs.stdenv.hostPlatform.isDarwin then
                    ''
                        exec /usr/bin/pbcopy
                    ''
                else
                    ''
                        if [[ -n "''${WAYLAND_DISPLAY:-}" ]]; then
                            exec ${pkgs.wl-clipboard}/bin/wl-copy
                        fi
                        if [[ -n "''${DISPLAY:-}" ]]; then
                            exec ${pkgs.xclip}/bin/xclip -in -selection clipboard
                        fi
                        # Retain the tmux buffer and OSC 52 clipboard support in headless sessions.
                        cat >/dev/null
                    '';
        }
    );
in
{
    imports = [ ../theme/home.nix ];

    options.goggin-os.tmux.enable = lib.mkEnableOption "the configured tmux terminal multiplexer" // {
        default = true;
    };

    config = lib.mkMerge [
        { programs.tmux.enable = lib.mkDefault config.goggin-os.tmux.enable; }
        (lib.mkIf config.programs.tmux.enable {
            programs.zsh.shellAliases = aliases;
            programs.bash.shellAliases = aliases;

            programs.tmux = {
                prefix = lib.mkDefault "C-f";
                baseIndex = lib.mkDefault 1;
                historyLimit = lib.mkDefault 100000;
                mouse = lib.mkDefault true;
                keyMode = lib.mkDefault "vi";
                secureSocket = lib.mkDefault false;
                terminal = lib.mkDefault "tmux-256color";
                focusEvents = lib.mkDefault true;
                sensibleOnTop = lib.mkDefault true;
                plugins = with pkgs.tmuxPlugins; [
                    vim-tmux-navigator
                    {
                        plugin = yank;
                        extraConfig = "set -g @override_copy_command '${clipboard}'";
                    }
                ];
                extraConfig = lib.mkBefore ''
                    set -g renumber-windows on
                    set -s set-clipboard on
                    set -s extended-keys on
                    set -s terminal-features[100] 'xterm-ghostty:RGB'
                    set -g update-environment[100] WAYLAND_DISPLAY

                    bind h previous-window
                    bind l next-window
                    bind j select-pane -D
                    bind k select-pane -U
                    bind v split-window -h
                    bind H split-window -v
                    bind Left resize-pane -L 5
                    bind Right resize-pane -R 5
                    bind Down resize-pane -D 5
                    bind Up resize-pane -U 5
                    bind R source-file "${config.xdg.configHome}/tmux/tmux.conf" \; display-message "Config Reloaded!"
                    bind '"' split-window -v -c "#{pane_current_path}"
                    bind % split-window -h -c "#{pane_current_path}"

                    bind -T copy-mode WheelUpPane select-pane \; send-keys -X -N 2 scroll-up
                    bind -T copy-mode WheelDownPane select-pane \; send-keys -X -N 2 scroll-down
                    bind -T copy-mode-vi WheelUpPane select-pane \; send-keys -X -N 2 scroll-up
                    bind -T copy-mode-vi WheelDownPane select-pane \; send-keys -X -N 2 scroll-down
                    bind -T root S-WheelUpPane if-shell -F "#{mouse_any_flag}" { send-keys -M }
                    bind -T root S-WheelDownPane if-shell -F "#{mouse_any_flag}" { send-keys -M }
                    bind -T copy-mode-vi v send-keys -X begin-selection
                    bind -T copy-mode-vi C-v send-keys -X rectangle-toggle
                    bind -T copy-mode-vi C-c send-keys -X copy-pipe-and-cancel '${clipboard}'

                    set -g status-style "${colors.bar}"
                    set -g message-style "${colors.inactive}"
                    set -g mode-style "${colors.active}"
                    set -g status-left "#[${colors.inactive}] #{?pane_in_mode,COPY ,}#{?client_prefix, , } #[default] "
                    set -g status-right-length 80
                    set -g status-right "#[${colors.inactive}] #S "
                    set -g window-status-current-style default
                    set -g window-status-current-format "#[${colors.active}] #{window_index}  #{window_name} "
                    set -g window-status-format "#[${colors.inactive}] #{window_index}  #{window_name} "
                '';
            };
        })
    ];
}
