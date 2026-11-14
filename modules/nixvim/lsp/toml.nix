{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        taplo.enable = lib.mkDefault true;
    };
}
