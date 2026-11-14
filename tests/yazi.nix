{ pkgs }:
pkgs.runCommand "yazi-workflow-check"
    {
        nativeBuildInputs = [
            pkgs.bash
            pkgs.coreutils
        ];
        toggleScript = ../modules/yazi/toggle-watch-state.sh;
        shellScript = ../modules/yazi/shell-integration.sh;
    }
    ''
        bash ${./yazi-workflows.sh}
    ''
