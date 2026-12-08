# GogginOS

Reusable Home Manager configuration for Linux and macOS, with a NixOS adapter
for system services and desktop integration. Portable tools are managed per user.
Hardware, accounts, regional settings, and machine workarounds belong in the
consumer configuration, outside this repository.

## Install GogginOS on a fresh NixOS system

Start with a bootable NixOS installation on x86-64 or ARM64, a working
network connection, and a regular user account with sudo access. Keep the
public checkout and this machine’s configuration in separate Git repositories
under your home directory.

```text
~/.nix/
├── goggin-os/      # Public GogginOS checkout
└── nixos-config/   # Local NixOS configuration
```

These examples use `joe` as the username and `goggin-os` as the host output.

1. Enable flakes if they are not already enabled. On a fresh non-flake
   installation, use `sudoedit /etc/nixos/configuration.nix` to add this setting
   inside the existing module body, then run `sudo nixos-rebuild switch`.

   ```nix
   nix.settings.experimental-features = [ "nix-command" "flakes" ];
   ```

2. As your regular user, clone GogginOS and create the separate host repo.
   Copy the installer configuration so the original stays available in
   `/etc/nixos`. If your installation already uses a flake, also copy its
   `flake.nix`, `flake.lock` if present, and any additional local modules,
   preserving their relative paths.

   ```sh
   mkdir -p "$HOME/.nix/nixos-config"
   nix-shell -p git --run 'git clone https://github.com/joegoggin/goggin-os.git "$HOME/.nix/goggin-os"'
   cd "$HOME/.nix/nixos-config"
   cp /etc/nixos/configuration.nix /etc/nixos/hardware-configuration.nix .
   nix-shell -p git --run 'git init -b main'
   printf '/result\n/result-*\n' > .gitignore
   ```

3. Create `~/.nix/nixos-config/flake.nix`. If you copied an existing flake,
   merge the GogginOS input and module into its host output and use that
   output name in the rebuild commands. Replace `/home/joe/.nix/goggin-os`
   with the absolute path to your checkout. The `path:` input includes
   uncommitted changes in that checkout.

   ```nix
   {
       inputs = {
           goggin-os.url = "path:/home/joe/.nix/goggin-os";
           nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
           goggin-os.inputs.nixpkgs.follows = "nixpkgs";
       };

       outputs = inputs@{ nixpkgs, goggin-os, ... }: {
           nixosConfigurations.goggin-os = nixpkgs.lib.nixosSystem {
               specialArgs = { inherit inputs; };
               modules = [
                   goggin-os.nixosModules.default
                   ./configuration.nix
               ];
           };
       };
   }
   ```

4. Edit `~/.nix/nixos-config/configuration.nix`. Add `inputs` to the
   existing module arguments, for example `{ config, pkgs, inputs, ... }:`.
   Add the following inside the existing module body and replace `joe`
   with your installed username.

   ```nix
   home-manager.users.joe = {
       imports = [ inputs.goggin-os.homeManagerModules.default ];
       home.stateVersion = "26.05";
   };
   ```

   Keep the installer-generated hardware import, boot settings, user
   declaration, and `system.stateVersion`. For an existing Home Manager
   profile, keep its original `home.stateVersion` and add the GogginOS
   import to that profile. GogginOS enables Docker and Hyprland by default.
   For a terminal-only setup, add `goggin-os.hyprland.enable = false;` and
   `goggin-os.docker.enable = false;` to the NixOS module body.

5. Stage the host files so Nix can see them in the Git-backed flake.
   Build as your regular user and keep the generated lock file in the host
   repo. Activate after the build succeeds.

   ```sh
   cd "$HOME/.nix/nixos-config"
   nix-shell -p git --run 'git add .'
   nix flake lock
   nix-shell -p git --run 'git add flake.lock'
   nixos-rebuild build --flake "$HOME/.nix/nixos-config#goggin-os"
   sudo nixos-rebuild switch --flake "$HOME/.nix/nixos-config#goggin-os"
   ```

6. Sign out and back in as the configured user. Run `nvim --version` and
   `yazi --version` to verify the default Home Manager tools. If Hyprland
   is enabled, select its UWSM session from your graphical login screen,
   or run `uwsm start hyprland.desktop` from a local text console. NixOS
   activates the Home Manager profile during the rebuild.

If you need to restore the previous system generation, run
`sudo nixos-rebuild switch --rollback` or select the previous generation
in the boot menu. The original configuration files are available under
`/etc/nixos`.

## Module contexts and layout

The flake exports two entry points:

- `homeManagerModules.default`: Git, GitHub CLI, Neovim, Yazi, development tools, and an
  optional Linux desktop. It works with standalone Home Manager or NixOS.
- `nixosModules.default`: NixOS settings, Home Manager integration, Docker, and
  system Hyprland/UWSM support. Import this only into a NixOS configuration.

