{ ... }:
{
    programs.nixvim.plugins = {
        # Load VS Code-style snippets from friendly-snippets (:help luasnip).
        # Blink uses LuaSnip to expand accepted snippets and jump through their
        # placeholders, so existing snippet definitions remain available.
        friendly-snippets.enable = true;
        luasnip = {
            enable = true;
            fromVscode = [ { } ];
        };

        blink-cmp = {
            enable = true;

            # Blink registers native LSP capabilities automatically on Neovim
            # 0.11 and newer. Do not also enable Nixvim's legacy LSP hook.
            setupLspCapabilities = false;

            settings = {
                # Completion keys (:help blink-cmp-config-keymap).
                # Use only these four bindings. Enter accepts the selected item
                # or the first candidate, and otherwise inserts a normal newline.
                # Ctrl+Space opens completion. Tab and Shift+Tab first navigate
                # the menu, then snippet placeholders, then fall back normally.
                keymap = {
                    preset = "none";
                    "<CR>" = [
                        "select_and_accept"
                        "fallback"
                    ];
                    "<C-Space>" = [ "show" ];
                    "<Tab>" = [
                        "select_next"
                        "snippet_forward"
                        "fallback"
                    ];
                    "<S-Tab>" = [
                        "select_prev"
                        "snippet_backward"
                        "fallback"
                    ];
                };

                # Snippets (:help blink-cmp-config-snippets).
                # Accept snippets from the menu, or use Tab on an expandable
                # LuaSnip trigger when the menu is closed. The built-in LuaSnip
                # preset handles expansion and placeholder jumps without callbacks.
                snippets.preset = "luasnip";
                sources = {
                    default = [
                        "lsp"
                        "snippets"
                        "buffer"
                        "path"
                    ];
                    # Keep buffer suggestions alongside language-server results.
                    providers.lsp.fallbacks = [ ];
                };

                # Menu selection (:help blink-cmp-config-completion).
                # Wait for explicit navigation or acceptance before selecting or
                # inserting text. Show documentation when a candidate is chosen.
                completion = {
                    list.selection = {
                        preselect = false;
                        auto_insert = false;
                    };
                    documentation.auto_show = true;

                    # Use Blink's own kind icons and truncate labels at 50
                    # columns. Accepting a function does not insert extra brackets.
                    menu.draw.components.label = {
                        width.max = 50;
                        ellipsis = true;
                    };
                    accept.auto_brackets.enabled = false;
                };

                # Nix supplies the compiled matcher for this system. Do not
                # download executables or switch implementations at runtime.
                fuzzy = {
                    implementation = "rust";
                    prebuilt_binaries.download = false;
                };

                # Keep completion scoped to editing buffers rather than adding
                # another set of mappings to command-line or terminal mode.
                cmdline.enabled = false;
                term.enabled = false;
            };
        };
    };
}
