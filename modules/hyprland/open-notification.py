"""Activate the latest pop-up and handle Hyprland's urgency-only response."""

import json
import os
from pathlib import Path
import re
import socket
import subprocess
import sys
import time


def hypr_info(command, default):
    try:
        return json.loads(
            subprocess.check_output(
                ["hyprctl", "-j", command], stderr=subprocess.DEVNULL, timeout=0.5
            )
        )
    except (OSError, subprocess.SubprocessError, ValueError):
        return default


def focus_state():
    workspace = hypr_info("activeworkspace", None)
    window = hypr_info("activewindow", None)
    if workspace is None or "id" not in workspace or "monitor" not in workspace or window is None:
        return None
    return workspace["monitor"], workspace["id"], window.get("address")


def focus_fallback(events, original, deadline):
    pending = b""
    urgent = set()
    while (remaining := deadline - time.monotonic()) > 0:
        events.settimeout(remaining)
        try:
            data = events.recv(4096)
        except TimeoutError:
            break
        if not data:
            break
        *lines, pending = (pending + data).split(b"\n")
        for line in lines:
            event, _, value = line.partition(b">>")
            if event in (b"workspacev2", b"focusedmon"):
                return
            if event == b"activewindowv2":
                address = "0x" + value.decode("ascii").lower() if value else None
                if address != original[2]:
                    return
            match = re.fullmatch(rb"urgent>>([0-9a-fA-F]+)", line)
            if match:
                urgent.add("0x" + match[1].decode("ascii").lower())

    if not urgent or focus_state() != original:
        return
    targets = {
        window["address"].lower()
        for window in hypr_info("clients", [])
        if window.get("address", "").lower() in urgent
        and window.get("class") == "com.mitchellh.ghostty"
        and window.get("mapped")
    }
    if len(targets) == 1:
        address = targets.pop()
        subprocess.run(
            ["hyprctl", "eval", f'hl.dispatch(hl.dsp.focus({{window = "address:{address}"}}))'],
            check=False,
        )


def main(client):
    original = focus_state()
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as events:
        listening = False
        if original:
            try:
                path = (
                    Path(os.environ["XDG_RUNTIME_DIR"])
                    / "hypr"
                    / os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
                    / ".socket2.sock"
                )
                events.connect(str(path))
                listening = True
            except (KeyError, OSError):
                pass

        deadline = time.monotonic() + 0.75
        result = subprocess.run([client, "--skip-wait", "--action"], check=False)
        if result.returncode == 0 and listening:
            focus_fallback(events, original, deadline)
        return result.returncode


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
