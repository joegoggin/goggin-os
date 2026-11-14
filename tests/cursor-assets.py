"""Check the actual compiled Xcursor images, not just their build parameters."""
from pathlib import Path
import struct
import sys

root = Path(sys.argv[1])
fill, outline, accent = [int(value[1:], 16) for value in sys.argv[2:]]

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
        result.append((size, delay, pixels))
    assert any(size == 24 for size, _, _ in result), name
    return result

for name in ["left_ptr", "xterm", "hand2", "sb_h_double_arrow", "sb_v_double_arrow", "left_ptr_watch", "wait"]:
    images(name)
for alias, target in {"default": "left_ptr", "arrow": "left_ptr", "text": "xterm", "pointer": "hand2", "progress": "left_ptr_watch", "watch": "wait"}.items():
    assert (root / "cursors" / alias).resolve() == (root / "cursors" / target).resolve(), alias
arrow_pixels = set(pixel & 0xFFFFFF for _, _, pixels in images("left_ptr") for pixel in pixels if pixel >> 24 == 255)
assert fill in arrow_pixels and outline in arrow_pixels, "Arrow colors do not match the selected palette"
busy = [frame for frame in images("wait") if frame[0] == 24]
assert len(busy) > 1 and all(delay > 0 for _, delay, _ in busy), "Busy cursor animation is missing"
busy_pixels = set(pixel & 0xFFFFFF for _, _, pixels in busy for pixel in pixels if pixel >> 24 == 255)
assert accent in busy_pixels, "Activity accent does not match the selected palette"
assert (root / "index.theme").is_file()
print(f"Verified cursor images, colors, hotspots, aliases, and animations: {root.name}")
