{ config, lib, ... }:
let
    theme = config.goggin-os.theme;
in
{
    # Gate inside Nixvim's module context to avoid evaluating its own option
    # while Home Manager is still collecting the Nixvim module definitions.
    programs.nixvim = { config, ... }: {
        config = lib.mkIf (theme.enable && config.enable) {
            opts.background = lib.mkDefault theme.polarity;
            colorschemes.base16 = {
                enable = lib.mkDefault true;
                colorscheme = lib.mapAttrs (_: lib.mkDefault) theme.colors;
            };
        };
    };
}
