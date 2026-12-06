"""Exercise the generated shell configuration in a real interactive terminal."""
import fcntl
import os
from pathlib import Path
import pty
import select
import struct
import subprocess
import sys
import tempfile
import termios
import time

zsh, source_rc, oh_my_zsh, declared_home = sys.argv[1:]
with tempfile.TemporaryDirectory(prefix="goggin-zsh-") as directory:
    root = Path(directory)
    for folder in [".cache/oh-my-zsh", ".config/zsh", ".local/state/zsh"]:
        (root / folder).mkdir(parents=True, exist_ok=True)
    rc = root / "test.zshrc"
    rc.write_text(Path(source_rc).read_text().replace(declared_home, str(root)))
    repository = root / "repository"
    nested = repository / "long-parent-directory" / "long-middle-directory" / "long-final-directory"
    nested.mkdir(parents=True)
    env = os.environ.copy()
    env.update({
        "TERM": "xterm-256color", "COLORTERM": "truecolor",
        "ZDOTDIR": str(root / ".config/zsh"), "ZSH": oh_my_zsh,
        "ZSH_CACHE_DIR": str(root / ".cache/oh-my-zsh"),
        "ZSH_COMPDUMP": str(root / "zcompdump"),
        "XDG_CACHE_HOME": str(root / ".cache"),
        "ZSH_TEST_NESTED": str(nested), "ZSH_TEST_RC": str(rc), "ZSH_TEST_REPOSITORY": str(repository),
        "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": "/dev/null",
    })
    subprocess.run(["git", "init", "-q", "-b", "goggin-prompt-test", str(repository)], env=env, check=True)
    subprocess.run(["git", "-C", str(repository), "-c", "user.name=Prompt Test", "-c", "user.email=prompt@example.invalid", "commit", "-q", "--allow-empty", "-m", "Prompt fixture"], env=env, check=True)
    master, slave = pty.openpty()
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 32, 180, 0, 0))

    def attach_terminal():
        os.setsid()
        fcntl.ioctl(slave, termios.TIOCSCTTY, 0)

    child = subprocess.Popen([zsh, "-dfi"], stdin=slave, stdout=slave, stderr=slave, env=env, preexec_fn=attach_terminal)
    os.close(slave)
    transcript = bytearray()

    def send(command):
        os.write(master, command.encode() + b"\n")

    def expect(text):
        received = bytearray()
        deadline = time.monotonic() + 30
        while time.monotonic() < deadline:
            if select.select([master], [], [], 0.2)[0]:
                try:
                    data = os.read(master, 65536)
                except OSError:
                    break
                if not data:
                    break
                received.extend(data)
                transcript.extend(data)
                if text.encode() in received:
                    return
        raise AssertionError(f"Missing {text!r}; terminal output:\n{transcript.decode(errors='replace')[-6000:]}")

    try:
        send('source "$ZSH_TEST_RC"; print -r -- "__GOGGIN_READY__"')
        expect("__GOGGIN_READY__\r\n")
        send('cd "$ZSH_TEST_REPOSITORY"')
        expect("goggin-prompt-test")
        send("false")
        expect("✘")
        send("true")
        expect("✔")
        send('[[ $POWERLEVEL9K_DIR_BACKGROUND == "#A7C080" && $POWERLEVEL9K_TRANSIENT_PROMPT == always && ${+functions[my_git_formatter]} == 1 && ${+functions[_zsh_autosuggest_start]} == 1 && ${+functions[_zsh_highlight]} == 1 ]] || { print -r -- "__GOGGIN_FAILED__"; exit 1; }; print -r -- "__GOGGIN_STATE_OK__"')
        expect("__GOGGIN_STATE_OK__\r\n")
        fcntl.ioctl(master, termios.TIOCSWINSZ, struct.pack("HHHH", 32, 65, 0, 0))
        send('cd "$ZSH_TEST_NESTED"')
        expect("long-final-directory")
        assert b"48;2;167;192;128m" in transcript
        assert b"38;2;45;53;59m" in transcript
        send("exit")
        assert child.wait(timeout=10) == 0
        output = transcript.decode(errors="replace")
        for failure in ["read-only variable", "command not found", "gitstatus failed", "configuration wizard", "console output during zsh initialization"]:
            assert failure not in output.lower(), output[-6000:]
        print("Powerlevel10k PTY smoke test passed: Git branch, exit status, palette, and plugins.")
    finally:
        if child.poll() is None:
            child.terminate()
            try:
                child.wait(timeout=5)
            except subprocess.TimeoutExpired:
                child.kill()
                child.wait()
        os.close(master)
