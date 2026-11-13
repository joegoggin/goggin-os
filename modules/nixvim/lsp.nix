{ config, pkgs, ... }:
{
    programs.nixvim = {
        # Install upstream filetype, root, and command defaults (:help lspconfig).
        # Nixvim's native lsp options configure Neovim's vim.lsp.config API.
        plugins.lspconfig.enable = true;

        lsp.servers = {
            # Advertise completion and snippet support to every language server.
            # The corresponding nvim-cmp source is enabled in completion.nix.
            "*".config.capabilities.__raw = ''
                require("cmp_nvim_lsp").default_capabilities()
            '';

            # Lua and web development. Prisma is intentionally excluded.
            lua_ls.enable = true;
            ts_ls.enable = true;
            emmet_ls.enable = true;
            eslint.enable = true;
            somesass_ls = {
                enable = true;
                package = pkgs.callPackage ./packages/some-sass-language-server.nix { };
            };

            # Container configuration, shell scripts, and TOML files.
            dockerls.enable = true;
            docker_compose_language_service.enable = true;
            bashls.enable = true;
            taplo.enable = true;

            # Pyright supplies Python type analysis; Ruff supplies linting/formatting.
            pyright.enable = true;
            ruff.enable = true;
            elixirls.enable = true;

            # Analyze every Cargo feature, matching the existing Rust configuration.
            # The compiler, Cargo, rustfmt, and library sources are system packages.
            rust_analyzer = {
                enable = true;
                config.settings."rust-analyzer" = {
                    cargo.features = "all";
                    check.features = "all";
                };
            };

            # Delegate Nix formatting to nixfmt using the editor indentation width.
            nixd = {
                enable = true;
                config.settings.nixd.formatting.command = [
                    "nixfmt"
                    "--indent=${toString config.programs.nixvim.opts.shiftwidth}"
                ];
            };

            # SQL editor support does not install or start a PostgreSQL database.
            # Preserve the existing push-diagnostic exception for rollback migrations.
            postgres_lsp = {
                enable = true;
                config.handlers."textDocument/publishDiagnostics".__raw = ''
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

        # Show diagnostics in the gutter and floats rather than inline text.
        # Severity keys use Neovim's constants (:help vim.diagnostic.config()).
        diagnostic.settings = {
            virtual_text = false;
            signs.text.__raw = ''
                {
                  [vim.diagnostic.severity.ERROR] = " ",
                  [vim.diagnostic.severity.WARN] = " ",
                  [vim.diagnostic.severity.HINT] = "󰠠 ",
                  [vim.diagnostic.severity.INFO] = " ",
                }
            '';
        };

        # LSP actions (:help LspAttach and :help vim.lsp.buf).
        # Install these only in the buffer where a client attaches. Leader is
        # Space: for example, Space lr renames the symbol under the cursor.
        keymapsOnEvents.LspAttach = [
            {
                mode = "n";
                key = "<leader>lw";
                action.__raw = "vim.lsp.buf.references";
                options = {
                    desc = "Find LSP References Of Word Under Cursor";
                    remap = false;
                };
            }
            {
                mode = "n";
                key = "<leader>lr";
                action.__raw = "vim.lsp.buf.rename";
                options = {
                    desc = "Rename";
                    remap = false;
                };
            }
            {
                mode = "n";
                key = "<leader>la";
                action.__raw = "vim.lsp.buf.code_action";
                options = {
                    desc = "Run Code Action";
                    remap = false;
                };
            }
            {
                mode = "n";
                key = "gd";
                action.__raw = "vim.lsp.buf.definition";
                options = {
                    desc = "Go to Definition";
                    remap = false;
                };
            }
            {
                mode = "n";
                key = "gi";
                action.__raw = "vim.lsp.buf.implementation";
                options = {
                    desc = "Go to Implementation";
                    remap = false;
                };
            }
            {
                mode = "n";
                key = "gl";
                action.__raw = "vim.diagnostic.open_float";
                options = {
                    desc = "Show Diagnostics Info";
                    remap = false;
                };
            }
            {
                mode = "n";
                key = "K";
                action.__raw = "vim.lsp.buf.hover";
                options = {
                    desc = "Hover";
                    remap = false;
                };
            }
        ];
    };
}
