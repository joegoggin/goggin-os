{ pkgs }:
let
    make = palette: import ../modules/theme/cursor-package.nix ({ inherit pkgs; } // palette);
    everforest = make {
        fill = "#2D353B";
        outline = "#D3C6AA";
        accent = "#A7C080";
    };
    # Saturated overrides make palette mix-ups easy to detect.
    swapped = make {
        fill = "#0000FF";
        outline = "#00FF00";
        accent = "#FF0000";
    };
in
pkgs.runCommand "cursor-asset-check" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    python3 ${./cursor-assets.py} ${everforest}/share/icons/${everforest.themeName} '#2D353B' '#D3C6AA' '#A7C080' ${pkgs.bibata-cursors.src}/configs/normal/x.build.toml
    python3 ${./cursor-assets.py} ${swapped}/share/icons/${swapped.themeName} '#0000FF' '#00FF00' '#FF0000' ${pkgs.bibata-cursors.src}/configs/normal/x.build.toml
    touch "$out"
''
