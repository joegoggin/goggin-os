{ lib, pkgs, ... }:
{
    imports = [ ./docker.nix ];

    options.goggin-os.docker.composePackage = lib.mkPackageOption pkgs "docker-compose" { };

    # mkEnableOption normally defaults to false. Keep the existing NixOS
    # profile enabled by default so current consumers retain Docker support.
    options.goggin-os.docker.enable = lib.mkEnableOption "Docker and Docker Compose" // {
        default = true;
    };
}
