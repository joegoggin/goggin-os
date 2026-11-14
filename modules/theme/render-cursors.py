"""Render pinned Bibata SVG templates with the resolved GogginOS palette."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys

source, output, palette_file = map(Path, sys.argv[1:])
palette = json.loads(palette_file.read_text())
colors = {"#00ff00": palette["fill"], "#0000ff": palette["outline"], "#ff0000": palette["accent"]}
output.mkdir(parents=True, exist_ok=True)
# Animation frames live in linked subdirectories in the upstream source.
svgs = sorted(Path(directory) / name for directory, _, names in os.walk(source, followlinks=True) for name in names if name.endswith(".svg"))
for svg in svgs:
    # One pass also supports palettes that contain another template marker color.
    colored = re.sub(r"#(?:00ff00|0000ff|ff0000)\b", lambda match: colors[match[0].lower()], svg.read_text(), flags=re.IGNORECASE)
    with (output / (svg.stem + ".png")).open("wb") as png:
        subprocess.run(["rsvg-convert", "--width=256", "--height=256"], input=colored.encode(), stdout=png, check=True)
