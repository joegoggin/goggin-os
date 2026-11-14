{
    # Shared compilers, interpreters, and build tools for development.
    # Versions follow the pinned Nixpkgs revision. Manage project-specific
    # libraries through dependency files or a project development shell.
    imports = [
        ./javascript-typescript.nix
        ./python.nix
        ./lua.nix
        ./rust.nix
        ./elixir.nix
        ./scss.nix
    ];
}
