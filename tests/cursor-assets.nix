{ pkgs }:
let
    make = palette: import ../modules/theme/cursor-package.nix ({ inherit pkgs; } // palette);
    everforest = make {
        fill = "#D3C6AA";
        outline = "#2D353B";
        accent = "#A7C080";
    };
    # Colors intentionally overlap the SVG markers to test simultaneous replacement.
    swapped = make {
        fill = "#0000FF";
        outline = "#00FF00";
        accent = "#FF0000";
    };
in
pkgs.runCommand "cursor-asset-check" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    python3 ${./cursor-assets.py} ${everforest}/share/icons/${everforest.themeName} '#D3C6AA' '#2D353B' '#A7C080'
    python3 ${./cursor-assets.py} ${swapped}/share/icons/${swapped.themeName} '#0000FF' '#00FF00' '#FF0000'
    touch "$out"
''