```text
modules/
  home.nix                  # Base user applications; flake composes features
  nixos.nix                 # Base NixOS settings; flake composes features
  development/
    home.nix                # Per-user tool switch and imports
    languages/
      default.nix           # Explicit language-module imports
      javascript-typescript.nix
      python.nix
      lua.nix
      rust.nix
      elixir.nix
      scss.nix
    nixos.nix               # System Docker switch
    docker.nix              # Docker service and Docker Compose
  hyprland/
    home.nix                # Optional Linux user desktop
    nixos.nix               # System compositor and UWSM integration
    appearance.nix          # Other desktop files split by responsibility
    input.nix
    keymaps.nix
    layout.nix
    monitors.nix
    startup.nix
  nixvim/
    home.nix                # Editor switch and explicit imports
    core/                   # Options, globals, and editor mappings
    plugins/                # Completion, formatting, Telescope, tmux navigation
    lsp/
      default.nix           # Language-module imports
      shared.nix            # Common LSP setup, diagnostics, and attachment keys
      *.nix                 # Language settings; CSS and SCSS use cssls
```

`home.nix` and `nixos.nix` are descriptive filenames, not special Nix syntax.
`default.nix` is special: importing `./lsp` loads `./lsp/default.nix`.
The directory names and four-space indentation are repository choices, not
requirements imposed by Nix.

## Feature switches

NixOS and Home Manager have separate module contexts. Set each switch in the
context that owns the feature. The Hyprland option exists in both contexts:

| Context | Option | Default | Controls |
| --- | --- | --- | --- |
| NixOS | `goggin-os.hyprland.enable` | `true` | System Hyprland, XWayland, UWSM, and Vivaldi |
| NixOS | `goggin-os.docker.enable` | `true` | Docker engine and Docker Compose |
| Home Manager | `goggin-os.hyprland.enable` | `false` standalone | Linux desktop, Ghostty, Fuzzel, clipboard tools, and UWSM |
| Home Manager | `goggin-os.development.enable` | `true` | OpenAI Codex CLI, language tools, and Rust source-path environment variable |
| Home Manager | `goggin-os.zsh.enable` | `true` | Zsh, completion, Git plugin, autosuggestions, and syntax highlighting |
| Home Manager | `goggin-os.zsh.prompt.enable` | `true` | Powerlevel10k prompt within the configured Zsh feature |
| Home Manager | `goggin-os.yazi.enable` | `true` | Yazi, plugins, dependencies, and Bash integration |
| Home Manager | `goggin-os.nixvim.enable` | `true` | Configured Neovim and generated editor files |

NixOS supplies a per-user desktop default that follows its system desktop
switch. Individual users can override it. The non-desktop defaults preserve the
existing profile; `mkEnableOption` normally defaults to `false`.

Development tools now use `home.packages` on every platform. They are available
to configured users rather than to every system account. `RUST_SRC_PATH` is
likewise a Home Manager session variable. The compiler uses `pkgs.stdenv.cc`,
which selects the native C toolchain for the platform. Docker remains a system
service on NixOS; other hosts manage their own engine, such as Docker Desktop.

## Standalone Home Manager on Linux or macOS

Install Nix on the host first and enable the `nix-command` and `flakes`
experimental features in its Nix configuration. In your own flake:

```nix
{
    inputs = {
        goggin-os.url = "git+file:///ABSOLUTE/PATH/TO/goggin-os?ref=main";
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        goggin-os.inputs.nixpkgs.follows = "nixpkgs";
        home-manager.url = "github:nix-community/home-manager";
        home-manager.inputs.nixpkgs.follows = "nixpkgs";
        goggin-os.inputs.home-manager.follows = "home-manager";
    };

    outputs = { goggin-os, nixpkgs, home-manager, ... }: {
        homeConfigurations."joe@laptop" = home-manager.lib.homeManagerConfiguration {
            pkgs = nixpkgs.legacyPackages.aarch64-linux;
            modules = [
                goggin-os.homeManagerModules.default
                {
                    home.username = "joe";
                    home.homeDirectory = "/home/joe";
                    home.stateVersion = "26.05";
                    targets.genericLinux.enable = true;
                }
            ];
        };
    };
}
```

Use the actual username, home directory, and platform. Supported evaluation
platforms are `aarch64-linux`, `x86_64-linux`, `aarch64-darwin`, and
`x86_64-darwin` at the current pins. On macOS, use `/Users/joe`, select the
Darwin platform, and omit `targets.genericLinux.enable`: that option is for
Linux distributions other than NixOS. Keep an existing Home Manager
installation's original `home.stateVersion`.

Nixvim's optional manual-docs package is enabled only when its pinned flake
publishes it for the platform. This avoids the missing docs output on Intel
macOS while retaining Neovim and its configured plugins.

