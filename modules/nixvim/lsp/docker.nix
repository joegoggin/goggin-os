{ lib, ... }:
{
    programs.nixvim.lsp.servers = {
        dockerls.enable = lib.mkDefault true;
        docker_compose_language_service.enable = lib.mkDefault true;
    };
}
