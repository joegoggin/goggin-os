"""Draw the GogginOS cursor set and render it for the pinned Xcursor manifest."""
import json
from pathlib import Path
import re
import subprocess
import sys
import tomllib

manifest, source, output, palette_file = map(Path, sys.argv[1:])
palette = json.loads(palette_file.read_text())
fill, outline, accent = (palette[key] for key in ("fill", "outline", "accent"))


def shape(path, color=fill):
    return f'<path d="{path}" fill="{color}" stroke="{outline}" stroke-width="10" stroke-linejoin="round"/>'


def lines(path, width=10):
    return "".join(
        f'<path d="{path}" fill="none" stroke="{color}" stroke-width="{weight}" stroke-linecap="round" stroke-linejoin="round"/>'
        for color, weight in ((outline, width + 10), (fill, width))
    )


def transform(art, operation):
    return f'<g transform="{operation}">{art}</g>'


def rotate(art, angle):
    return transform(art, f"rotate({angle} 128 128)")


def disc(x, y, radius, color=fill):
    return f'<circle cx="{x}" cy="{y}" r="{radius}" fill="{color}" stroke="{outline}" stroke-width="9"/>'


def badge(mark):
    return transform(disc(0, 0, 31) + mark, "translate(174 168)")


def mark(path):
    return f'<path d="{path}" fill="none" stroke="{outline}" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>'


arrow = shape("M48 24 L48 181 L85 146 L114 207 L136 197 L107 136 L160 136 Z")
arrow_tip = (48, 24)
center = (128, 128)
ibeam = lines(
    "M90 54 H108 Q128 54 128 74 V182 Q128 202 108 202 H90 "
    "M166 54 H148 Q128 54 128 74 M128 182 Q128 202 148 202 H166",
    width=13,
)
pointing = shape(
    "M109 109 V41 Q109 27 121 27 Q133 27 133 41 V91 "
    "Q146 83 154 98 Q169 91 176 107 Q195 103 195 124 "
    "V149 Q195 174 174 192 V212 H105 V189 L65 140 Q55 128 65 119 Q74 110 86 121 L109 144 Z"
)
open_hand = shape(
    "M89 135 L72 89 Q67 76 78 72 Q88 68 94 81 L112 117 L105 52 "
    "Q103 38 115 37 Q126 36 129 50 L137 108 L144 51 Q146 37 158 40 Q169 42 167 55 "
    "L161 115 L177 77 Q182 64 193 69 Q204 73 199 86 L182 141 "
    "Q175 177 162 191 V212 H104 V192 L64 151 Q54 140 63 132 Q72 124 82 133 Z"
)
closed_hand = shape(
    "M78 143 L73 111 Q71 92 91 93 Q91 74 111 75 Q122 61 138 74 "
    "Q156 66 166 82 Q184 80 189 101 L191 140 Q188 170 166 188 V210 H105 V188 Z"
) + mark("M91 97 L95 122 M113 81 L115 114 M138 81 V108 M165 89 V113")
crosshair = lines("M128 66 V190 M66 128 H190", 7)
horizontal = lines("M57 128 H199 M85 100 L57 128 L85 156 M171 100 L199 128 L171 156")
single = lines("M76 128 H175 M147 100 L175 128 L147 156")
side = single + lines("M193 91 V165", 8)
move = horizontal + rotate(horizontal, 90)
prohibited = disc(128, 128, 58) + lines("M90 90 L166 166", 8)
plus = "M-13 0 H13 M0 -13 V13"
minus = "M-13 0 H13"
help_mark = "M-10 -9 Q-10 -19 0 -19 Q13 -19 11 -8 Q10 -3 0 2 V7 M0 17 V18"
link_mark = "M-12 10 Q-12 -6 9 -6 M2 -14 L11 -6 L2 2"

artwork = {}


def add(names, art, hotspot=center):
    for name in names.split():
        artwork[name] = (art, hotspot)


