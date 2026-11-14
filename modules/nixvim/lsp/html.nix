{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        emmet_ls.enable = lib.mkDefault true;
    };
}
