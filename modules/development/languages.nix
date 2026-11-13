{ pkgs, ... }:
{
  # Language runtimes belong to the system, independently of any editor.
  # Versions follow the pinned Nixpkgs revision; project libraries remain
  # managed by each project's dependency files or development shell.
  environment.systemPackages = with pkgs; [
    # Node provides JavaScript and npm; TypeScript provides tsc and tsserver.
    nodejs
    typescript

    # Python supplies the interpreter and standard library, including venv.
    python3

    # LuaRocks manages project Lua dependencies; Neovim keeps its own LuaJIT.
    lua
    luarocks

    # Cargo builds Rust projects; rustfmt is also used by leptosfmt.
    rustc
    cargo
    rustfmt
    # rustc invokes the system C linker when building native executables.
    gcc

    # Elixir includes Mix and IEx; Erlang supplies the underlying runtime.
    elixir
    erlang

    # The Sass compiler is separate from the Some Sass language server.
    dart-sass
  ];

  # rust-analyzer uses standard-library sources for navigation and analysis.
  # Match the sources to the system toolchain rather than downloading them.
  environment.variables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
}
