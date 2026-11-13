{ pkgs, ... }:
{
    # Enable the Docker engine and CLI for project-managed containers.
    # User access is configured in each machine's local personal settings.
    # PostgreSQL is run in containers, so no host database service is enabled.
    virtualisation.docker.enable = true;
    environment.systemPackages = [ pkgs.docker-compose ];
}
