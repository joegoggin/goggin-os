function y() {
    local workdir cwd session status
    workdir="$(mktemp -d -t yazi.XXXXXXXXXX)" || return
    YAZI_TMUX_SESSION_FILE="$workdir/session" command yazi "$@" --cwd-file="$workdir/cwd"
    status=$?
    if [ -f "$workdir/cwd" ]; then
        cwd="$(cat -- "$workdir/cwd")"
        if [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
            builtin cd -- "$cwd" || status=$?
        fi
    fi
    session=""
    if [ -f "$workdir/session" ]; then
        session="$(cat -- "$workdir/session")"
    fi
    rm -rf -- "$workdir"
    if [ -n "$session" ]; then
        if [ -n "${TMUX:-}" ]; then
            command tmux switch-client -t "=$session"
        else
            command tmux attach-session -t "=$session"
        fi
        return $?
    fi
    return "$status"
}
