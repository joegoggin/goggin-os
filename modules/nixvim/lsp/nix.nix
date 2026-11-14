{ lib, config, ... }:
{
    programs.nixvim.lsp.servers = {
        # Delegate Nix formatting to nixfmt using the editor indentation width.
        nixd = {
            enable = lib.mkDefault true;
            config.settings.nixd.formatting.command = lib.mkDefault [
                "nixfmt"
                "--indent=${toString config.programs.nixvim.opts.shiftwidth}"
            ];
        };
    };
}
