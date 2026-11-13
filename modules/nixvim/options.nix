{ ... }:
{
  programs.nixvim = {
    opts = {
      backup = false;
      clipboard = "unnamedplus";
      cmdheight = 2;
      completeopt = [ "menuone" "noselect" ];
      conceallevel = 0;
      fileencoding = "utf-8";
      hlsearch = true;
      ignorecase = true;
      mouse = "a";
      pumheight = 10;
      showmode = false;
      showtabline = 2;
      smartcase = true;
      smartindent = true;
      splitbelow = true;
      splitright = true;
      swapfile = false;
      termguicolors = true;
      timeoutlen = 1000;
      undofile = true;
      updatetime = 300;
      writebackup = false;
      expandtab = true;
      cursorline = true;
      number = true;
      relativenumber = true;
      numberwidth = 4;
      signcolumn = "yes";
      wrap = true;
      textwidth = 80;
      breakindent = true;
      scrolloff = 8;
      sidescrolloff = 8;
      guifont = "monospace:h17";
      spell = true;
      spelllang = "en_us";
      shiftwidth = 4;
      tabstop = 4;
    };

    extraConfigLua = ''
      vim.opt.shortmess:append("c")
      vim.opt.whichwrap:append("<,>,[,],h,l")
      vim.opt.iskeyword:append("-")
    '';
  };
}
