{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        elixirls.enable = lib.mkDefault true;
    };
}
