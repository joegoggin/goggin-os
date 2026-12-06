"""Check the actual compiled Xcursor images, not just their build parameters."""
from pathlib import Path
import struct
import sys
import tomllib

root = Path(sys.argv[1])
fill, outline, accent = [int(value[1:], 16) for value in sys.argv[2:5]]

def images(name):
    data = (root / "cursors" / name).read_bytes()
    assert data[:4] == b"Xcur", name
    header, _, count = struct.unpack_from("<III", data, 4)
    result = []
    for i in range(count):
        kind, size, offset = struct.unpack_from("<III", data, header + i * 12)
        if kind != 0xFFFD0002:
            continue
        chunk_header, _, _, _, w, h, x, y, delay = struct.unpack_from("<9I", data, offset)
        assert w > 0 and h > 0 and x < w and y < h, (name, w, h, x, y)
        pixels = struct.unpack_from(f"<{w*h}I", data, offset + chunk_header)
        result.append((size, delay, pixels, (x, y)))
    assert any(size == 24 for size, _, _, _ in result), name
    return result

manifest = tomllib.loads(Path(sys.argv[5]).read_text())["cursors"]
for settings in manifest.values():
    if "x11_name" not in settings:
        continue
    name = settings["x11_name"]
    assert {frame[0] for frame in images(name)} == set(manifest["fallback_settings"]["x11_sizes"]), name
    for alias in settings.get("x11_symlinks", []):
        assert (root / "cursors" / alias).resolve() == (root / "cursors" / name).resolve(), alias
arrow_hotspots = {size: hotspot for size, _, _, hotspot in images("left_ptr")}
for size, _, _, hotspot in images("left_ptr_watch"):
    assert hotspot == arrow_hotspots[size]
for size, _, _, hotspot in images("xterm"):
    assert hotspot == (size // 2, size // 2)
arrow_pixels = set(pixel & 0xFFFFFF for _, _, pixels, _ in images("left_ptr") for pixel in pixels if pixel >> 24 == 255)
assert fill in arrow_pixels and outline in arrow_pixels, "Arrow colors do not match the selected palette"
busy = [frame for frame in images("wait") if frame[0] == 24]
assert len(busy) > 1 and all(delay > 0 for _, delay, _, _ in busy), "Busy cursor animation is missing"
assert len({pixels for _, _, pixels, _ in busy}) > 1
busy_pixels = set(pixel & 0xFFFFFF for _, _, pixels, _ in busy for pixel in pixels if pixel >> 24 == 255)
# The quarter-circle is resampled at 24 px, so even its center may blend.
def color_distance(pixel, target):
    return max(abs(((pixel >> shift) & 255) - ((target >> shift) & 255)) for shift in (0, 8, 16))

assert min(color_distance(pixel, accent) for pixel in busy_pixels) <= 12, "Activity accent does not match the selected palette"
assert (root / "index.theme").is_file()
print(f"Verified cursor images, colors, hotspots, aliases, and animations: {root.name}")
