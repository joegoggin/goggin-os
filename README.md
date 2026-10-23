# GogginOS

Reusable NixOS configuration. This repository exports `nixosModules.default`,
which defines packages, Nix settings, and Hyprland.
It has no machine configurations or architecture selection.

## Layout

- `flake.nix` exports the shared module and selects the Nixpkgs release.
- `flake.lock` pins Nixpkgs. Commit it to keep package versions reproducible.
- `modules/common.nix` defines packages and Nix settings.
- `modules/hyprland.nix` defines desktop applications, preferences, and shortcuts.
- `modules/default.nix` combines the shared modules.

Hardware, disks, bootloader, hostnames, architecture, graphics workarounds,
login behavior, and SSH access settings live outside this repository.
Shared packages must be available on each platform where you use them.

## Edit and rebuild

The shared repository is `~/goggin-os`. Your machine's local flake is
`~/local-config`, with `/etc/nixos` pointing to it. The local flake consumes a
committed revision of this repository on branch `main`.

Inside NixOS:

```sh
cd ~/goggin-os
nvim modules/common.nix
git diff
git add .
git commit -m "Describe the configuration change"
nix flake update goggin-os --flake ~/local-config
sudo nixos-rebuild switch --flake /etc/nixos#goggin-os
```

Commit shared edits before updating the local input. Uncommitted edits are not
used by the local flake's pinned `main` input. Updating that input changes only
the local lock file; it does not update this repository's Nixpkgs pin.

For Hyprland changes, edit `modules/hyprland.nix`, follow the same workflow, then
run `hyprctl reload` in the graphical session. Its Lua configuration is generated
by NixOS; edit the module rather than the generated file.

## Update packages

```sh
cd ~/goggin-os
nix flake update nixpkgs
git diff -- flake.lock
git add flake.lock
git commit -m "Update Nixpkgs"
nix flake update goggin-os --flake ~/local-config
sudo nixos-rebuild build --flake /etc/nixos#goggin-os
sudo nixos-rebuild switch --flake /etc/nixos#goggin-os
```

## Use on another machine

Copy or clone this repository to `~/goggin-os`. Create a separate local flake
in `~/local-config`, using this repository as an input and following its Nixpkgs
input:

```nix
inputs = {
  goggin-os.url = "git+file:///ABSOLUTE/PATH/TO/goggin-os?ref=main";
  nixpkgs.follows = "goggin-os/nixpkgs";
};

outputs = { nixpkgs, goggin-os, ... }: {
  nixosConfigurations.goggin-os = nixpkgs.lib.nixosSystem {
    modules = [
      goggin-os.nixosModules.default
      ./configuration.nix
    ];
  };
};
```

Set the input URL to that machine's absolute checkout path. In the local
`configuration.nix`, import its own generated hardware configuration and define
its bootloader, networking, login, graphics, and installation state version.
The generated hardware file supplies `nixpkgs.hostPlatform`, so this shared
flake needs no architecture selection. Generate the local lock and build there.
Point `/etc/nixos` to the local configuration after validating the setup.

Use the same `goggin-os` output name on each machine. Machine settings remain
outside this repository. Only shared preferences travel with the Git checkout.

## Rollback and backups

```sh
sudo nixos-rebuild switch --rollback
```

This restores a system generation, not your Git files or local lock. Revert a
bad shared commit, update the local input, and rebuild before continuing.
You can also select an older system generation from the boot menu.

This is a local repository with fresh history containing only reusable files.
No remote is configured. Back up both this repository and the separate local
configuration. Migration backups, including the old repository and its history,
are outside this checkout under `~/goggin-os-backups/`.

References: [Nix flakes](https://nix.dev/concepts/flakes.html) and
[NixOS manual](https://nixos.org/manual/nixos/stable/).

## Personal settings and desktop users

Each adopter defines accounts, time zone, locale, and keyboard layout in their
local configuration, outside this repository. Creating a normal user is separate
from opting that user into the shared desktop configuration. For example, in a
local NixOS module:

```nix
{ lib, ... }:
{
  users.users.alice = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  goggin-os.hyprland.users = [ "alice" ];

  # Set time.timeZone and i18n.defaultLocale to your own preferences here.
  # Supply any personal Hyprland keyboard settings through a local extension:
  # environment.etc."nixos-hyprland.lua".text = lib.mkAfter '' ... '';
}
```

`goggin-os.hyprland.users` defaults to an empty list. It creates no accounts.
Each selected name must refer to an existing normal-user declaration. The module
uses that account's configured home directory and primary group, including custom
homes, to create `.config/hypr/` and manage `hyprland.lua` as a link to the shared
configuration. Opting in replaces an existing entry at that path; preserve any
custom config you want to keep before enabling it. Other accounts are untouched.

Keep account creation, passwords, access groups, time zone, locale, and keyboard
layout local. Desktop software, keybindings, and window preferences remain shared.
