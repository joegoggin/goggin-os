set -euo pipefail
mkdir -p "$TMPDIR/yazi-test/bin" "$TMPDIR/yazi-test/files" "$TMPDIR/yazi-test/destination"
cd "$TMPDIR/yazi-test"

# Exercise the same helper source used by the Nix package.
touch 'files/[ ] - a b.mp4'
bash "$toggleScript" "$PWD/files/[ ] - a b.mp4"
test -f 'files/[x] - a b.mp4'
bash "$toggleScript" "$PWD/files/[x] - a b.mp4"
test -f 'files/[ ] - a b.mp4'
touch files/ordinary
bash "$toggleScript" "$PWD/files/ordinary"
test -f files/ordinary
touch 'files/[x] - a b.mp4'
if bash "$toggleScript" "$PWD/files/[ ] - a b.mp4"; then exit 1; fi
test -f 'files/[ ] - a b.mp4'
rm 'files/[x] - a b.mp4'
ln -s absent 'files/[x] - a b.mp4'
if bash "$toggleScript" "$PWD/files/[ ] - a b.mp4"; then exit 1; fi
test -L 'files/[x] - a b.mp4'

printf '#!%s\n' "$(command -v bash)" > bin/yazi
cat >> bin/yazi <<'STUB'
for arg in "$@"; do
    case "$arg" in
        --cwd-file=*) printf '%s' "$DESTINATION" > "${arg#--cwd-file=}" ;;
    esac
done
printf '%s' "$YAZI_TMUX_SESSION_FILE" > "$HANDOFF_LOG"
if [ -n "${SESSION:-}" ]; then printf '%s\n' "$SESSION" > "$YAZI_TMUX_SESSION_FILE"; fi
exit "${YAZI_STATUS:-0}"
STUB
printf '#!%s\n' "$(command -v bash)" > bin/tmux
cat >> bin/tmux <<'STUB'
printf '%s\n' "$@" > "$TMUX_LOG"
STUB
chmod +x bin/*
export PATH="$PWD/bin:$PATH" DESTINATION="$PWD/destination" HANDOFF_LOG="$PWD/handoff.log" TMUX_LOG="$PWD/tmux.log"
source "$shellScript"
unset TMUX
# y captures the exit_status of the child, including nonzero exits.
set +e
y
exit_status=$?
set -e
test "$exit_status" = 0
test "$PWD" = "$DESTINATION"
test ! -e "$(cat "$HANDOFF_LOG")"
test ! -e "$TMUX_LOG"
export SESSION='project with spaces'
y
test "$(head -n 1 "$TMUX_LOG")" = attach-session
test "$(tail -n 1 "$TMUX_LOG")" = '=project with spaces'
export TMUX=mock-client
y
test "$(head -n 1 "$TMUX_LOG")" = switch-client
test ! -e "$(cat "$HANDOFF_LOG")"
unset SESSION
export YAZI_STATUS=7
if y; then exit 1; else test "$?" = 7; fi
touch "$out"