Build and activate from the consumer flake directory:

```sh
nix build '.#homeConfigurations."joe@laptop".activationPackage'
./result/activate
```

Home Manager manages an existing account; it does not create a user or install
an operating system. On standalone installations, source the generated
`hm-session-vars.sh` from the login environment if the shell is not managed by
Home Manager. Its usual location is
`~/.nix-profile/etc/profile.d/hm-session-vars.sh`. Start a new login session after
changing session variables. Personal Git identity belongs in the consumer's
`programs.git.settings.user`.

### Locking the Hyprland session

On NixOS, press **Super+L** to lock. The session also locks after 15 minutes
of inactivity and before suspend. Unlock with your login password.
Set `goggin-os.hyprland.lock.idleTimeoutSeconds` in Home Manager to adjust
the idle timeout, or set `goggin-os.hyprland.lock.enable = false` to opt out.

Standalone Home Manager users can set `goggin-os.hyprland.lock.enable = true`
after configuring the host's `hyprlock` PAM service for password authentication.

### Optional desktop on standalone Linux

Set `goggin-os.hyprland.enable = true` in the Home Manager configuration. It
installs Hyprland, its portal package, Ghostty, Fuzzel, Wayland clipboard tools, and
UWSM. The shared bindings expect a UWSM-managed session; launch it with
`uwsm start hyprland.desktop`. Home Manager's separate Hyprland systemd
integration stays disabled because UWSM owns session lifetime.

Set `goggin-os.hyprland.monitors` to configure your outputs. List one to four
outputs from left to right. The order determines the monitor shortcuts and
`position` controls the display layout.

```nix
goggin-os.hyprland.monitors = [
    { output = "DP-1"; mode = "preferred"; position = "0x0"; scale = 1; }
    { output = "DP-2"; mode = "preferred"; position = "2560x0"; scale = 1; }
];
```

Each output gets five workspaces. Use Alt+1 through Alt+5 to select a workspace
on the focused monitor, or Alt+A and Alt+F to cycle. Add Shift to move the active
window and follow it. For two monitors, Alt+U and Alt+I focus them from left to
right. For three monitors, use U/I/O, and for four use Y/U/I/O. Add Shift to send
the window to another monitor while keeping focus on the source. An empty
monitor list uses automatic single-monitor setup.

The host distribution must supply a working graphical login/session setup,
GPU drivers, logind/seat access, D-Bus, a systemd user session, and the required
portal/policy integration. Home Manager installs user packages and configuration;
it cannot configure these host services. Non-NixOS graphics may also require
host-specific NixGL configuration. These host choices stay in the consumer.
Enabling this desktop on macOS produces a clear assertion failure.

## NixOS integration

The consumer selects Nixpkgs. GogginOS uses that package set for application
defaults, including its Home Manager and Nixvim integrations.

```nix
inputs = {
    goggin-os.url = "path:/home/joe/.nix/goggin-os";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    goggin-os.inputs.nixpkgs.follows = "nixpkgs";
};

outputs = inputs@{ nixpkgs, goggin-os, ... }: {
    nixosConfigurations.goggin-os = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [ goggin-os.nixosModules.default ./configuration.nix ];
    };
};
```

In the local NixOS configuration:

```nix
{ inputs, ... }:
{
    users.users.joe.isNormalUser = true;
    home-manager.users.joe = {
        imports = [ inputs.goggin-os.homeManagerModules.default ];
        home.stateVersion = "26.05";
    };
}
```

NixOS derives the user's Home Manager account details and supplies the
compositor/portal packages. UWSM manages the session. Keep passwords, groups,
keyboard layout, VM rendering workarounds, and hardware settings local. Docker
access groups are likewise a local account choice. There is no separate
`home-manager switch` step when using this NixOS integration.

For a NixOS machine without this desktop or Docker:

```nix
goggin-os.hyprland.enable = false;
goggin-os.docker.enable = false;
```

The user desktop follows that system default. Per-user development tools and
Neovim remain independently configurable:

```nix
home-manager.users.joe.goggin-os = {
    development.enable = false;
    nixvim.enable = false;
};
```

### Migrating an existing host

Give the host its own Nixpkgs input and make GogginOS follow it as shown above.
If you previously imported the native Home Manager and Nixvim modules alongside
the GogginOS aggregates, remove those duplicate imports. The aggregates supply
both integrations and install their default packages, including development
tools and Codex. Remove duplicate package entries from your host configuration
and keep your existing state versions.

The editor uses Nixvim’s `cssls` for CSS, SCSS, and Less. It uses the same
`vscode-langservers-extracted` package as ESLint. Remove any old host-local
Some Sass import when switching to the shared default.

## Consumer customization

