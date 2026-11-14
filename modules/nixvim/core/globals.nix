{ lib, ... }:
{
    programs.nixvim.globals = {
        # Use Space as the prefix for <Leader> mappings (:help mapleader).
        #
        # Expands <Leader> to Space when mappings are defined. For example, a
        # <Leader>f mapping is triggered by Space followed by f. Set the leader
        # before defining mappings that use it.
        mapleader = lib.mkDefault " ";

        # Use Space as the prefix for buffer-local <LocalLeader> mappings
        # (:help maplocalleader).
        #
        # Expands <LocalLeader> to Space when mappings are defined, commonly for
        # filetype-specific buffer mappings. It is separate from <Leader> even
        # though both use Space here.
        maplocalleader = lib.mkDefault " ";

        # Skip legacy nvim-treesitter module registration for
        # context-commentstring (Source:
        # nvim-ts-context-commentstring/plugin/ts_context_commentstring.lua).
        #
        # Prevents the plugin from registering its legacy context_commentstring
        # module with nvim-treesitter. It does not disable the whole plugin; its
        # normal setup remains separate.
        skip_ts_context_commentstring_module = lib.mkDefault true;

        # Do not automatically execute Dadbod UI SQL queries when saving them
        # (:help g:db_ui_execute_on_save).
        #
        # Disables the Dadbod UI behavior that executes a SQL query when its
        # buffer is saved. Queries can still be run explicitly through the plugin.
        # This global only matters when Dadbod UI is installed.
        db_ui_execute_on_save = lib.mkDefault 0;
    };
}
