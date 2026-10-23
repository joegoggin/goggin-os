# GogginOS

Shareable NixOS and Home Manager modules. System and desktop configuration are
applied together with `nixos-rebuild`. Hardware, accounts, regional preferences,
and machine workarounds stay in a separate local flake outside Git.

## Exports and layout

- `nixosModules.default` enables shared system configuration and Home Manager integration.
- `homeManagerModules.default` configures a locally selected user.
- `modules/system.nix` collects system modules through explicit imports.
- `modules/user.nix` collects user modules through explicit imports.
- Each feature owns a directory containing `system.nix`, `user.nix`, or both.
  System files use NixOS options; user files use Home Manager options.
- Git, GitHub CLI, Neovim, Foot, Fuzzel, and clipboard utilities have their own
  feature directories. Git remains available system-wide for bootstrapping.
  Neovim is the user editor; `modules/nano/system.nix` disables NixOS's default Nano installation.
- Nix features, Home Manager integration, and fonts have dedicated system modules.
- `flake.lock` pins dependencies; Home Manager follows the system Nixpkgs input.

Hyprland is co-located in `modules/hyprland/`:

| File | Responsibility |
| --- | --- |
| `system.nix` | System enablement, UWSM, XWayland |
| `user.nix` | Home Manager entrypoint and explicit feature imports |
| `appearance.nix` | Gaps, borders, background preferences |
| `layout.nix` | Window layout |
| `input.nix` | Shared input behavior |
| `monitors.nix` | Output configuration |
| `keymaps.nix` | Bindings, workspace generation, binding helpers |
| `startup.nix` | Startup actions |

Other applications get responsibility files such as `keymaps.nix` when they
acquire corresponding settings. The shared modules create no accounts or
Home Manager users. Personal and hardware settings stay in the local flake.

## Local integration

The local flake follows this repository's Nixpkgs input. Pass its inputs into
NixOS modules so a local account module can select the shared home configuration:

```nix
inputs = {
  goggin-os.url = "git+file:///ABSOLUTE/PATH/TO/goggin-os?ref=main";
  nixpkgs.follows = "goggin-os/nixpkgs";
};

outputs = inputs@{ nixpkgs, goggin-os, ... }: {
  nixosConfigurations.goggin-os = nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ goggin-os.nixosModules.default ./configuration.nix ];
  };
};
```

In a local NixOS account module, use a username of your choice:

```nix
{ inputs, ... }:
{
  users.users.alice.isNormalUser = true;
  home-manager.users.alice = {
    imports = [ inputs.goggin-os.homeManagerModules.default ];
    home.stateVersion = "26.05";
  };
}
```

The NixOS integration derives the username and home directory from the local
account. Keep account groups, passwords, regional settings, keyboard layout,
and Home Manager state version local. Existing Home Manager installations
should retain their original state version. Define Git identity locally with
`home-manager.users.<name>.programs.git.settings.user` if desired.

The old custom `goggin-os.hyprland.users` option has been replaced by standard
`home-manager.users`. The shared module no longer generates an `/etc` Hyprland
file or manages config links through tmpfiles; Home Manager owns the user files.

## Editing and applying shared changes

```sh
cd ~/goggin-os
nvim modules/hyprland/appearance.nix
git diff
git add .
git commit -m "Describe the configuration change"
nix flake update goggin-os --flake ~/local-config
sudo nixos-rebuild switch --flake /etc/nixos#goggin-os
```

The local input pins a committed revision on `main`; commit shared edits before
updating it. Local file edits can be rebuilt directly without a Git commit.
There is no separate `home-manager switch` step in this setup.

## Configuring the desktop in Nix

Hyprland's `settings.config` contains ordinary Nix attributes for appearance,
input, and behavior. `settings.monitor` describes the monitor. Keybindings use
Nix lists and helper functions; workspace bindings are generated with Nix.
Small inline Lua expressions supply dispatchers and the startup callback where
Hyprland's runtime API needs functions. No handwritten whole-file Lua config or
`extraConfig` block is used.

Personal keyboard settings and VM rendering changes override
`home-manager.users.<name>.wayland.windowManager.hyprland.settings.config`
locally. Keep those choices out of the shared module. For example, a local VM
can disable animations by setting that attribute's `animations.enabled` to false.

Foot, Fuzzel, Git, GitHub CLI, and Neovim settings go under their `programs.*`
Home Manager options. Put personal application settings in the local account's
Home Manager configuration. Clipboard tools use `home.packages`.

Home Manager uses the system Hyprland and portal packages and disables its own
Hyprland systemd integration; UWSM manages the graphical session. After changing
Hyprland settings, rebuild and run `hyprctl reload` from its graphical session.

GitHub's credential helper is configured declaratively. Authentication state
remains in the user's mutable GitHub CLI host file, outside Git and the Nix store.
Change GitHub CLI preferences with `programs.gh.settings` rather than modifying
its generated config file with `gh config set`.

## Updating dependencies

```sh
cd ~/goggin-os
nix flake update nixpkgs home-manager
git diff -- flake.lock
git add flake.lock
git commit -m "Update dependencies"
nix flake update goggin-os --flake ~/local-config
sudo nixos-rebuild build --flake /etc/nixos#goggin-os
sudo nixos-rebuild switch --flake /etc/nixos#goggin-os
```

## Migration, recovery, and backups

Back up existing application configs before Home Manager takes ownership.
Preserve custom preferences in local Nix settings. The migration backs up the old
manual Hyprland link and conflicting Git/GitHub files outside this repository.

Use `sudo nixos-rebuild switch --rollback` or select a previous boot generation
if activation breaks. Also restore the matching local files/lock or revert the
shared commit before rebuilding. Rollback does not revert Git or local files.
Back up both `~/goggin-os` and `~/local-config`. Local migration archives remain
under `~/goggin-os-backups/`.

References: [Home Manager manual](https://nix-community.github.io/home-manager/)
and [NixOS manual](https://nixos.org/manual/nixos/stable/).

## Adding application configuration

Keep each application under `modules/<application>/`. Use `system.nix` for
NixOS-level responsibilities and `user.nix` for Home Manager responsibilities.
Import responsibility files from the relevant entrypoint, then register that
entrypoint in `modules/system.nix` or `modules/user.nix`. Keep imports explicit.
The two public flake exports remain the supported integration points for local
configurations; internal file moves require no local option changes.
