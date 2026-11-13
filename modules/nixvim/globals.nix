{ ... }:
{
  programs.nixvim.globals = {
    mapleader = " "; # Use Space as the prefix for <Leader> mappings.
    maplocalleader = " "; # Use Space as the prefix for buffer-local <LocalLeader> mappings.
    skip_ts_context_commentstring_module = true; # Skip legacy nvim-treesitter module registration for context-commentstring.
    db_ui_execute_on_save = 0; # Do not automatically execute Dadbod UI SQL queries when saving them.
  };
}