add("left_ptr wayland-cursor", arrow, arrow_tip)
add("right_ptr", transform(arrow, "translate(256 0) scale(-1 1)"), (208, 24))
add("center_ptr", shape("M128 24 L74 149 L114 134 L114 197 H142 V134 L182 149 Z"), (128, 24))
add("xterm", ibeam)
add("vertical-text", rotate(ibeam, 90))
add("hand2", pointing, (121, 27))
add("hand1", open_hand, (128, 105))
add("grabbing", closed_hand, (128, 114))
add("cross crosshair tcross plus", crosshair)
add("X_cursor", rotate(crosshair, 45))
add("dotbox", lines("M89 89 H167 V167 H89 Z M128 127 V129", 7))
add("crossed_circle", prohibited)
add("move", move)
add("sb_h_double_arrow", horizontal)
add("sb_v_double_arrow", rotate(horizontal, 90))
add("bd_double_arrow", rotate(horizontal, 45))
add("fd_double_arrow", rotate(horizontal, -45))
for direction, angle in (("right", 0), ("bottom", 90), ("left", 180), ("top", 270)):
    add(f"{direction}_side {direction}_tee", rotate(side, angle))
    scroll = {"top": "up", "bottom": "down"}.get(direction, direction)
    add(f"sb_{scroll}_arrow", rotate(single, angle))
for corner, alias, angle in (
    ("bottom_right", "lr", 45), ("bottom_left", "ll", 135),
    ("top_left", "ul", 225), ("top_right", "ur", 315),
):
    add(f"{corner}_corner {alias}_angle", rotate(side, angle))

for names, symbol in (
    ("copy dnd-copy", mark(plus)),
    ("link dnd-link", mark(link_mark)),
    ("question_arrow dnd-ask", mark(help_mark)),
    ("context-menu", mark("M-12 -10 H12 M-12 0 H12 M-12 10 H12")),
    ("circle dnd_no_drop", mark("M-12 -12 L12 12")),
    ("pointer-move", mark("M-13 0 H13 M0 -13 V13 M7 -6 L13 0 L7 6 M-7 -6 L-13 0 L-7 6")),
):
    add(names, arrow + badge(symbol), arrow_tip)

magnifier = disc(105, 105, 48) + lines("M140 140 L181 181", 14)
add("zoom_in", magnifier + transform(mark(plus), "translate(105 105)"), (105, 105))
add("zoom_out", magnifier + transform(mark(minus), "translate(105 105)"), (105, 105))
add("pencil", shape("M47 211 L60 161 L159 62 L195 98 L96 197 Z") + lines("M62 160 L96 194 M146 76 L181 111", 5), (47, 211))


def spinner(frame, count):
    ring = disc(0, 0, 36)
    track = '<circle r="23" fill="none" stroke-opacity=".35"'
    ring += f'{track} stroke="{outline}" stroke-width="8"/>'
    arc = f'<path d="M0 -23 A23 23 0 0 1 23 0" fill="none" stroke="{accent}" stroke-width="18" stroke-linecap="round"/>'
    return ring + transform(arc, f"rotate({frame * 360 / count})")


def render(filename, art):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">{art}</svg>'
    with (output / filename).open("wb") as png:
        subprocess.run(["rsvg-convert"], input=svg.encode(), stdout=png, check=True)


output.mkdir(parents=True, exist_ok=True)
config = manifest.read_text()
cursors = tomllib.loads(config)["cursors"]
for name, settings in cursors.items():
    if name == "fallback_settings":
        continue
    if name in ("wait", "left_ptr_watch"):
        frames = sorted((source / name).glob("*.svg"))
        if not frames:
            raise ValueError(f"No upstream animation frames for {name}")
        for index, frame in enumerate(frames):
            ring = spinner(index, len(frames))
            art = arrow + transform(ring, "translate(181 166)") if name == "left_ptr_watch" else transform(ring, "translate(128 128) scale(1.5)")
            render(frame.stem + ".png", art)
        x, y = arrow_tip if name == "left_ptr_watch" else center
    else:
        art, (x, y) = artwork[name]
        render(settings["png"], art)

    # Keep aliases, sizes and timing from the upstream manifest.
    section = rf"(?ms)^(\[cursors\.{re.escape(name)}\]\n)(.*?)(?=^\[cursors\.|\Z)"
    def set_hotspot(match):
        body = re.sub(r"^[xy]_hotspot\s*=.*\n", "", match[2], flags=re.MULTILINE)
        return f"{match[1]}x_hotspot = {x}\ny_hotspot = {y}\n{body}"

    config, count = re.subn(section, set_hotspot, config)
    if count != 1:
        raise ValueError(f"Expected one manifest section for {name}")

manifest.write_text(config)
