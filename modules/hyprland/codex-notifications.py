"""Route interactive Codex OSC notifications from Ghostty and tmux to SwayNC."""

import errno
import fcntl
import os
import pty
import selectors
import shutil
import signal
import subprocess
import sys
import termios
import tty
from html import escape

from markdown_it import MarkdownIt

OSC9 = (b"\x1b]9;", b"\x07")
TMUX_OSC9 = (b"\x1bPtmux;\x1b\x1b]9;", b"\x07\x1b\\")
MARKDOWN = MarkdownIt("commonmark", {"html": False})
EMPHASIS_MARKUP = {
    "strong_open": "<b>",
    "strong_close": "</b>",
    "em_open": "<i>",
    "em_close": "</i>",
}
VALUE_OPTIONS = {
    "-c", "--config", "-m", "--model", "-p", "--profile", "-s", "--sandbox",
    "-a", "--ask-for-approval", "-C", "--cd", "-i", "--image", "--add-dir",
    "--enable", "--disable", "--remote", "--remote-auth-token-env",
}
INTERACTIVE_COMMANDS = {"resume", "fork"}
NONINTERACTIVE_COMMANDS = {
    "exec", "e", "review", "login", "logout", "mcp", "mcp-server", "plugin",
    "app-server", "app", "completion", "sandbox", "debug", "apply", "a",
    "cloud", "features", "update", "doctor", "internal", "remote-control",
}


def interactive(args):
    values = iter(args)
    for arg in values:
        if arg in ("-h", "--help", "-V", "--version"):
            return False
        if arg == "--":
            break
        if arg in VALUE_OPTIONS:
            next(values, None)
        elif arg in INTERACTIVE_COMMANDS:
            return not any(value in ("-h", "--help") for value in values)
        elif not arg.startswith("-"):
            return arg not in NONINTERACTIVE_COMMANDS
    return True


def command_output(*args):
    result = subprocess.run(args, capture_output=True, text=True, check=False)
    return result.stdout.strip() if result.returncode == 0 else ""


def present_surface(surface, token):
    platform_data = ("1", "activation-token", "s", token) if token else ("0",)
    return subprocess.run(
        ("busctl", "--user", "call", "com.mitchellh.ghostty",
         "/com/mitchellh/ghostty", "org.freedesktop.Application", "ActivateAction",
         "sava{sv}", "present-surface", "1", "t", str(surface), *platform_data),
        check=False, capture_output=True,
    ).returncode == 0


class GhosttyTarget:
    framing = OSC9
    codex_options = ()

    def __init__(self, surface):
        self.surface = surface

    def focused(self):
        # Direct Codex sessions apply their own notification condition.
        return False

    def present(self, token):
        present_surface(self.surface, token)


class TmuxTarget:
    framing = TMUX_OSC9
    codex_options = ("-c", 'tui.notification_condition="always"')

    def __init__(self):
        socket, _, session = os.environ["TMUX"].rsplit(",", 2)
        self.tmux = (shutil.which("tmux") or "tmux", "-S", socket)
        self.session = "$" + session
        self.pane = os.environ["TMUX_PANE"]

    def location(self):
        # Resolve the current window on each use so a moved pane stays actionable.
        return command_output(
            *self.tmux, "display-message", "-p", "-t",
            f"{self.session}:{self.pane}", "#{window_id}|#{pane_id}|#{pane_active}",
        ).split("|")

    def clients(self):
        rows = command_output(
            *self.tmux, "list-clients", "-t", self.session, "-F",
            "#{client_name}|#{client_pid}|#{client_activity}|#{window_id}|#{client_flags}",
        )
        return [row.split("|") for row in rows.splitlines()]

    def focused(self):
        location = self.location()
        if len(location) != 3 or location[2] != "1":
            return False
        return any(
            window == location[0] and "focused" in flags.split(",")
            for _, _, _, window, flags in self.clients()
        )

    def present(self, token):
        location = self.location()
        if len(location) != 3 or location[1] != self.pane:
            return
        window = location[0]
        target = f"{self.session}:{window}.{self.pane}"
        for client, pid, _, _, _ in sorted(
            self.clients(), key=lambda row: int(row[2]), reverse=True
        ):
            try:
                with open(f"/proc/{int(pid)}/environ", "rb") as environment:
                    surface = next(
                        entry.partition(b"=")[2]
                        for entry in environment.read().split(b"\0")
                        if entry.startswith(b"GHOSTTY_SURFACE_ID=")
                    )
                surface = str(int(surface, 0))
            except (OSError, StopIteration, ValueError):
                continue
            if subprocess.run(
                (*self.tmux, "switch-client", "-c", client, "-t", target),
                check=False, capture_output=True,
            ).returncode:
                continue
            if present_surface(surface, token):
                return

        environment = dict(os.environ)
        environment.pop("TMUX", None)
        environment.pop("TMUX_PANE", None)
        environment.pop("XDG_ACTIVATION_TOKEN", None)
        if token:
            environment["XDG_ACTIVATION_TOKEN"] = token
        subprocess.Popen(
            ("ghostty", "+new-window", "--working-directory=home", "-e",
             *self.tmux, "attach-session",
             "-t", target),
            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            start_new_session=True, env=environment,
        )


