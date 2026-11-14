{ pkgs }:
pkgs.runCommand "yazi-workflow-check"
    {
        nativeBuildInputs = [
            pkgs.bash
            pkgs.zsh
            pkgs.coreutils
        ];
        toggleScript = ../modules/yazi/toggle-watch-state.sh;
        shellScript = ../modules/yazi/shell-integration.sh;
    }
    ''
        for test_shell in bash zsh; do
            mkdir -p "$TMPDIR/$test_shell"
            TMPDIR="$TMPDIR/$test_shell" "$test_shell" ${./yazi-workflows.sh}
        done
    ''
