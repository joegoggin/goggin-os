{ pkgs, ... }:
{
    # Shared compilers, interpreters, and build tools for development.
    # Versions follow the pinned Nixpkgs revision. Manage project-specific
    # libraries through dependency files or a project development shell.
    environment.systemPackages = with pkgs; [
        # Run JavaScript with Node, manage packages with npm, and compile
        # TypeScript with tsc.
        nodejs
        typescript

        # Python supplies the interpreter and standard library, including venv.
        python3

        # Run Lua programs and manage Lua packages with LuaRocks.
        lua
        luarocks

        # Compile Rust programs, manage projects with Cargo, and format code
        # with rustfmt.
        rustc
        cargo
        rustfmt
        # rustc invokes the system C linker when building native executables.
        gcc

        # Elixir includes Mix and IEx; Erlang supplies the underlying runtime.
        elixir
        erlang

        # Compile Sass and SCSS stylesheets to CSS.
        dart-sass
    ];

    # Make the matching Rust standard-library sources available to tools
    # that need to inspect or build against them.
    environment.variables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
}
