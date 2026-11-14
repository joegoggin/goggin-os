{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        lua_ls.enable = lib.mkDefault true;
    };
}
