{ config, lib, ... }:
let
    theme = config.goggin-os.theme;
    # Base16 names belong to the editor's native API, not the shared palette.
    base16 = {
        base00 = theme.colors.background;
        base01 = theme.colors.surface;
        base02 = theme.colors.selection;
        base03 = theme.colors.muted;
        base04 = theme.colors.foregroundDim;
        base05 = theme.colors.foreground;
        base06 = theme.colors.foregroundLight;
        base07 = theme.colors.foregroundBright;
        base08 = theme.colors.red;
        base09 = theme.colors.orange;
        base0A = theme.colors.yellow;
        base0B = theme.colors.green;
        base0C = theme.colors.cyan;
        base0D = theme.colors.blue;
        base0E = theme.colors.purple;
        base0F = theme.colors.accent;
    };
in
{
    # Gate inside Nixvim's module context to avoid evaluating its own option
    # while Home Manager is still collecting the Nixvim module definitions.
    programs.nixvim = { config, ... }: {
        config = lib.mkIf (theme.enable && config.enable) {
            opts.background = lib.mkDefault theme.polarity;
            extraConfigLuaPost = ''
                local function clear_editor_background()
                    for _, name in ipairs({
                        "Normal", "NormalNC", "CursorLine", "LineNr", "CursorLineNr",
                        "SignColumn", "TabLine", "TabLineFill", "TabLineSel", "MatchParen",
                    }) do
                        local highlight = vim.api.nvim_get_hl(0, { name = name, link = false })
                        highlight.bg = "None"
                        highlight.ctermbg = "None"
                        vim.api.nvim_set_hl(0, name, highlight)
                    end
                end

                clear_editor_background()
                vim.api.nvim_create_autocmd("ColorScheme", {
                    group = vim.api.nvim_create_augroup("TransparentEditorBackground", { clear = true }),
                    callback = clear_editor_background,
                })
            '';
            colorschemes.base16 = {
                enable = lib.mkDefault true;
                colorscheme = lib.mapAttrs (_: lib.mkDefault) base16;
            };
        };
    };
}
