{
    config,
    lib,
    pkgs,
    ...
}:
{
    imports = [
        ../theme/home.nix
        ./theme.nix
        ./core/options.nix
        ./core/globals.nix
        ./core/keymaps.nix
        ./plugins/tmux-navigator.nix
        ./plugins/telescope.nix
        ./plugins/lualine.nix
        ./plugins/bufferline.nix
        ./plugins/yazi.nix
        ./lsp
        ./plugins/completion.nix
        ./plugins/formatting.nix
    ];

    options.goggin-os.nixvim.enable = lib.mkEnableOption "the configured Neovim editor" // {
        default = true;
    };

    options.goggin-os.nixvim.keymaps = {
        core.enable = lib.mkEnableOption "the shared editor mappings" // {
            default = true;
        };
        lsp.enable = lib.mkEnableOption "the shared LSP attachment mappings" // {
            default = true;
        };
        yazi.enable = lib.mkEnableOption "the shared Yazi mappings" // {
            default = true;
        };
        telescope.enable = lib.mkEnableOption "the shared Telescope mappings" // {
            default = true;
        };
    };

    # The native enable option gates installation and generated user files.
    config.programs.nixvim = {
        enable = lib.mkDefault config.goggin-os.nixvim.enable;
        nixpkgs.useGlobalPackages = lib.mkDefault true;
        defaultEditor = lib.mkDefault true;
        plugins.markview.enable = lib.mkDefault true;
        plugins.treesitter = {
            enable = lib.mkDefault true;
            highlight.enable = lib.mkDefault true;
            grammarPackages = lib.mkDefault (
                with config.programs.nixvim.plugins.treesitter.package.builtGrammars;
                [
                    bash
                    css
                    dockerfile
                    elixir
                    html
                    javascript
                    json
                    lua
                    markdown
                    markdown_inline
                    nix
                    python
                    rust
                    scss
                    sql
                    toml
                    tsx
                    typescript
                    yaml
                ]
            );
            languageRegister.yaml = [ "yaml.docker-compose" ];
        };
        # The pinned Nixvim flake does not publish optional manual docs for
        # every platform. Test that capability instead of hard-coding a CPU.
        enableMan = lib.mkDefault (
            lib.hasAttrByPath [
                pkgs.stdenv.hostPlatform.system
                "man-docs"
            ] config.programs.nixvim.flake.packages
        );
    };
}
