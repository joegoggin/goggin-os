{ lib, ... }:
{

    programs.git.enable = lib.mkDefault true;
    programs.gh.enable = lib.mkDefault true;
}