The aggregate exports preserve the current profile. Consumers can instead import
individual features, with dependencies included by the exported module:

| Context | Export | Includes |
| --- | --- | --- |
| Home Manager | `homeManagerModules.default` | Base apps and all user features |
| Home Manager | `homeManagerModules.zsh` | Independent Zsh configuration and palette-aware Powerlevel10k prompt |
| Home Manager | `homeManagerModules.theme` | Shared theme options, without enabling applications |
| Home Manager | `homeManagerModules.development` | Development options and language tools |
| Home Manager | `homeManagerModules.ghostty` | Independent Ghostty preferences; native enablement is opt-in |
| Home Manager | `homeManagerModules.yazi` | Yazi configuration and custom workflows |
| Home Manager | `homeManagerModules.nixvim` | Nixvim integration and editor configuration |
| Home Manager | `homeManagerModules.hyprland` | Optional Linux desktop configuration |
| NixOS | `nixosModules.default` | Base settings, Home Manager integration, Docker, and Hyprland |
| NixOS | `nixosModules.docker` | Docker feature and its options |
| NixOS | `nixosModules.hyprland` | System desktop plus Home Manager integration for its user defaults |

For example, a standalone consumer can use just the editor:

```nix
modules = [
    goggin-os.homeManagerModules.nixvim
    ./home.nix
];
```

This does not enable the shared development profile, Git, GitHub CLI, or desktop.
Importing a feature together with the aggregate is supported and does not duplicate
its contributions. Feature exports use stable module identities where wrappers
include external integrations. The NixOS desktop bridge only contributes user
settings when that user imports the matching Home Manager desktop feature.

### Language selection and packages

`goggin-os.development.languages.<name>.enable` defaults to `true`. A language
contributes tools only when both its switch and `goggin-os.development.enable`
are true. Explicit language enablement does not bypass the master switch.

| Language name | Default packages |
| --- | --- |
| `javascript-typescript` | Node.js and TypeScript |
| `python` | Python 3 |
| `lua` | Lua and LuaRocks |
| `rust` | rustc, Cargo, rustfmt, and the native C compiler |
| `elixir` | Elixir and Erlang |
| `scss` | Dart Sass |

Each language also exposes a typed `packages` list. An ordinary assignment
replaces that language's default list. Use native `home.packages` to add tools
without replacing any defaults:

```nix
{ pkgs, ... }:
{
    goggin-os.development.languages = {
        lua.enable = false;
        python.packages = [
            (pkgs.python3.withPackages (pythonPackages: [ pythonPackages.requests ]))
        ];
    };
    home.packages = [ pkgs.ripgrep ];
}
```

Replacing Rust's packages does not infer a new source tree. If using a custom
Rust toolchain, set `home.sessionVariables.RUST_SRC_PATH` to its matching sources.
The default source path is overridable with a normal assignment.

Development switches deliberately do not control editor servers. A consumer can
keep Python's LSP enabled while using a Python interpreter supplied by a project
shell, or disable it through `programs.nixvim.lsp.servers.pyright.enable`.

### Native application preferences

GogginOS sets `EDITOR` and `VISUAL` to `nvim` when Nixvim is enabled. To
choose another default editor, set `programs.nixvim.defaultEditor = false;`
in your Home Manager configuration and configure your preferred editor there.

Application preferences are leaf defaults, so consumers normally need no
`mkForce`. Native settings remain the application interface; no second generic
settings tree is required:

```nix
{
    programs.git.enable = false;
    programs.nixvim = {
        opts.shiftwidth = 2;
        plugins.blink-cmp.settings.completion.documentation.auto_show = false;
        plugins.telescope.settings.defaults.path_display = [ "tail" ];
    };
}
```

Overriding one setting preserves sibling defaults. Raw Lua objects are atomic
defaults, and can be replaced through the corresponding native raw-Lua option.
Scalar preferences and option lists are defaults; additive package and mapping
lists remain ordinary contributions. `mkBefore` and `mkAfter` affect ordering;
they do not preserve lower-priority defaults replaced by your definition. Use
`mkForce` deliberately when replacing an entire native list.

On NixOS, choose the Docker engine through `virtualisation.docker.package` and
Docker Compose through `goggin-os.docker.composePackage`. Both are typed package
options. Docker feature enablement remains `goggin-os.docker.enable`.

### Keybinding ownership and optional plugins

These switches default to `true`:

- `goggin-os.nixvim.keymaps.core.enable`: editor mappings, including tmux navigation.
- `goggin-os.nixvim.keymaps.lsp.enable`: mappings installed on LSP attachment.
- `goggin-os.nixvim.keymaps.telescope.enable`: the six Telescope mappings.

Disable a group before supplying replacements to avoid duplicate bindings:

