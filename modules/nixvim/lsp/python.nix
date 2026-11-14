{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        # Pyright supplies Python type analysis; Ruff supplies linting/formatting.
        pyright.enable = lib.mkDefault true;
        ruff.enable = lib.mkDefault true;
    };
}
