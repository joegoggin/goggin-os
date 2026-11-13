{ pkgs, ... }:
{
    # Enable the Docker engine and CLI for project-managed containers.
    # User access is configured in each machine's local personal settings.
    virtualisation.docker.enable = true;
    environment.systemPackages = [ pkgs.docker-compose ];
}