```nix
{
    goggin-os.nixvim.keymaps.telescope.enable = false;
    programs.nixvim.keymaps = [
        {
            mode = "n";
            key = "<leader>ff";
            action = "<cmd>Telescope find_files<cr>";
            options.desc = "Find project files";
        }
    ];
}
```

These switches control mappings only. They do not disable the plugins or language
servers. Telescope mappings are omitted when Telescope itself is disabled; tmux
navigation mappings are likewise omitted when its plugin is disabled. The save
mapping uses native LSP formatting when none-ls is unavailable, and just saves
when no formatter is attached. Completion's own keys remain native Blink settings.

### Platform settings and integration requirements

Consumers can supply separate native modules for each machine. Use
`pkgs.stdenv.hostPlatform.isLinux` or `isDarwin` for OS-family defaults and keep
NixOS-only services in the NixOS module context. Machine/OS modules can use
ordinary assignments to override the shared profile defaults. Import order does
not determine scalar override precedence; use explicit priorities if adding
another layer of defaults. Selecting a Linux package set
does not distinguish NixOS from another Linux distribution; import the explicit
NixOS integration only on NixOS.

Some assignments encode integration requirements rather than preferences:

- The supplied Hyprland configuration uses `configType = "lua"`.
- UWSM owns session lifetime: NixOS uses `withUWSM = true`, and Home Manager's
  separate Hyprland systemd integration is disabled.
- Blink's legacy `setupLspCapabilities` hook stays disabled because the pinned
  Neovim/Blink integration registers capabilities natively.
- Blink matcher downloads stay disabled; Nix supplies the native matcher.

Changing these requires changing the associated integration too, rather than
simply overriding a preference. Optional Nixvim manual docs retain their existing
platform-capability default, including the fallback on Intel macOS.

## Nix patterns used here

- **Modules and imports:** `imports` composes modules through the module system.
  It is different from the Nix language's `import`, which evaluates a file as
  an expression. Imports are explicit so the dependency graph is easy to follow.
- **Module arguments:** `{ config, lib, pkgs, ... }:` is a function. The module
  system supplies evaluated settings, helper functions, and the selected package
  set. Modules needing no arguments are plain attribute sets.
- **Options versus config:** `options` declares the public interface and types;
  `config` assigns values. A module with only settings may omit the explicit
  `config` wrapper. When declaring options too, settings belong under `config`.
- **Feature switches:** `lib.mkEnableOption` declares a documented boolean option.
  `lib.mkIf` conditionally contributes settings while allowing the module system
  to resolve its fixed point. Imports remain unconditional.
- **Merging and priorities:** list definitions normally concatenate; conflicting
  ordinary scalar definitions fail. `lib.mkDefault` provides a fallback that an
  ordinary consumer definition can override. Do not use `mkForce` to conceal an
  accidental conflict.
- **Local names:** `let ... in` binds names inside one expression. `inherit name`
  is shorthand for `name = name`; `inherit (pkgs) lib` selects a named attribute.
  `with pkgs; [ ... ]` keeps package lists readable without hiding option names.
- **Dependency pins:** the host lock selects the package set. Home Manager and
  Nixvim follow that same Nixpkgs input.

## Formatting and validation

Formatting uses the pinned `nixfmt` through `treefmt`. Four-space indentation is
configured in `treefmt.toml`, matching the existing Neovim formatter preference.
The official formatter's standard default is two spaces; this is an intentional
local preference.

```sh
nix fmt
nix flake check
```

The checks cover formatting, language selection/package replacement, native
consumer overrides, feature isolation/deduplication, and standalone Home Manager
evaluation: defaults,
individual development/editor switches, all features disabled, Linux desktop
opt-in, and rejection of desktop enablement on macOS. Checks evaluate activation
derivations; they do not activate a home or launch a graphical session.
`nix flake check` builds checks for the current platform. For another platform,
evaluate its check rather than attempting to execute foreign binaries:

```sh
nix eval --raw .#checks.aarch64-darwin.home-manager.drvPath
```

Git flakes include tracked files, including staged additions, but omit untracked
files. Before adding new files to Git, use `path:` to include the whole working
tree during validation:

```sh
nix flake check path:.
nix run path:.#formatter.aarch64-linux -- --fail-on-change --no-cache
```

Select the actual host architecture for the formatter. `--fail-on-change` formats
files and returns failure if changes were needed; use `nix flake check` when the
checkout must remain untouched, since its formatting check runs on a copy.

A module-only flake passing checks does not prove a consumer system builds.
Validate the local NixOS integration without updating its lock or switching:

```sh
nix build --no-link --no-write-lock-file \
    "$HOME/.nix/nixos-config#nixosConfigurations.goggin-os.config.system.build.toplevel"
```

## Applying changes, updates, and recovery

Review changes in the shared checkout, refresh the local host flake’s
`goggin-os` input, then build and activate. Record the resulting lock file
changes in the host repo.

