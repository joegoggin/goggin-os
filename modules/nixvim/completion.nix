{ ... }:
{
    programs.nixvim.plugins = {
        # Load VS Code-style snippets from friendly-snippets (:help luasnip).
        # LuaSnip also expands snippets returned by a language server.
        friendly-snippets.enable = true;
        luasnip = {
            enable = true;
            fromVscode = [ { } ];
        };

        # Add completion-kind icons and shorten long labels (:help lspkind).
        lspkind = {
            enable = true;
            settings = {
                maxwidth = 50;
                ellipsis_char = "...";
            };
        };

        cmp = {
            enable = true;
            autoEnableSources = true;
            settings = {
                # Match the existing popup behavior (:help cmp-config.completion).
                # Keep candidates unselected until navigation or Enter confirmation.
                completion.completeopt = "menu,menuone,preview,noselect";
                snippet.expand = ''
                    function(args) require("luasnip").lsp_expand(args.body) end
                '';

                # Completion keys (:help cmp-mapping).
                # Ctrl+B/F scroll documentation, Ctrl+O/Space opens completion,
                # Ctrl+E aborts, and Enter confirms (selecting a candidate if needed).
                # Tab prefers popup navigation, then snippet expansion/jumps, then
                # normal Tab behavior. Shift+Tab navigates backward or falls through.
                mapping.__raw = ''
                    cmp.mapping.preset.insert({
                      ["<C-b>"] = cmp.mapping.scroll_docs(-4),
                      ["<C-f>"] = cmp.mapping.scroll_docs(4),
                      ["<C-o>"] = cmp.mapping.complete(),
                      ["<C-e>"] = cmp.mapping.abort(),
                      ["<CR>"] = cmp.mapping.confirm({ select = true }),
                      ["<C-Space>"] = cmp.mapping(cmp.mapping.complete(), { "i", "c" }),
                      ["<Tab>"] = cmp.mapping(function(fallback)
                        local luasnip = require("luasnip")
                        if cmp.visible() then
                          cmp.select_next_item()
                        elseif luasnip.expandable() then
                          luasnip.expand()
                        elseif luasnip.expand_or_jumpable() then
                          luasnip.expand_or_jump()
                        else
                          fallback()
                        end
                      end, { "i", "s" }),
                      ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                          cmp.select_prev_item()
                        elseif require("luasnip").jumpable(-1) then
                          require("luasnip").jump(-1)
                        else
                          fallback()
                        end
                      end, { "i", "s" }),
                    })
                '';

                # Install each source through Nix; no runtime package manager is needed.
                # The order matches the standard sources in the current Lua config.
                sources = [
                    { name = "nvim_lsp"; }
                    { name = "luasnip"; }
                    { name = "buffer"; }
                    { name = "path"; }
                ];
            };
        };
    };
}
