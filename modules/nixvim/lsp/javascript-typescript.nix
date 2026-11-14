{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        # JavaScript and TypeScript. Prisma is intentionally excluded.
        ts_ls.enable = lib.mkDefault true;
        eslint.enable = lib.mkDefault true;
    };
}
