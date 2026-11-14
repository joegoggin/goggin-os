{
    pkgs,
    fill,
    outline,
    accent,
}:
let
    palette = { inherit fill outline accent; };
    name = "GogginOS-${
        builtins.substring 0 12 (builtins.hashString "sha256" (builtins.toJSON palette))
    }";
in
pkgs.stdenvNoCC.mkDerivation {
    pname = "goggin-os-cursor";
    version = "1";
    src = pkgs.bibata-cursors.src;
    nativeBuildInputs = [
        pkgs.python3
        pkgs.librsvg
        pkgs.clickgen
    ];
    palette = builtins.toJSON palette;
    passAsFile = [ "palette" ];
    buildPhase = ''
        runHook preBuild
        python3 ${./render-cursors.py} svg/original bitmaps "$palettePath"
        ctgen configs/normal/x.build.toml -p x11 -d "$PWD/bitmaps" -n ${pkgs.lib.escapeShellArg name} -c 'Palette-matched GogginOS cursors, based on Bibata Original'
        runHook postBuild
    '';
    installPhase = ''
        runHook preInstall
        mkdir -p "$out/share/icons" "$out/share/licenses/goggin-os-cursor"
        cp -r themes/${name} "$out/share/icons/"
        cp LICENSE "$out/share/licenses/goggin-os-cursor/"
        runHook postInstall
    '';
    passthru = {
        themeName = name;
        inherit palette;
    };
    meta = {
        description = "Palette-matched Bibata Original cursors for GogginOS";
        inherit (pkgs.bibata-cursors.meta) license platforms;
    };
}
