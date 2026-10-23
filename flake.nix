{
  description = "GogginOS reusable configuration";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { ... }: {
    nixosModules.default = import ./modules;
  };
}
