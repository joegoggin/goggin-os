{ lib, ... }:
{
    programs.nixvim.plugins.bufferline = {
        enable = lib.mkDefault true;
        settings.options = {
            mode = lib.mkDefault "tabs";
            always_show_bufferline = lib.mkDefault true;
            separator_style = lib.mkDefault "thin";
            indicator = {
                style = lib.mkDefault "icon";
                icon = lib.mkDefault "▎";
            };
            modified_icon = lib.mkDefault "●";
            show_buffer_icons = lib.mkDefault true;
            show_buffer_close_icons = lib.mkDefault false;
            show_close_icon = lib.mkDefault false;
            enforce_regular_tabs = lib.mkDefault true;
            tab_size.__raw = lib.mkDefault "math.min(50, math.max(20, math.floor(vim.o.columns * 0.6)))";
            name_formatter = lib.mkDefault ''
                function(buffer)
                    local directory = vim.fn.fnamemodify(buffer.path, ":h")
                    if directory == vim.fn.getcwd() then
                        return buffer.name
                    end
                    local parent = vim.fn.fnamemodify(directory, ":t")
                    if parent == "" or parent == "." then
                        return buffer.name
                    end
                    return parent .. "/" .. buffer.name
                end
            '';
        };
    };
}
