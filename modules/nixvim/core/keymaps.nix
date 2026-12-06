{ config, lib, ... }:
{
    programs.nixvim.keymaps = lib.mkIf config.goggin-os.nixvim.keymaps.core.enable (
        lib.filter
            (
                mapping:
                config.programs.nixvim.plugins.tmux-navigator.enable
                || !(builtins.elem mapping.key [
                    "<c-h>"
                    "<c-j>"
                    "<c-k>"
                    "<c-l>"
                    "<c-\\>"
                ])
            )
            [
                # Save file
                # :help vim.lsp.buf.format() and :help :write
                #
                # Ctrl+S formats synchronously, then force-writes the file with :w!.
                # Prefer an available standalone formatter registered through none-ls;
                # otherwise use an attached language server. With no formatter, just save.
                # Saving leaves the current window and editor open.
                {
                    mode = "n";
                    key = "<c-s>";
                    action.__raw = ''
                        function()
                          local bufnr = vim.api.nvim_get_current_buf()
                          local clients = vim.lsp.get_clients({
                            bufnr = bufnr,
                            method = "textDocument/formatting",
                          })
                          local sources = {}
                          local has_sources, source_registry = pcall(require, "null-ls.sources")
                          local has_none_ls, none_ls = pcall(require, "null-ls")
                          if has_sources and has_none_ls then
                            sources = source_registry.get_available(
                              vim.bo[bufnr].filetype, none_ls.methods.FORMATTING
                            )
                          end
                          local prefer_none_ls = #sources > 0 and vim.iter(clients):any(function(client)
                            return client.name == "null-ls"
                          end)
                          if #clients > 0 then
                            vim.lsp.buf.format({
                              bufnr = bufnr,
                              async = false,
                              filter = function(client)
                                return not prefer_none_ls or client.name == "null-ls"
                              end,
                            })
                          end
                          vim.cmd("write!")
                        end
                    '';
                    options = {
                        desc = "Save File";
                        remap = false;
                    };
                }

                # Quit
                # :help :quit and :help :quitall
                #
                # Space q closes the current window; Space Q quits all windows. Neither
                # mapping saves changes or force-discards unsaved work.
                {
                    mode = "n";
                    key = "<leader>q";
                    action = "<cmd>q<cr>";
                    options = {
                        desc = "Quit";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>Q";
                    action = "<cmd>qa<cr>";
                    options = {
                        desc = "Quit All";
                        remap = false;
                    };
                }

                # Leave Insert or Visual mode
                # :help mapmode-i and :help mapmode-v
                #
                # Type jk to return to Normal mode. Because j begins a mapping, Neovim
                # waits up to timeoutlen for the k; this also means typing jk as ordinary
                # text triggers Escape.
                {
                    mode = "i";
                    key = "jk";
                    action = "<esc>";
                    options = {
                        desc = "Escape";
                        remap = false;
                    };
                }
                {
                    mode = "v";
                    key = "jk";
                    action = "<esc>";
                    options = {
                        desc = "Escape";
                        remap = false;
                    };
                }

                # Clear search highlighting
                # :help :nohlsearch
                #
                # Space h clears the currently highlighted search matches. The search
                # pattern and hlsearch setting remain available for later searches.
                {
                    mode = "n";
                    key = "<leader>h";
                    action = ":nohlsearch<CR>";
                    options = {
                        desc = "Stop Search";
                        remap = false;
                    };
                }

                # Split windows
                # :help :vsplit and :help :split
                #
                # Space wv opens a vertical split; Space wh opens a horizontal split.
                # The splitright and splitbelow options place new windows to the right
                # and below the current window, respectively.
                {
                    mode = "n";
                    key = "<leader>wv";
                    action = "<cmd>vsplit<cr>";
                    options = {
                        desc = "Vertical Split";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>wh";
                    action = "<cmd>split<cr>";
                    options = {
                        desc = "Horizontal Split";
                        remap = false;
                    };
                }

                # Close window
                # :help CTRL-W_c
                #
                # Space wc closes the current window without quitting other windows.
                # Neovim refuses to close the last window this way; use Space q to quit.
                {
                    mode = "n";
                    key = "<leader>wc";
                    action = "<c-w>c";
                    options = {
                        desc = "Close Window";
                        remap = false;
                    };
                }

                # Toggle wrapping
                # :help 'wrap'
                #
                # Space ww toggles visual wrapping in the current window only. Long
                # buffer lines can occupy multiple screen rows without inserting newlines
                # into the file or changing wrapping in other windows.
                {
                    mode = "n";
                    key = "<leader>ww";
                    action = "<cmd>setlocal wrap!<cr>";
                    options = {
                        desc = "Toggle Wrap";
                        remap = false;
                    };
                }

                # Resize windows
                # :help :resize
                #
                # The - and = keys decrease and increase width by five columns. The _ and
                # + keys decrease and increase height by five rows. These replace their
                # usual Normal-mode commands; available screen space and minimum window
                # sizes can limit how far a window can resize.
                {
                    mode = "n";
                    key = "-";
                    action = "<cmd>vertical resize -5<cr>";
                    options = {
                        desc = "Decrease Window Width";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "=";
                    action = "<cmd>vertical resize +5<cr>";
                    options = {
                        desc = "Increase Window Width";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "_";
                    action = "<cmd>resize -5<cr>";
                    options = {
                        desc = "Decrease Window Height";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "+";
                    action = "<cmd>resize +5<cr>";
                    options = {
                        desc = "Increase Window Height";
                        remap = false;
                    };
                }

                # Move between splits and tmux panes
                # :help tmux-navigator and :help window-move-cursor
                #
                # Ctrl+H/J/K/L moves left, down, up, or right through Neovim splits. When
                # Neovim runs inside tmux on the same machine, the plugin can continue
                # into neighboring tmux panes. Over SSH without remote tmux, movement
                # stays within Neovim; the outer tmux must forward these keys through SSH.
                # These replace built-in Normal-mode actions, including Ctrl+L redraw.
                {
                    mode = "n";
                    key = "<c-h>";
                    action = "<cmd>TmuxNavigateLeft<cr>";
                    options = {
                        desc = "Focus Split Left";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<c-j>";
                    action = "<cmd>TmuxNavigateDown<cr>";
                    options = {
                        desc = "Focus Split Below";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<c-k>";
                    action = "<cmd>TmuxNavigateUp<cr>";
                    options = {
                        desc = "Focus Split Above";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<c-l>";
                    action = "<cmd>TmuxNavigateRight<cr>";
                    options = {
                        desc = "Focus Split Right";
                        remap = false;
                    };
                }

                {
                    mode = "n";
                    key = "<c-\\>";
                    action = "<cmd>TmuxNavigatePrevious<cr>";
                    options = {
                        desc = "Focus Previous Split or Pane";
                        remap = false;
                    };
                }

                # Change text without replacing copied text
                # :help quote_ and :help text-objects
                #
                # The black-hole register ("_) discards text removed by these mappings,
                # preserving the unnamed register and system clipboard. For example, ci"
                # replaces text inside double quotes without losing an earlier yank. Only
                # the listed change commands are remapped.
                {
                    mode = "n";
                    key = "cc";
                    action = "\"_cc";
                    options = {
                        desc = "Change Line";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "cw";
                    action = "\"_cw";
                    options = {
                        desc = "Change Word";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "ci{";
                    action = "\"_ci{";
                    options = {
                        desc = "Change Inside {}";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "ci[";
                    action = "\"_ci[";
                    options = {
                        desc = "Change Inside []";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "ci<";
                    action = "\"_ci<";
                    options = {
                        desc = "Change Inside <>";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "ci(";
                    action = "\"_ci(";
                    options = {
                        desc = "Change Inside ()";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "ci\"";
                    action = "\"_ci\"";
                    options = {
                        desc = "Change Inside \"\"";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "ci`";
                    action = "\"_ci`";
                    options = {
                        desc = "Change Inside ``";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "ci'";
                    action = "\"_ci'";
                    options = {
                        desc = "Change Inside ''";
                        remap = false;
                    };
                }
                {
                    mode = "v";
                    key = "c";
                    action = "\"_c";
                    options = {
                        desc = "Change Selection";
                        remap = false;
                    };
                }

                # Delete text without replacing copied text
                # :help quote_ and :help deleting
                #
                # These Normal and Visual mappings send deleted text to the black-hole
                # register. For example, dd removes a line while keeping previously copied
                # text available for p. Other delete commands retain their built-in
                # register behavior.
                {
                    mode = "n";
                    key = "dd";
                    action = "\"_dd";
                    options = {
                        desc = "Delete Line";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "d$";
                    action = "\"_d$";
                    options = {
                        desc = "Delete Rest of Line";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "dw";
                    action = "\"_dw";
                    options = {
                        desc = "Delete Word";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "x";
                    action = "\"_x";
                    options = {
                        desc = "Delete Character";
                        remap = false;
                    };
                }
                {
                    mode = "v";
                    key = "d";
                    action = "\"_d";
                    options = {
                        desc = "Delete Selection";
                        remap = false;
                    };
                }

                # Copy, cut, and paste
                # :help clipboard and :help i_CTRL-R
                #
                # In Normal mode Ctrl+C copies a line, Ctrl+X cuts a line, and Ctrl+V
                # pastes after the cursor. Visual mode operates on the selection;
                # Insert-mode Ctrl+V inserts the + clipboard register. Unnamed operations
                # use the system clipboard through clipboard=unnamedplus. Actions are
                # nonrecursive, so cut commands use built-in deletion rather than the
                # black-hole mappings above.
                {
                    mode = "n";
                    key = "<c-c>";
                    action = "yy";
                    options = {
                        desc = "Copy";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<c-v>";
                    action = "p";
                    options = {
                        desc = "Paste";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<c-x>";
                    action = "yydd";
                    options = {
                        desc = "Cut";
                        remap = false;
                    };
                }
                {
                    mode = "v";
                    key = "<c-c>";
                    action = "y";
                    options = {
                        desc = "Copy";
                        remap = false;
                    };
                }
                {
                    mode = "v";
                    key = "<c-v>";
                    action = "p";
                    options = {
                        desc = "Paste";
                        remap = false;
                    };
                }
                {
                    mode = "v";
                    key = "<c-x>";
                    action = "ygvd";
                    options = {
                        desc = "Cut";
                        remap = false;
                    };
                }
                {
                    mode = "i";
                    key = "<c-v>";
                    action = "<c-r>+";
                    options = {
                        desc = "Paste";
                        remap = false;
                    };
                }

                # Select text
                # :help blockwise-visual and :help V
                #
                # Ctrl+A selects the entire buffer, replacing the built-in
                # increment-number command. Ctrl+Shift+V enters block selection because
                # Ctrl+V is assigned to paste. The terminal must transmit Ctrl+Shift+V
                # distinctly and not consume it as its own paste shortcut.
                {
                    mode = "n";
                    key = "<C-S-v>";
                    action = "<C-v>";
                    options = {
                        desc = "Visual Block";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<c-a>";
                    action = "ggVG";
                    options = {
                        desc = "Select All";
                        remap = false;
                    };
                }

                # Manage tab pages
                # :help tabpage and :help :tabmove
                #
                # Space tn opens a new tab page at the end; Space tc closes the current
                # tab and Space tC keeps only the current tab. Space th/tl moves the
                # current tab left/right. Space tm1 through tm9 moves it after the
                # numbered tab; Space t1 through t9 selects the numbered tab. Shift+H/L
                # selects the previous/next tab, replacing the built-in screen-relative
                # cursor motions.
                {
                    mode = "n";
                    key = "<leader>tn";
                    action = "<cmd>$tabnew<cr>";
                    options = {
                        desc = "New Tab";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tc";
                    action = "<cmd>tabclose<cr>";
                    options = {
                        desc = "Close Tab";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tC";
                    action = "<cmd>tabonly<cr>";
                    options = {
                        desc = "Close Other Tabs";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>th";
                    action = "<cmd>-tabmove<cr>";
                    options = {
                        desc = "Move Tab Left";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tl";
                    action = "<cmd>+tabmove<cr>";
                    options = {
                        desc = "Move Tab Right";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm1";
                    action = "<cmd>tabmove 1<cr>";
                    options = {
                        desc = "Move Tab To 1";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm2";
                    action = "<cmd>tabmove 2<cr>";
                    options = {
                        desc = "Move Tab To 2";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm3";
                    action = "<cmd>tabmove 3<cr>";
                    options = {
                        desc = "Move Tab To 3";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm4";
                    action = "<cmd>tabmove 4<cr>";
                    options = {
                        desc = "Move Tab To 4";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm5";
                    action = "<cmd>tabmove 5<cr>";
                    options = {
                        desc = "Move Tab To 5";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm6";
                    action = "<cmd>tabmove 6<cr>";
                    options = {
                        desc = "Move Tab To 6";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm7";
                    action = "<cmd>tabmove 7<cr>";
                    options = {
                        desc = "Move Tab To 7";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm8";
                    action = "<cmd>tabmove 8<cr>";
                    options = {
                        desc = "Move Tab To 8";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>tm9";
                    action = "<cmd>tabmove 9<cr>";
                    options = {
                        desc = "Move Tab To 9";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t1";
                    action = "<cmd>tabn 1<cr>";
                    options = {
                        desc = "Go To 1";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t2";
                    action = "<cmd>tabn 2<cr>";
                    options = {
                        desc = "Go To 2";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t3";
                    action = "<cmd>tabn 3<cr>";
                    options = {
                        desc = "Go To 3";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t4";
                    action = "<cmd>tabn 4<cr>";
                    options = {
                        desc = "Go To 4";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t5";
                    action = "<cmd>tabn 5<cr>";
                    options = {
                        desc = "Go To 5";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t6";
                    action = "<cmd>tabn 6<cr>";
                    options = {
                        desc = "Go To 6";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t7";
                    action = "<cmd>tabn 7<cr>";
                    options = {
                        desc = "Go To 7";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t8";
                    action = "<cmd>tabn 8<cr>";
                    options = {
                        desc = "Go To 8";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>t9";
                    action = "<cmd>tabn 9<cr>";
                    options = {
                        desc = "Go To 9";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<s-h>";
                    action = "<cmd>-tabnext<cr>";
                    options = {
                        desc = "Previous Tab";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<s-l>";
                    action = "<cmd>+tabnext<cr>";
                    options = {
                        desc = "Next Tab";
                        remap = false;
                    };
                }

                # Navigate and close buffers
                # :help buffers and :help :bdelete
                #
                # The { and } keys select the previous and next buffers, replacing
                # paragraph motions. Space c deletes the current buffer; Space C attempts
                # to delete all buffers. These actions do not force-discard unsaved
                # changes.
                {
                    mode = "n";
                    key = "{";
                    action = "<cmd>bprevious<cr>";
                    options = {
                        desc = "Previous Buffer";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "}";
                    action = "<cmd>bnext<cr>";
                    options = {
                        desc = "Next Buffer";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>c";
                    action = "<cmd>bd<cr>";
                    options = {
                        desc = "Close Buffer";
                        remap = false;
                    };
                }
                {
                    mode = "n";
                    key = "<leader>C";
                    action = "<cmd>bufdo bd<cr>";
                    options = {
                        desc = "Close All Buffers";
                        remap = false;
                    };
                }
            ]
    );
}
