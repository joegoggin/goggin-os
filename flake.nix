{
    description = "GogginOS portable Home Manager and NixOS configuration";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
        nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
        nixvim.url = "github:nix-community/nixvim/nixos-26.05";
        home-manager = {
            url = "github:nix-community/home-manager/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs =
        {
            self,
            nixpkgs,
            nixpkgs-unstable,
            home-manager,
            nixvim,
            ...
        }:
        let
            # These are evaluation/formatter targets. Builds run on the host platform.
            systems = [
                "aarch64-linux"
                "x86_64-linux"
                "aarch64-darwin"
                "x86_64-darwin"
            ];
            forAllSystems = nixpkgs.lib.genAttrs systems;
            formatterFor =
                pkgs:
                pkgs.writeShellApplication {
                    name = "format-nix";
                    runtimeInputs = [
                        pkgs.treefmt
                        pkgs.nixfmt
                    ];
                    text = ''
                        exec treefmt --walk filesystem --tree-root . --config-file ${./treefmt.toml} "$@"
                    '';
                };
            codexOverlay = final: _prev: {
                codex = nixpkgs-unstable.legacyPackages.${final.system}.codex;
            };
        in
        {
            overlays.codex = codexOverlay;

            nixosModules = {
                default = {
                    key = "goggin-os/nixos/default";
                    nixpkgs.overlays = [ self.overlays.codex ];
                    home-manager.useGlobalPkgs = true;
                    imports = [
                        self.nixosModules.hyprland
                        self.nixosModules.docker
                        ./modules/nixos.nix
                    ];
                };
                docker = ./modules/development/nixos.nix;
                hyprland = {
                    key = "goggin-os/nixos/hyprland";
                    imports = [
                        home-manager.nixosModules.home-manager
                        ./modules/hyprland/nixos.nix
                    ];
                };
            };

            homeManagerModules = {
                theme = ./modules/theme/home.nix;
                zsh = ./modules/zsh/home.nix;
                default = {
                    key = "goggin-os/home/default";
                    imports = [
                        self.homeManagerModules.hyprland
                        self.homeManagerModules.nixvim
                        self.homeManagerModules.yazi
                        self.homeManagerModules.development
                        self.homeManagerModules.zsh
                        ./modules/home.nix
                    ];
                };
                ghostty = ./modules/ghostty/home.nix;
                yazi = ./modules/yazi/home.nix;
                development = ./modules/development/home.nix;
                nixvim = {
                    key = "goggin-os/home/nixvim";
                    imports = [
                        nixvim.homeModules.nixvim
                        ./modules/nixvim/home.nix
                    ];
                };
                hyprland = ./modules/hyprland/home.nix;
            };

            formatter = forAllSystems (system: formatterFor nixpkgs.legacyPackages.${system});

            checks = forAllSystems (
                system:
                let
                    pkgs = nixpkgs.legacyPackages.${system};
                in
                (nixpkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
                    cursor-assets = import ./tests/cursor-assets.nix { inherit pkgs; };
                    nixos = pkgs.writeText "nixos-feature-check" (
                        builtins.toJSON (
                            import ./tests/nixos.nix {
                                inherit nixpkgs pkgs;
                                modules = self.nixosModules;
                                homeModules = self.homeManagerModules;
                            }
                        )
                    );
                })
                // {
                    home-manager = pkgs.writeText "home-manager-portability-check" (
                        builtins.toJSON (
                            import ./tests/home-manager.nix {
                                inherit home-manager pkgs;
                                module = self.homeManagerModules.default;
                            }
                        )
                    );

                    development = pkgs.writeText "development-consumer-check" (
                        builtins.toJSON (
                            import ./tests/development.nix {
                                inherit pkgs;
                                module = self.homeManagerModules.development;
                            }
                        )
                    );
                    consumer = pkgs.writeText "native-consumer-check" (
                        builtins.toJSON (
                            import ./tests/consumer.nix {
                                inherit home-manager pkgs;
                                module = self.homeManagerModules.default;
                            }
                        )
                    );
                    features = pkgs.writeText "feature-export-check" (
                        builtins.toJSON (
                            import ./tests/features.nix {
                                inherit home-manager pkgs;
                                modules = self.homeManagerModules;
                            }
                        )
                    );

                    cursor = pkgs.writeText "shared-cursor-check" (
                        builtins.toJSON (
                            import ./tests/cursor.nix {
                                inherit home-manager pkgs;
                                modules = self.homeManagerModules;
                            }
                        )
                    );

                    theme = pkgs.writeText "shared-theme-check" (
                        builtins.toJSON (
                            import ./tests/theme.nix {
                                inherit home-manager pkgs;
                                modules = self.homeManagerModules;
                            }
                        )
                    );

                    zsh =
                        let
                            result = import ./tests/zsh.nix {
                                inherit home-manager pkgs;
                                modules = self.homeManagerModules;
                            };
                        in
                        pkgs.runCommand "zsh-consumer-check"
                            {
                                evaluations = builtins.toJSON result.evaluations;
                                syntaxCheck = result.syntaxCheck;
                            }
                            ''
                                test -e "$syntaxCheck"
                                printf '%s\n' "$evaluations" > "$out"
                            '';

                    yazi-workflows = import ./tests/yazi.nix { inherit pkgs; };

                    formatting =
                        pkgs.runCommand "nix-formatting-check"
                            {
                                nativeBuildInputs = [ (formatterFor pkgs) ];
                                src = nixpkgs.lib.fileset.toSource {
                                    root = ./.;
                                    fileset = nixpkgs.lib.fileset.fileFilter (
                                        file: file.hasExt "nix" || file.name == "treefmt.toml"
                                    ) ./.;
                                };
                            }
                            ''
                                # Work on a writable copy; checks never format the checkout.
                                cp -r "$src" source
                                chmod -R u+w source
                                cd source
                                export XDG_CACHE_HOME="$TMPDIR/cache"
                                format-nix --fail-on-change --no-cache
                                touch "$out"
                            '';
                }
            );
        };
}
