{ pkgs, ... }:
let
    # Prettierd uses this fallback only when the project has no Prettier config.
    # Keep it in the Nix store rather than depending on a mutable home file.
    prettierDefaults = pkgs.writeText "prettier-defaults.json" (
        builtins.toJSON {
            printWidth = 80;
            tabWidth = 4;
            semi = true;
            singleQuote = false;
        }
    );
in
{
    programs.nixvim = {
        # nixd invokes nixfmt; Bash tooling can use ShellCheck. eslint_d remains
        # available as in the original setup, without adding a new lint source.
        extraPackages = with pkgs; [
            nixfmt
            shellcheck
            eslint_d
        ];

        plugins.none-ls = {
            enable = true;
            sources.formatting = {
                # Prettier formatting (:help null-ls and :help 'formatexpr').
                # Project configuration takes precedence over these fallback settings.
                prettierd = {
                    enable = true;
                    settings = {
                        env.PRETTIERD_DEFAULT_CONFIG = "${prettierDefaults}";
                        filetypes = [
                            "javascript"
                            "typescript"
                            "javascriptreact"
                            "typescriptreact"
                            "scss"
                            "css"
                            "html"
                            "json"
                        ];
                    };
                };
                stylua.enable = true;
                shfmt.enable = true;
                leptosfmt = {
                    enable = true;
                    settings.args = [
                        "--stdin"
                        "--rustfmt"
                    ];
                };
            };
        };
    };
}
