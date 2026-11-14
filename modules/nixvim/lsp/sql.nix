{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        # SQL editor support does not install or start a PostgreSQL database.
        # Preserve the existing push-diagnostic exception for rollback migrations.
        postgres_lsp = {
            enable = lib.mkDefault true;
            config.handlers."textDocument/publishDiagnostics" = lib.mkDefault {
                __raw = ''
                    function(err, result, ctx, config)
                      if result and result.uri and result.uri:match("%.down%.sql$") then
                        result.diagnostics = vim.tbl_filter(function(d)
                          local code = d.code or ""
                          return code ~= "banDropTable"
                            and code ~= "safety/banDropTable"
                            and code ~= "lint/safety/banDropTable"
                        end, result.diagnostics or {})
                      end
                      vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx, config)
                    end
                '';
            };
        };
    };
}
