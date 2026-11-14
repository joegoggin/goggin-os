{
    config,
    lib,
    pkgs,
    ...
}:
{
    programs.nixvim = {
        plugins.web-devicons.enable = lib.mkDefault true;

        plugins.telescope = {
            enable = lib.mkDefault true;
            extensions.fzf-native.enable = lib.mkDefault true;

            settings.defaults = {
                path_display = lib.mkDefault [ "smart" ];
                file_ignore_patterns = lib.mkDefault [
                    "node_modules/"
                    "expo/.expo/"
                    "next/.next/"
                    ".yarn/"
                    ".git/"
                    ".expo/"
                    ".next/"
                    ".DS_Store"
                    "target"
                    ".docusaurus"
                    ".react-email"
                    "**/*.lock"
                    ".elixir_ls/"
                    "_build/"
                    "deps/"
                ];
            };
        };

        extraPackages = lib.mkIf config.programs.nixvim.plugins.telescope.enable (
            with pkgs;
            [
                ripgrep
                fd
                git
            ]
        );

        keymaps =
            lib.mkIf
                (
                    config.goggin-os.nixvim.keymaps.telescope.enable && config.programs.nixvim.plugins.telescope.enable
                )
                [
                    {
                        mode = "n";
                        key = "<leader>ff";
                        action.__raw = ''function() require("telescope.builtin").find_files({ no_ignore = true, hidden = true }) end'';
                        options.desc = "Find All Files";
                    }
                    {
                        mode = "n";
                        key = "<leader>fg";
                        action.__raw = ''require("telescope.builtin").git_files'';
                        options.desc = "Find Git Files";
                    }
                    {
                        mode = "n";
                        key = "<leader>fl";
                        action.__raw = ''require("telescope.builtin").live_grep'';
                        options.desc = "Search With Live Grep";
                    }
                    {
                        mode = "n";
                        key = "<leader>fh";
                        action.__raw = ''require("telescope.builtin").help_tags'';
                        options.desc = "Search Help Tags";
                    }
                    {
                        mode = "n";
                        key = "<leader>fd";
                        action.__raw = ''require("telescope.builtin").diagnostics'';
                        options.desc = "Find Diagnostics";
                    }
                    {
                        mode = "n";
                        key = "<leader>fk";
                        action.__raw = ''require("telescope.builtin").keymaps'';
                        options.desc = "Find Keymaps";
                    }
                ];
    };
}
