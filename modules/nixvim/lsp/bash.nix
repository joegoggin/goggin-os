{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        bashls.enable = lib.mkDefault true;
    };
}