```sh
git -C "$HOME/.nix/goggin-os" diff
nix flake update goggin-os --flake "$HOME/.nix/nixos-config"
nixos-rebuild build --flake "$HOME/.nix/nixos-config#goggin-os"
sudo nixos-rebuild switch --flake "$HOME/.nix/nixos-config#goggin-os"
```

For standalone Home Manager, update `goggin-os` in its consumer flake, rebuild
its activation package, and activate it instead. Never automatically raise
`home.stateVersion` or `system.stateVersion` when updating dependencies.

Run `nix flake update nixpkgs` in the consumer flake to update its package set.
GogginOS supplies default Home Manager and Nixvim revisions. Consumers that
choose their own can define those inputs, make each follow their Nixpkgs, and
set `goggin-os.inputs.home-manager.follows = "home-manager";` or
`goggin-os.inputs.nixvim.follows = "nixvim";`.

Back up application configuration before Home Manager takes ownership. Keep
credentials, mutable authentication state, and machine-specific files outside
this repository and the Nix store. GitHub CLI authentication remains mutable;
configure its preferences declaratively through `programs.gh.settings`.

On NixOS, recover with `sudo nixos-rebuild switch --rollback` or a previous boot
generation. Restore the corresponding source/lock revisions too: switching a
system generation does not revert Git or local files. Back up both the reusable
repository and each consumer flake. Reload Hyprland from its running session
after applying desktop settings.

