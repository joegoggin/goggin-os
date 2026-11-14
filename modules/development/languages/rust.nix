{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.development.languages.rust;
in
{
    options.goggin-os.development.languages.rust = {
        enable = lib.mkEnableOption "rust development tools" // {
            default = true;
        };
        packages = lib.mkOption {
            type = lib.types.listOf lib.types.package;
            default = with pkgs; [
                rustc
                cargo
                rustfmt
                # rustc invokes the system C linker when building native executables.
                stdenv.cc
            ];
            description = "Packages installed for rust when development and this language are enabled. Assign a list to replace this language's defaults; use home.packages for additions.";
        };
    };

    config = lib.mkIf (config.goggin-os.development.enable && cfg.enable) {
        # Compile Rust programs, manage projects with Cargo, and format code
        # with rustfmt.
        home.packages = cfg.packages;

        # Make the matching Rust standard-library sources available to tools
        # that need to inspect or build against them.
        home.sessionVariables.RUST_SRC_PATH = lib.mkDefault "${pkgs.rustPlatform.rustLibSrc}";
    };
}
