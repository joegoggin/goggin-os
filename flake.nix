{
  description = "GogginOS reusable configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { home-manager, ... }: {
    nixosModules.default = { ... }: {
      imports = [ home-manager.nixosModules.home-manager ./modules ];
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
    };

    homeManagerModules.default = import ./home;
  };
}