References: [NixOS module manual](https://nixos.org/manual/nixos/stable/#sec-writing-modules),
[Home Manager manual](https://nix-community.github.io/home-manager/), and
[nixfmt](https://github.com/NixOS/nixfmt).

## Yazi

Yazi is enabled by default and can be imported independently with
`homeManagerModules.yazi`. Disable it with `goggin-os.yazi.enable = false`
or the native `programs.yazi.enable = false`. Preferences use native
`programs.yazi.settings`, `keymap`, and `plugins` options. Scalar defaults can
be overridden normally; use `lib.mkForce` to replace contributed binding lists.

Launch with `y` in Bash to change the shell directory when quitting and support
tmux session handoff. The module enables Home Manager Bash initialization;
it also supplies `y` when Home Manager Zsh is enabled. It does not change the
login shell. Start a new shell after activation. Launching `yazi` directly
works for file management, but tmux attachment requires `y`.

Custom bindings:

- `s`: on a directory, select a matching tmux session or create one. A session
  handoff exits Yazi, then attaches outside tmux or switches clients inside it.
- `t`: toggle a regular filename between `[ ] - name` and `[x] - name`.
  Existing destination files are never overwritten.
- `T`: create a tab in the current directory.
- `g p` / `g t`: go to `~/Projects` / `~/Templates`.
- Input `u`: undo without the stock visual-mode lowercase action.

Hidden files are shown, mouse drag is disabled, and preview preloading is
suppressed. Other stock settings and bindings follow the pinned Yazi package,
including the default `[1, 4, 3]` layout. Git status and its setup are managed
through Home Manager; no `ya pkg` installation step is needed. Only the custom
tmux plugin remains Lua. The watched-file helper is packaged by Nix with an
absolute store path. Search/preview tools, tmux, Git, media metadata tools, and
Linux desktop opening support are supplied declaratively. Zoxide integration
is enabled so directory history can be used with Yazi's `Z` binding.

## Ghostty

The Linux Hyprland desktop enables Ghostty, launches it at login, and binds
`Alt+Enter` to open a terminal. `Alt+Space` opens Fuzzel, and `Alt+V` opens
Vivaldi. Standalone Home Manager users need Vivaldi on their `PATH` for the
browser shortcut. Ghostty is the shared desktop terminal.
Ghostty settings are generated through `programs.ghostty.settings` in
`modules/ghostty/home.nix`; no external config file is copied.

Ghostty uses the shared GogginOS theme, including all 16 terminal colors,
background, foreground, cursor, and selection. Other defaults are CaskaydiaCove
Nerd Font at 18 points, 80% background opacity, hidden GTK titlebar and window
decorations, and no close confirmation. The NixOS profile supplies the Nerd Font.
Standalone Home Manager desktop consumers must make that font available on their host.

Override native settings normally, for example
`programs.ghostty.settings.font-size = 16;`. Disable the application through
`programs.ghostty.enable = false` and supply your own desktop launch commands
when using another terminal. Hyprland supplies the default enablement;
profiles without that desktop leave Ghostty disabled unless explicitly enabled.
Home Manager supplies Ghostty's shell integration and Linux systemd/D-Bus integration.

Use Ghostty independently of Hyprland by importing
`homeManagerModules.ghostty` and setting `programs.ghostty.enable = true`.
The module owns terminal preferences; Hyprland owns its default enablement,
startup command, and shortcut. Importing both modules is safe and does not
duplicate settings or packages. The independent module adds no Hyprland options
or dependencies. Native package/platform requirements still apply; macOS
consumers managing an externally installed Ghostty can set
`programs.ghostty.package = null` to generate configuration only.

## Shared themes

Themes live in Home Manager, including when Home Manager runs inside NixOS.
The default is `everforest`: an adaptation of
[Everforest Dark Medium](https://github.com/sainnhe/everforest/blob/master/palette.md)
using the bundled `themes/everforest/wallpaper.png` image. Neovim uses Base16
highlighting rather than the original Everforest plugin. Ghostty, Neovim, Yazi,
Fuzzel, and Hyprland all read the resolved palette; font and opacity preferences
remain native application settings.

Each application feature imports the shared options automatically. Importing
`homeManagerModules.theme` alone declares the theme interface without enabling
applications. The desktop uses Hyprpaper under the UWSM graphical session to
cover every monitor with the wallpaper. Portable application imports do not
start wallpaper services, including on macOS.

Select a theme or override individual values in your Home Manager module:

```nix
{
    goggin-os.theme = {
        name = "everforest";
        colors.green = "#A7C080";
        wallpaper = ./my-wallpaper.png;
    };
}
```

The resolved `colors`, `polarity`, and `wallpaper` default to the selected theme.
A color override preserves all other palette entries. Set `wallpaper = null`
to leave the desktop background unmanaged. Set `goggin-os.theme.enable = false`
to remove all shared color and wallpaper contributions. Application enablement
is independent of theme enablement. Theme names and palettes are validated when
resolved; unknown names, missing palette colors, and malformed colors fail evaluation.

To create a theme, keep its colors and wallpaper in one consumer-owned file:

```nix
# themes/my-theme/default.nix
{
    polarity = "dark"; # "dark" or "light"; defaults to "dark"
    wallpaper = ./wallpaper.png; # optional; defaults to null
    colors = {
        background = "#202830";
        surface = "#29333D";
        selection = "#35424F";
        muted = "#718096";
        foregroundDim = "#A0AEC0";
        foreground = "#D8DEE9";
        foregroundLight = "#E5E9F0";
        foregroundBright = "#ECEFF4";
        red = "#BF616A";
        orange = "#D08770";
        yellow = "#EBCB8B";
        green = "#A3BE8C";
        cyan = "#8FBCBB";
        blue = "#81A1C1";
        purple = "#B48EAD";
        accent = "#AB7967";
    };
}
```

Register and select it from your Home Manager module:

```nix
{
    goggin-os.theme = {
        themes.my-theme = import ./themes/my-theme;
        name = "my-theme";
    };
}
```

New built-in themes follow the same structure under `themes/<name>/`, with an
explicit registry entry in `modules/theme/home.nix`. No application adapter needs
to change. Colors must include all 16 named colors in `#RRGGBB` format:

| Color | Shared role |
| --- | --- |
| `background` | Main background, terminal black |
| `surface` | Raised surfaces and inactive UI |
| `selection` | Selection background |
| `muted` | Muted text, comments, inactive borders, bright black |
| `foregroundDim` | Secondary foreground |
| `foreground` | Main foreground, cursor, terminal white |
| `foregroundLight` | Light foreground |
| `foregroundBright` | Brightest foreground, terminal bright white |
| `red` | Red, errors, deletions |
| `orange` | Orange, constants and archive files |
| `yellow` | Yellow, warnings, search matches |
| `green` | Green, success, active borders and controls |
| `cyan` | Cyan/aqua, paths and hints |
| `blue` | Blue, directories and information |
| `purple` | Purple, keywords and media |
| `primary` | Main theme accent, used for the Powerlevel10k directory block |
| `secondary` | Supporting theme accent |
| `accent` | Additional syntax accent |

Named palettes that omit `primary` or `secondary` inherit their own `green`
or `blue`, respectively. Everforest uses green as its primary and blue as its
secondary. Override either role through `goggin-os.theme.colors`.

The readable names are the public theme interface. Older `base00`–`base0F`
keys are no longer accepted in theme definitions or `goggin-os.theme.colors`.
For example, migrate `colors.base0B` to `colors.green`. Neovim's adapter translates
the named palette into its native Base16 schema; native editor options retain
their Base16 names.

Native application settings remain overridable with ordinary assignments, such
as `programs.ghostty.settings.background = "#202020"` or
`programs.nixvim.colorschemes.base16.colorscheme.base00 = "#202020"`.
To use a different Neovim colorscheme, disable
`programs.nixvim.colorschemes.base16.enable` before enabling the replacement.

Use a Nix path for wallpaper assets and include them in the consumer flake source.
They are copied into the Nix store, so builds never depend on another user's
Downloads directory. Commit new theme files and images before consuming a Git
flake; `path:.` includes untracked files during local validation. Rebuild and
activate through the usual Home Manager or NixOS workflow; restart applications
that do not reload their configuration automatically. There is no runtime theme
switcher.

### Palette-matched mouse cursors

The Linux Hyprland desktop generates a complete mouse cursor set from the resolved
palette. Custom themes automatically receive matching cursors, including when
individual palette colors are overridden.

```nix
{
    goggin-os.theme.cursor = {
        size = 24; # logical pixels; default
        # Optional independent color overrides:
        fill = "#2D353B";
        outline = "#D3C6AA";
        accent = "#A7C080";
    };
}
```

Set `goggin-os.theme.cursor.enable = false` to manage pointers yourself. Disabling
the shared theme or desktop also removes its cursor contributions. Portable
application imports and macOS do not install cursor assets. Native
`home.pointerCursor` settings remain overridable; for example, set its `package`,
`name`, and `size` to use a different cursor set, or set its `enable = false`.
GTK and X11 applications use the same pointer theme. Hyprland uses Xcursor
rather than requiring a second set of Hyprcursor assets.

GogginOS draws a macOS-inspired cursor set with a dark fill and a light outline.
Dark schemes use their background color for the fill and foreground for the
outline. Light schemes reverse those roles. Busy and progress cursors use the
scheme's green accent by default. The build uses the pinned Bibata manifest for
cursor sizes, aliases, and animation timing. Generated theme names hash the
artwork and palette so changes refresh cached cursors.
Activation updates running Hyprland sessions after the assets are linked; when
no session is running, the settings apply at the next login. Applications that
cache cursors may need to be reopened. The default arrow still changes to text,
hand, resize, or busy shapes where appropriate.

## Zsh and Powerlevel10k

The aggregate Home Manager module enables Zsh and a prompt adapted from Joe's
existing Powerlevel10k configuration. Use `homeManagerModules.zsh` independently
to configure only the shell, without the editor, desktop, or development profile.
The one-line prompt keeps the OS icon, shortened directory, and custom Git status
on the left; command status, duration, relevant environments, and a 12-hour clock
appear on the right. Transient and instant prompts remain enabled.

The prompt, autosuggestions, and syntax highlighting read the resolved GogginOS
palette. Changing themes or individual palette colors changes their colors.
Disabling shared theming retains the original numeric rainbow prompt colors.
Powerlevel10k, Gitstatus, Oh My Zsh, and the shell plugins come from pinned Nixpkgs;
shell startup does not download plugins or update them. Existing Nerd Font
preferences provide the prompt icons; other hosts must supply a compatible font.

```nix
{
    # Disable only Powerlevel10k to use your own prompt:
    goggin-os.zsh.prompt.enable = false;
    # Or disable all shared Zsh configuration:
    # goggin-os.zsh.enable = false;
}
```

Native `programs.zsh` settings remain the customization interface. For example,
set `autosuggestion.enable = false`, change `oh-my-zsh.plugins`, or add
`shellAliases`. Set `programs.zsh.enable = false` to disable Zsh natively. To
adjust individual prompt settings, append initialization after the shared setup:

```nix
{ lib, ... }:
{
    programs.zsh.initContent = lib.mkOrder 1100 ''
        typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M}'
        p10k reload
    '';
}
```

This example assumes the shared prompt is enabled. The managed prompt is at
`$XDG_CONFIG_HOME/goggin-os/zsh/p10k.zsh`; edit declarative settings rather than
running the Powerlevel10k configuration wizard against managed files. Instant
prompt caching loads before normal initialization, and syntax highlighting loads
after custom widgets. Keep initialization free of interactive questions and
unexpected output to avoid instant-prompt warnings.

The Git plugin, completion, autosuggestions, and syntax highlighting are enabled
by default. Existing Yazi and Zoxide Zsh integration is retained when those
features are enabled. No personal aliases, fzf setup, Mac-specific paths, SDK
configuration, or mutable version managers are imported.

The GogginOS NixOS aggregate defaults normal accounts to Zsh when their
integrated Home Manager profile enables the GogginOS Zsh feature and both
system and Home Manager Zsh support are enabled. The default takes precedence
over `users.defaultUserShell` and per-user `lib.mkDefault` values. To choose a
different shell for an account, use a direct assignment such as
`users.users.joe.shell = pkgs.bashInteractive;`.

Standalone Home Manager users on NixOS must enable system Zsh support with
`programs.zsh.enable = true` and set their account shell explicitly.
Other operating systems manage the account's
login shell separately. Existing terminal and SSH sessions keep their current
shell; open a new session after activation. Back up any existing shell files
before Home Manager takes ownership. Your Mac's original Zsh files are not
changed by configuring a different machine.
