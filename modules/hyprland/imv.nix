{
    config,
    lib,
    pkgs,
    ...
}:
let
    imv = config.programs.imv;
    theme = config.goggin-os.theme;
    desktop = config.goggin-os.hyprland.enable && pkgs.stdenv.hostPlatform.isLinux;
    mimeTypes = [
        "image/png"
        "image/jpeg"
        "image/webp"
    ];
    color = role: lib.mkDefault (lib.removePrefix "#" theme.colors.${role});
in
{
    config = lib.mkIf desktop {
        programs.imv.enable = lib.mkDefault true;
        programs.imv.settings.options = lib.mkIf (imv.enable && theme.enable) {
            background = color "background";
            overlay_background_color = color "surface";
            overlay_text_color = color "foreground";
        };

        xdg = lib.mkIf (imv.enable && imv.package != null) {
            desktopEntries.goggin-os-imv = {
                name = "imv";
                exec = "${lib.getExe imv.package} %F";
                icon = "multimedia-photo-viewer";
                categories = [
                    "Graphics"
                    "Viewer"
                ];
                mimeType = mimeTypes;
            };
            mimeApps = {
                enable = lib.mkDefault true;
                defaultApplications = lib.genAttrs mimeTypes (_: lib.mkDefault [ "goggin-os-imv.desktop" ]);
            };
        };
    };
}
