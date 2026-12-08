{ config, lib, ... }:
let
    theme = config.goggin-os.theme;
    inherit (theme) colors;
    activeBody = {
        bg = colors.background;
        fg = colors.foreground;
    };
    inactiveBody = activeBody // { bg = colors.surface; };
    mode = background: {
        a = {
            bg = background;
            fg = colors.background;
            gui = "bold";
        };
        b = activeBody;
        c = activeBody;
    };
    separators = {
        left = "";
        right = "";
    };
in
{
    programs.nixvim.plugins.lualine = {
        enable = lib.mkDefault true;
        settings = {
            options = {
                # Prefer this palette over base16's default lualine theme.
                theme = lib.mkIf theme.enable (lib.mkOverride 900 {
                    normal = mode colors.blue;
                    insert = mode colors.green;
                    visual = mode colors.purple;
                    command = mode colors.yellow;
                    replace = mode colors.red;
                    inactive = {
                        a = inactiveBody // { gui = "bold"; };
                        b = inactiveBody;
                        c = inactiveBody;
                    };
                });
                component_separators = lib.mkDefault separators;
                section_separators = lib.mkDefault separators;
                disabled_filetypes = lib.mkDefault [
                    "alpha"
                    "dashboard"
                    "NvimTree"
                    "Outline"
                ];
            };
            sections.lualine_x = lib.mkDefault [ "filetype" ];
        };
    };
}
