{ config, lib, ... }:
let
    cfg = config.programs.nixvim.plugins.yazi;
    browse = key: action: desc: {
        mode = "n";
        inherit key action;
        options.desc = desc;
    };
in
{
    programs.nixvim = {
        plugins.yazi = {
            enable = lib.mkDefault true;
            settings = {
                open_for_directories = lib.mkDefault true;
            };
        };

        globals.loaded_netrwPlugin = lib.mkIf (cfg.enable && cfg.settings.open_for_directories) (
            lib.mkDefault 1
        );

        keymaps = lib.mkIf (cfg.enable && config.goggin-os.nixvim.keymaps.yazi.enable) [
            (browse "<leader>ee" "<cmd>Yazi cwd<cr>" "Browse project root")
            (browse "<leader>E" "<cmd>Yazi<cr>" "Open Yazi at the current file")
        ];
    };
}
