{
    home-manager,
    module,
    pkgs,
}:
let
    inherit (pkgs) lib;
    mkHome =
        extra:
        home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
                module
                {
                    home.username = "consumer-test";
                    home.homeDirectory =
                        if pkgs.stdenv.hostPlatform.isLinux then "/home/consumer-test" else "/Users/consumer-test";
                    home.stateVersion = "26.05";
                }
                extra
            ];
        };
    customized = mkHome {
        goggin-os.development.languages.python.enable = false;
        goggin-os.nixvim.keymaps = {
            core.enable = false;
            lsp.enable = false;
            telescope.enable = false;
            yazi.enable = false;
        };
        programs.git.enable = false;
        programs.nixvim = {
            opts.shiftwidth = 2;
            plugins.blink-cmp.settings.completion.documentation.auto_show = false;
            plugins.telescope.settings.defaults.path_display = [ "tail" ];
            diagnostic.settings.signs.text.__raw = "{ [vim.diagnostic.severity.ERROR] = 'E' }";
            keymaps = [
                {
                    mode = "n";
                    key = "<leader>ff";
                    action = "<cmd>Telescope find_files<cr>";
                }
            ];
        };
        home.packages = [ pkgs.hello ];
    };
    disabledPlugins = mkHome {
        programs.nixvim.plugins = {
            telescope.enable = false;
            yazi.enable = false;
            none-ls.enable = false;
            tmux-navigator.enable = false;
        };
    };
    c = customized.config;
    n = c.programs.nixvim;
    p = disabledPlugins.config.programs.nixvim;
    keys = mappings: map (mapping: mapping.key) mappings;
    tests = [
        (!c.programs.git.enable)
        (n.opts.shiftwidth == 2)
        (n.opts.tabstop == 4)
        (!n.plugins.blink-cmp.settings.completion.documentation.auto_show)
        (!n.plugins.blink-cmp.settings.completion.list.selection.preselect)
        (
            n.plugins.blink-cmp.settings.keymap."<Tab>" == [
                "select_next"
                "snippet_forward"
                "fallback"
            ]
        )
        (n.plugins.telescope.settings.defaults.path_display == [ "tail" ])
        (builtins.elem "node_modules/" n.plugins.telescope.settings.defaults.file_ignore_patterns)
        (!n.diagnostic.settings.virtual_text)
        (n.diagnostic.settings.signs.text.__raw == "{ [vim.diagnostic.severity.ERROR] = 'E' }")
        (keys n.keymaps == [ "<leader>ff" ])
        ((n.keymapsOnEvents.LspAttach or [ ]) == [ ])
        n.lsp.servers.pyright.enable
        n.lsp.servers.cssls.enable
        (n.lsp.servers.cssls.package.outPath == n.lsp.servers.eslint.package.outPath)
        (!(lib.any (package: package.outPath == pkgs.python3.outPath) c.home.packages))
        (lib.any (package: package.outPath == pkgs.hello.outPath) c.home.packages)
        n.plugins.yazi.enable
        (n.globals.loaded_netrwPlugin == 1)
        (!(p.globals ? loaded_netrwPlugin))
        (!(builtins.elem "<leader>ee" (keys p.keymaps)))
        (!(builtins.elem "<leader>ff" (keys p.keymaps)))
        (!(builtins.elem "<c-h>" (keys p.keymaps)))
        (!(builtins.elem "<c-\\>" (keys p.keymaps)))
        (builtins.elem "<c-s>" (keys p.keymaps))
    ];
    report = home: builtins.unsafeDiscardStringContext home.activationPackage.drvPath;
in
assert lib.assertMsg (lib.all (x: x) tests) "Native consumer overrides failed";
{
    customized = report customized;
    disabledPlugins = report disabledPlugins;
}
