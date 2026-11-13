{ ... }:
{
    programs.nixvim.plugins.tmux-navigator = {
        # Coordinate Neovim splits with tmux panes (:help tmux-navigator).
        #
        # The focus mappings in keymaps.nix call this plugin explicitly. Disable
        # its default mappings so there is one owner for each key binding. Tmux
        # must also forward navigation keys; installing this plugin alone cannot
        # change how a local tmux session handles an SSH connection.
        enable = true;
        settings.no_mappings = 1;
    };
}
