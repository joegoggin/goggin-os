{
    config,
    lib,
    ...
}:
{
    config = lib.mkIf config.goggin-os.docker.enable {
        # Enable the Docker engine and CLI for project-managed containers.
        # User access is configured in each machine's local personal settings.
        virtualisation.docker.enable = lib.mkDefault true;
        environment.systemPackages = [ config.goggin-os.docker.composePackage ];
    };
}
