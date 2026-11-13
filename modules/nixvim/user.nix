{ ... }:
{
    imports = [
        ./options.nix
        ./globals.nix
        ./keymaps.nix
        ./tmux-navigator.nix
        ./lsp.nix
        ./completion.nix
        ./formatting.nix
    ];

    programs.nixvim.enable = true;
}
