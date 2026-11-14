{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        # Analyze every Cargo feature, matching the existing Rust configuration.
        # The compiler, Cargo, rustfmt, and library sources come from the development profile.
        rust_analyzer = {
            enable = lib.mkDefault true;
            config.settings."rust-analyzer" = {
                cargo.features = lib.mkDefault "all";
                check.features = lib.mkDefault "all";
            };
        };
    };
}
