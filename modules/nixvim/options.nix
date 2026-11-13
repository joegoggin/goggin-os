{ ... }:
{
  programs.nixvim = {
    opts = {
      backup = false; # Do not retain a backup copy after a successful write.
      clipboard = "unnamedplus"; # Use the system clipboard for unnamed yank, delete, and paste operations.
      cmdheight = 2; # Reserve two screen lines for commands and messages.
      completeopt = [ "menuone" "noselect" ]; # Show completion even for one match; do not preselect a candidate.
      conceallevel = 0; # Show all text instead of hiding characters marked for concealment.
      fileencoding = "utf-8"; # Write files as UTF-8 unless overridden for a buffer.
      hlsearch = true; # Highlight matches for the current search pattern.
      ignorecase = true; # Ignore letter case in searches unless smartcase applies.
      mouse = "a"; # Enable mouse interaction in all modes.
      pumheight = 10; # Limit the completion popup to ten rows.
      showmode = false; # Hide mode messages such as -- INSERT -- in the command area.
      showtabline = 2; # Always display the tab page line, even with a single tab page.
      smartcase = true; # Make searches case-sensitive when the pattern contains uppercase letters.
      smartindent = true; # Use C-like indentation rules when starting a new line.
      splitbelow = true; # Open horizontal splits below the current window.
      splitright = true; # Open vertical splits to the right of the current window.
      swapfile = false; # Disable swap files used for crash recovery and concurrent-edit detection.
      termguicolors = true; # Use 24-bit RGB colors in supported terminals.
      timeoutlen = 1000; # Wait up to 1000 milliseconds for a mapped key sequence to finish.
      undofile = true; # Save undo history to disk so it survives editor restarts.
      updatetime = 300; # Use a 300-millisecond idle delay for CursorHold and swap-file updates.
      writebackup = false; # Do not create a temporary backup while writing a file.
      expandtab = true; # Insert spaces instead of tab characters for indentation.
      cursorline = true; # Highlight the screen line containing the cursor.
      number = true; # Display line numbers, including the absolute number on the cursor line.
      relativenumber = true; # Show other line numbers as their distance from the cursor line.
      numberwidth = 4; # Reserve at least four columns for line numbers.
      signcolumn = "yes"; # Always reserve a sign column to prevent text shifting when signs appear.
      wrap = true; # Visually wrap long lines at the window edge without changing file contents.
      textwidth = 80; # Use 80 columns for formatting and automatic wrapping allowed by formatoptions.
      breakindent = true; # Align visually wrapped continuation lines with the original indentation.
      scrolloff = 8; # Keep eight screen lines above and below the cursor when possible.
      sidescrolloff = 8; # Keep eight columns beside the cursor when scrolling horizontally.
      guifont = "monospace:h17"; # Request a 17-point monospace font in GUI clients that support this option.
      spell = true; # Highlight spelling mistakes in text eligible for spell checking.
      spelllang = "en_us"; # Use American English spelling rules.
      shiftwidth = 4; # Use four spaces for each indentation step.
      tabstop = 4; # Display literal tab characters at four-column tab stops.
    };

    extraConfigLua = ''
      vim.opt.shortmess:append("c") -- Suppress insert-mode completion messages such as match counts.
      vim.opt.whichwrap:append("<,>,[,],h,l") -- Let arrow keys and h/l cross line boundaries in their applicable modes.
      vim.opt.iskeyword:append("-") -- Treat hyphens as part of words for motions and keyword-based operations.
    '';
  };
}
