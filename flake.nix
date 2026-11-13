{
    description = "GogginOS reusable configuration";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
        nixvim.url = "github:nix-community/nixvim/nixos-26.05";
        home-manager = {
            url = "github:nix-community/home-manager/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = { home-manager, nixvim, ... }: {
        nixosModules.default = { ... }: {
            imports = [
                home-manager.nixosModules.home-manager
                ./modules/system.nix
            ];
        };

        homeManagerModules.default = { ... }: {
            imports = [
                nixvim.homeModules.nixvim
                ./modules/user.nix
            ];
        };
    };
}
