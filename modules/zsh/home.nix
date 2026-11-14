{ config, lib, ... }:
let
    cfg = config.goggin-os.zsh;
in
{
    imports = [
        ../theme/home.nix
        ./prompt.nix
    ];
    options.goggin-os.zsh = {
        enable = lib.mkEnableOption "the configured Zsh shell" // {
            default = true;
        };
        prompt.enable = lib.mkEnableOption "the shared Powerlevel10k prompt" // {
            default = true;
        };
    };
    config = lib.mkMerge [
        { programs.zsh.enable = lib.mkDefault cfg.enable; }
        (lib.mkIf (cfg.enable && config.programs.zsh.enable) {
            home.packages = [ config.programs.git.package ];
            programs.zsh = {
                enableCompletion = lib.mkDefault true;
                autosuggestion.enable = lib.mkDefault true;
                syntaxHighlighting.enable = lib.mkDefault true;
                oh-my-zsh = {
                    enable = lib.mkDefault true;
                    plugins = lib.mkDefault [ "git" ];
                    extraConfig = ''
                        zstyle ':omz:update' mode disabled
                        DISABLE_AUTO_UPDATE=true
                    '';
                };
            };
        })
    ];
}
