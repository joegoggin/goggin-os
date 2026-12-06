{ lib, ... }:
{
    programs.nixvim.lsp.servers.cssls.enable = lib.mkDefault true;
}