def forward_output(buffer, notify, framing):
    prefix, suffix = framing
    while buffer:
        start = buffer.find(prefix)
        if start < 0:
            # Keep only a possible prefix split across PTY reads.
            for length in range(min(len(prefix) - 1, len(buffer)), 0, -1):
                if prefix.startswith(buffer[-length:]):
                    write_all(1, buffer[:-length])
                    return buffer[-length:]
            write_all(1, buffer)
            return b""
        write_all(1, buffer[:start])
        buffer = buffer[start:]
        end = buffer.find(suffix, len(prefix))
        if end < 0:
            if len(buffer) <= 4096:
                return buffer
            write_all(1, buffer[:len(prefix)])
            buffer = buffer[len(prefix):]
            continue
        message = buffer[len(prefix):end]
        if message.startswith((b"4;", b"9;")):
            # OSC 9 also transports progress and working directory updates.
            write_all(1, buffer[:end + len(suffix)])
        else:
            notify(message.decode("utf-8", errors="replace"))
        buffer = buffer[end + len(suffix):]
    return b""


def write_all(fd, data):
    remaining = memoryview(data)
    while remaining:
        remaining = remaining[os.write(fd, remaining):]


def notification_markup(message):
    tokens = MARKDOWN.parseInline(message)[0].children or []
    parts = []
    for token in tokens:
        if token.type in EMPHASIS_MARKUP:
            parts.append(EMPHASIS_MARKUP[token.type])
        elif token.type == "code_inline":
            parts.append(f"<tt>{escape(token.content, quote=False)}</tt>")
        elif token.type in ("text", "image"):
            parts.append(escape(token.content, quote=False))
        elif token.type in ("softbreak", "hardbreak"):
            parts.append(" ")
    return "".join(parts)


def run(icon, codex, args, target):
    original = termios.tcgetattr(0)
    size = fcntl.ioctl(0, termios.TIOCGWINSZ, bytes(8))
    pid, master = pty.fork()
    if pid == 0:
        fcntl.ioctl(0, termios.TIOCSWINSZ, size)
        os.execv(codex, [
            codex, *target.codex_options,
            "-c", 'tui.notification_method="osc9"', *args,
        ])

    alert = None
    action_pipe = None
    buffer = b""
    with selectors.DefaultSelector() as selector:
        def clear_alert():
            nonlocal alert, action_pipe
            if alert is None:
                return
            selector.unregister(action_pipe)
            action_pipe.close()
            if alert.poll() is None:
                alert.send_signal(signal.SIGINT)
            alert.wait()
            alert = None
            action_pipe = None

        def notify(message):
            nonlocal alert, action_pipe
            clear_alert()
            if target.focused():
                return
            read_fd, write_fd = os.pipe()
            action_pipe = os.fdopen(read_fd, "rb")
            try:
                alert = subprocess.Popen(
                    ("notify-send", "--app-name=Codex", f"--icon={icon}", "--action=default=Open",
                     f"--selected-action-fd={write_fd}", f"--activation-token-fd={write_fd}",
                     "--", "Codex", notification_markup(message)),
                    stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL, pass_fds=(write_fd,),
                )
            except OSError:
                action_pipe.close()
                action_pipe = None
                return
            finally:
                os.close(write_fd)
            selector.register(action_pipe, selectors.EVENT_READ, "alert")

        def resize(_signum, _frame):
            size = fcntl.ioctl(0, termios.TIOCGWINSZ, bytes(8))
            fcntl.ioctl(master, termios.TIOCSWINSZ, size)

        def shutdown(signum, _frame):
            raise SystemExit(128 + signum)

        handlers = {
            signal.SIGWINCH: resize,
            signal.SIGHUP: shutdown,
            signal.SIGTERM: shutdown,
        }
        previous_handlers = {
            signum: signal.signal(signum, handler) for signum, handler in handlers.items()
        }
        try:
            tty.setraw(0)
            selector.register(0, selectors.EVENT_READ, "input")
            selector.register(master, selectors.EVENT_READ, "output")
            while True:
                for key, _ in selector.select():
                    if key.data == "alert":
                        if key.fileobj is not action_pipe:
                            continue
                        if action_pipe.readline().rstrip(b"\n") == b"default":
                            token = action_pipe.readline().rstrip(b"\n").decode("utf-8")
                            target.present(token)
                            # The click already closes the alert in libnotify.
                            alert.wait()
                        clear_alert()
                    elif key.data == "input":
                        data = os.read(0, 65536)
                        if data:
                            write_all(master, data)
                        else:
                            selector.unregister(0)
                    else:
                        try:
                            data = os.read(master, 65536)
                        except OSError as error:
                            if error.errno != errno.EIO:
                                raise
                            data = b""
                        if not data:
                            write_all(1, buffer)
                            _, status = os.waitpid(pid, 0)
                            code = os.waitstatus_to_exitcode(status)
                            return code if code >= 0 else 128 - code
                        buffer = forward_output(buffer + data, notify, target.framing)
        finally:
            termios.tcsetattr(0, termios.TCSADRAIN, original)
            for signum, previous in previous_handlers.items():
                signal.signal(signum, previous)
            os.close(master)
            clear_alert()


def main():
    icon, codex, *args = sys.argv[1:]
    if os.isatty(0) and os.isatty(1) and interactive(args):
        if os.environ.get("TMUX") and os.environ.get("TMUX_PANE"):
            return run(icon, codex, args, TmuxTarget())
        try:
            surface = int(os.environ.get("GHOSTTY_SURFACE_ID", ""), 0)
        except ValueError:
            surface = 0
        if 0 < surface < 2**64:
            return run(icon, codex, args, GhosttyTarget(surface))
    os.execv(codex, [codex, *args])


if __name__ == "__main__":
    sys.exit(main())
