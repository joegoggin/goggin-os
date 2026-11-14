{ lib, ... }:
{
    programs.nixvim = {
        opts = {
            # Do not retain a backup copy after a successful write (:help 'backup').
            #
            # Controls whether a backup remains after saving. With writebackup also
            # disabled, saving creates neither a retained backup nor a temporary
            # write backup.
            backup = lib.mkDefault false;

            # Use the system clipboard for unnamed yank, delete, and paste
            # operations (:help 'clipboard').
            #
            # Routes operations that normally use the unnamed register through the +
            # register. For example, yy copies a line to the system clipboard and p
            # pastes from it. Requires an available clipboard provider.
            clipboard = lib.mkDefault "unnamedplus";

            # Reserve two screen lines for commands and messages
            # (:help 'cmdheight').
            #
            # Allocates two rows at the bottom of the editor for the command line
            # and messages. This leaves more room for output before a hit-enter
            # prompt is needed.
            cmdheight = lib.mkDefault 2;

            # Show completion even for one match; do not preselect a candidate
            # (:help 'completeopt').
            #
            # menuone shows the completion menu even for a single candidate.
            # noselect leaves the candidates unselected until you choose one; it
            # does not itself configure a completion plugin.
            completeopt = lib.mkDefault [
                "menuone"
                "noselect"
            ];

            # Show all text instead of hiding characters marked for concealment
            # (:help 'conceallevel').
            #
            # Syntax rules can conceal markup, such as Markdown delimiters. A value
            # of zero displays the original characters instead of hiding or
            # replacing them.
            conceallevel = lib.mkDefault 0;

            # Write files as UTF-8 unless overridden for a buffer
            # (:help 'fileencoding').
            #
            # Sets the encoding used when writing a buffer. Reading an existing file
            # may select another encoding through fileencodings; this setting does
            # not force every file read to use UTF-8.
            fileencoding = lib.mkDefault "utf-8";

            # Highlight matches for the current search pattern (:help 'hlsearch').
            #
            # Keeps matches highlighted after a search. Use :nohlsearch to clear the
            # current highlighting without disabling this option for future
            # searches.
            hlsearch = lib.mkDefault true;

            # Ignore letter case in searches unless smartcase applies
            # (:help 'ignorecase').
            #
            # Lowercase search patterns match either case. With smartcase enabled
            # below, an uppercase letter in the pattern makes the search
            # case-sensitive. Example: /hello matches both hello and Hello.
            ignorecase = lib.mkDefault true;

            # Enable mouse interaction in all modes (:help 'mouse').
            #
            # Allows actions such as clicking to move the cursor, selecting text,
            # and resizing splits. The value a enables mouse support across editor
            # modes.
            mouse = lib.mkDefault "a";

            # Limit the completion popup to ten rows (:help 'pumheight').
            #
            # Shows at most ten candidate rows in the completion popup. Longer
            # result lists can still be navigated; they scroll within the popup.
            pumheight = lib.mkDefault 10;

            # Hide mode messages such as -- INSERT -- in the command area
            # (:help 'showmode').
            #
            # Suppresses the built-in mode label in the command area. A statusline
            # plugin can still display the current mode independently.
            showmode = lib.mkDefault false;

            # Always display the tab page line, even with a single tab page
            # (:help 'showtabline').
            #
            # A value of two keeps the tab page line visible regardless of how many
            # tab pages are open. This is the tab page line, rather than a list of
            # all open buffers.
            showtabline = lib.mkDefault 2;

            # Make searches case-sensitive when the pattern contains uppercase
            # letters (:help 'smartcase').
            #
            # With ignorecase enabled, lowercase patterns ignore case, while
            # patterns containing uppercase letters require matching case. Example:
            # /hello matches Hello; /Hello only matches Hello.
            smartcase = lib.mkDefault true;

            # Use C-like indentation rules when starting a new line
            # (:help 'smartindent').
            #
            # Adds simple C-like indentation when creating a new line, such as after
            # an opening brace. Filetype indentation rules or indentexpr may take
            # precedence.
            smartindent = lib.mkDefault true;

            # Open horizontal splits below the current window (:help 'splitbelow').
            #
            # Makes :split place the new window below the current one. Explicit
            # direction modifiers such as :aboveleft can override this default.
            splitbelow = lib.mkDefault true;

            # Open vertical splits to the right of the current window
            # (:help 'splitright').
            #
            # Makes :vsplit place the new window to the right of the current one.
            # Explicit direction modifiers such as :leftabove can override this
            # default.
            splitright = lib.mkDefault true;

            # Disable swap files used for crash recovery and concurrent-edit
            # detection (:help 'swapfile').
            #
            # Prevents buffers from using swap files for recovery and edit-conflict
            # detection. Persistent undo is controlled separately by undofile and
            # remains enabled.
            swapfile = lib.mkDefault false;

            # Use 24-bit RGB colors in supported terminals (:help 'termguicolors').
            #
            # Lets highlight groups use RGB foreground and background colors rather
            # than a limited terminal palette. The terminal must support true color
            # for these colors to display correctly.
            termguicolors = lib.mkDefault true;

            # Wait up to 1000 milliseconds for a mapped key sequence to finish
            # (:help 'timeoutlen').
            #
            # Allows one second to finish a mapping when its initial keys could also
            # match a shorter mapping. For example, Neovim may wait after Space
            # while deciding which leader mapping you intend.
            timeoutlen = lib.mkDefault 1000;

            # Save undo history to disk so it survives editor restarts
            # (:help 'undofile').
            #
            # Stores undo history in undodir when a file is written, allowing undo
            # after reopening the file. This preserves edit history; it does not
            # save an unsaved buffer automatically.
            undofile = lib.mkDefault true;

            # Use a 300-millisecond idle delay for CursorHold and swap-file updates
            # (:help 'updatetime').
            #
            # Sets the idle interval before CursorHold events and swap-file writes.
            # At 300 milliseconds, plugins using CursorHold can react sooner. Swap
            # writes are inactive here because swapfile is disabled.
            updatetime = lib.mkDefault 300;

            # Do not create a temporary backup while writing a file
            # (:help 'writebackup').
            #
            # Normally, a temporary backup protects the original during a write and
            # is removed afterward when backup is false. Disabling this option skips
            # that temporary copy as well.
            writebackup = lib.mkDefault false;

            # Insert spaces instead of tab characters for indentation
            # (:help 'expandtab').
            #
            # Uses spaces when inserting indentation through Tab and indentation
            # commands. Existing tab characters are not automatically converted;
            # :retab can convert them when wanted.
            expandtab = lib.mkDefault true;

            # Highlight the screen line containing the cursor (:help 'cursorline').
            #
            # Highlights the line containing the cursor so it is easier to track
            # while moving through a buffer. The colorscheme determines its
            # appearance.
            cursorline = lib.mkDefault true;

            # Display line numbers, including the absolute number on the cursor line
            # (:help 'number').
            #
            # Enables the line-number column. Combined with relativenumber, the
            # cursor line shows its absolute file line number while other lines show
            # relative distances.
            number = lib.mkDefault true;

            # Show other line numbers as their distance from the cursor line
            # (:help 'relativenumber').
            #
            # Displays each other line as its distance above or below the cursor.
            # Example: a line labeled 5 is five lines away, which helps choose
            # counts for commands such as 5j or 5k.
            relativenumber = lib.mkDefault true;

            # Reserve at least four columns for line numbers (:help 'numberwidth').
            #
            # Sets a minimum width of four columns, including the spacing after the
            # number. The column grows automatically if larger line numbers require
            # more room.
            numberwidth = lib.mkDefault 4;

            # Always reserve a sign column to prevent text shifting when signs
            # appear (:help 'signcolumn').
            #
            # Keeps a column available for signs such as diagnostics and Git change
            # markers. Reserving it even when empty prevents text from moving when
            # signs appear.
            signcolumn = lib.mkDefault "yes";

            # Visually wrap long lines at the window edge without changing file
            # contents (:help 'wrap').
            #
            # Displays a long buffer line on multiple screen lines when it exceeds
            # the window width. This is a display setting: it inserts no newline
            # characters into the file.
            wrap = lib.mkDefault true;

            # Use 80 columns for formatting and automatic wrapping allowed by
            # formatoptions (:help 'textwidth').
            #
            # Sets the target width used by formatting commands such as gq.
            # Automatic wrapping while typing also depends on formatoptions; this is
            # separate from visual wrapping at the window edge.
            textwidth = lib.mkDefault 80;

            # Align visually wrapped continuation lines with the original
            # indentation (:help 'breakindent').
            #
            # Indents the screen rows used to continue a visually wrapped line. This
            # makes wrapped text retain the indentation of its original buffer line
            # without adding spaces to the file.
            breakindent = lib.mkDefault true;

            # Keep eight screen lines above and below the cursor when possible
            # (:help 'scrolloff').
            #
            # Scrolls to maintain eight screen lines of context above and below the
            # cursor where possible. Near a file boundary or in a small window,
            # fewer lines may be available.
            scrolloff = lib.mkDefault 8;

            # Keep eight columns beside the cursor when scrolling horizontally
            # (:help 'sidescrolloff').
            #
            # Keeps horizontal context around the cursor when a line extends beyond
            # the visible area. It mainly matters when wrap is disabled, since
            # wrapped lines normally do not scroll horizontally.
            sidescrolloff = lib.mkDefault 8;

            # Request a 17-point monospace font in GUI clients that support this
            # option (:help 'guifont').
            #
            # Requests the monospace family at a height of 17 points in supporting
            # GUI clients. Terminal Neovim uses the terminal emulator font instead,
            # so this option does not change the terminal font.
            guifont = lib.mkDefault "monospace:h17";

            # Highlight spelling mistakes in text eligible for spell checking
            # (:help 'spell').
            #
            # Marks spelling mistakes without changing the text automatically. Use
            # ]s to move to the next issue and z= to view suggestions. Syntax rules
            # can restrict which regions are checked.
            spell = lib.mkDefault true;

            # Use American English spelling rules (:help 'spelllang').
            #
            # Selects the American English dictionary for spell checking. For
            # example, regional spelling differences are checked against en_us
            # rather than British English rules.
            spelllang = lib.mkDefault "en_us";

            # Use four spaces for each indentation step (:help 'shiftwidth').
            #
            # Sets the indentation width used by commands such as >> and << and by
            # indentation rules that honor this option. One indentation step adds or
            # removes four spaces.
            shiftwidth = lib.mkDefault 4;

            # Display literal tab characters at four-column tab stops
            # (:help 'tabstop').
            #
            # Sets the spacing between tab stops for literal tab characters already
            # in a buffer. It affects their displayed width; expandtab separately
            # controls whether new indentation uses spaces.
            tabstop = lib.mkDefault 4;

            # Suppress insert-mode completion status messages (:help 'shortmess').
            #
            # The c flag hides messages such as completion match counts. This full
            # value includes the current default flags plus c; future default
            # changes must be incorporated explicitly.
            shortmess = lib.mkDefault "ltToOCFc";

            # Allow selected movement keys to cross lines (:help 'whichwrap').
            #
            # Left/Right can cross lines in Normal and Visual modes (< and >), and
            # Insert and Replace modes ([ and ]). Normal/Visual h and l can also
            # cross lines. For example, l at the end of a line moves to the next.
            # The full value retains the default b and s flags for Backspace and
            # Space; future default changes must be incorporated explicitly.
            whichwrap = lib.mkDefault "b,s,<,>,[,],h,l";

            # Treat hyphens as keyword characters (:help 'iskeyword').
            #
            # Word motions and * searches treat foo-bar as one keyword. This full
            # value retains the current default letter, digit, and underscore
            # definitions and adds the hyphen. Future default changes must be
            # incorporated explicitly; filetype settings can still override it.
            iskeyword = lib.mkDefault "@,48-57,_,192-255,-";
        };
    };
}
