{ ... }:
{
  programs.nixvim.globals = {
    mapleader = " ";
    maplocalleader = " ";
    skip_ts_context_commentstring_module = true;
    db_ui_execute_on_save = 0;
  };
}
