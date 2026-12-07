# These small module evaluations test tool selection without constructing editors.
{ pkgs, module }:
let
    inherit (pkgs) lib;
    names = [
        "javascript-typescript"
        "python"
        "lua"
        "rust"
        "elixir"
        "scss"
    ];
    evaluate =
        extra:
        (lib.evalModules {
            specialArgs = { inherit pkgs; };
            modules = [
                module
                {
                    options.programs.codex = {
                        enable = lib.mkEnableOption "Codex";
                        settings = lib.mkOption {
                            type = (pkgs.formats.toml { }).type;
                            default = { };
                        };
                    };
                    options.home.packages = lib.mkOption {
                        type = lib.types.listOf lib.types.package;
                        default = [ ];
                    };
                    options.home.sessionVariables = lib.mkOption {
                        type = lib.types.attrsOf lib.types.str;
                        default = { };
                    };
                }
                extra
            ];
        }).config;
    paths = packages: lib.sort builtins.lessThan (map (p: p.outPath) packages);
    expected = with pkgs; {
        javascript-typescript = [
            nodejs
            typescript
        ];
        python = [ python3 ];
        lua = [
            lua
            luarocks
        ];
        rust = [
            rustc
            cargo
            rustfmt
            stdenv.cc
        ];
        elixir = [
            beamPackages.elixir
            beamPackages.erlang
        ];
        scss = [ dart-sass ];
    };
    only = name: {
        goggin-os.development.languages = lib.genAttrs names (n: {
            enable = n == name;
        });
    };
    selected = lib.genAttrs names (name: evaluate (only name));
    disabled = evaluate {
        goggin-os.development.enable = false;
        goggin-os.development.languages.rust.enable = true;
    };
    replaced = evaluate {
        imports = [ (only "python") ];
        goggin-os.development.languages.python.packages = [ pkgs.hello ];
        home.packages = [ pkgs.ripgrep ];
    };
    customSources = evaluate {
        imports = [ (only "rust") ];
        home.sessionVariables.RUST_SRC_PATH = "/custom/rust/library";
    };
    default = evaluate { };
    tests = [
        (
            paths default.home.packages
            == paths (lib.concatMap (name: expected.${name}) names)
        )
        (default.programs.codex.enable)
        (default.programs.codex.settings.tui.alternate_screen == "never")
        (!disabled.programs.codex.enable)
        (disabled.programs.codex.settings == { })
        (disabled.home.packages == [ ])
        (disabled.home.sessionVariables == { })
        (
            paths replaced.home.packages == paths [
                pkgs.hello
                pkgs.ripgrep
            ]
        )
        (customSources.home.sessionVariables.RUST_SRC_PATH == "/custom/rust/library")
    ]
    ++ map (
        name: paths selected.${name}.home.packages == paths expected.${name}
    ) names
    ++ map (name: (selected.${name}.home.sessionVariables ? RUST_SRC_PATH) == (name == "rust")) names;
in
assert lib.assertMsg (lib.all (x: x) tests) "Development consumer interface failed";
{
    selectedLanguages = names;
    masterSwitch = true;
    replacementAndAdditions = true;
    rustSourcesOverride = true;
}
