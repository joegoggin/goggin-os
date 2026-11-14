{ config, lib, ... }:
{
    programs.nixvim = {
        # Install upstream filetype, root, and command defaults (:help lspconfig).
        # Nixvim's native lsp options configure Neovim's vim.lsp.config API.
        plugins.lspconfig.enable = lib.mkDefault true;

        # Blink registers shared completion capabilities automatically.
        # Server-specific configuration stays independent of the UI plugin.

        # Show diagnostics in the gutter and floats rather than inline text.
        # Severity keys use Neovim's constants (:help vim.diagnostic.config()).
        diagnostic.settings = {
            virtual_text = lib.mkDefault false;
            signs.text = lib.mkDefault {
                __raw = ''
                    {
                      [vim.diagnostic.severity.ERROR] = " ",
                      [vim.diagnostic.severity.WARN] = " ",
                      [vim.diagnostic.severity.HINT] = "󰠠 ",
                      [vim.diagnostic.severity.INFO] = " ",
                    }
                '';
            };
        };

        # LSP actions (:help LspAttach and :help vim.lsp.buf).
        # Install these only in the buffer where a client attaches. Leader is
        # Space: for example, Space lr renames the symbol under the cursor.
        keymapsOnEvents.LspAttach = lib.mkIf config.goggin-os.nixvim.keymaps.lsp.enable [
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
