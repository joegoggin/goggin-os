{ lib, ... }:
{
    imports = [ ./languages ];

    options.goggin-os.development.enable = lib.mkEnableOption "per-user development tools" // {
        default = true;
    };
}
