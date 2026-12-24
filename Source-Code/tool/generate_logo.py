"""Generate GroomGo paw logo PNGs using only the Python standard library.

Run from Source-Code/: python tool/generate_logo.py
Outputs branding assets for Android-free web + Flutter asset bundling.
"""

from __future__ import annotations

import math
import struct
import zlib
from pathlib import Path

MINT = (99, 199, 166, 255)
DEEP_MINT = (62, 169, 140, 255)
WHITE = (255, 255, 255, 255)


def png_chunk(tag: bytes, data: bytes) -> bytes:
    return (
        struct.pack(">I", len(data))
        + tag
        + data
        + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    )


def write_png(path: Path, size: int, pixels: bytearray) -> None:
    raw = bytearray()
    stride = size * 4
    for y in range(size):
        raw.append(0)  # filter type 0
        raw.extend(pixels[y * stride : (y + 1) * stride])
    header = struct.pack(">2I5B", size, size, 8, 6, 0, 0, 0)
    path.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + png_chunk(b"IHDR", header)
        + png_chunk(b"IDAT", zlib.compress(bytes(raw), 9))
        + png_chunk(b"IEND", b"")
    )


def rounded_rect(x: float, y: float, size: float, radius: float) -> bool:
    cx = min(max(x, radius), size - radius)
    cy = min(max(y, radius), size - radius)
    return (x - cx) ** 2 + (y - cy) ** 2 <= radius**2


def circle(x: float, y: float, cx: float, cy: float, r: float) -> bool:
    return (x - cx) ** 2 + (y - cy) ** 2 <= r**2


def ellipse(
    x: float, y: float, cx: float, cy: float, rx: float, ry: float, angle: float
) -> bool:
    dx, dy = x - cx, y - cy
    cos_a, sin_a = math.cos(angle), math.sin(angle)
    ux = dx * cos_a + dy * sin_a
    uy = -dx * sin_a + dy * cos_a
    return (ux / rx) ** 2 + (uy / ry) ** 2 <= 1.0


def render(size: int) -> bytearray:
    pixels = bytearray(size * size * 4)
    s = size / 192.0
    for y in range(size):
        for x in range(size):
            px, py = x / s, y / s
            i = (y * size + x) * 4
            if not rounded_rect(px, py, 192.0, 46.0):
                pixels[i : i + 4] = bytes((0, 0, 0, 0))
                continue
            # Soft vertical mint gradient
            t = py / 192.0
            color = tuple(
                round(MINT[c] * (1 - t) + DEEP_MINT[c] * t) for c in range(3)
            ) + (255,)
            # Paw pad (rounded triangle-ish ellipse)
            if ellipse(px, py, 96, 125, 33, 27, 0) or circle(px, py, 96, 108, 22):
                color = WHITE
            # Four toe beans
            toes = [
                (56, 82, 13, 17, -0.45),
                (82, 62, 13, 18, -0.15),
                (110, 62, 13, 18, 0.15),
                (136, 82, 13, 17, 0.45),
            ]
            for cx, cy, rx, ry, ang in toes:
                if ellipse(px, py, cx, cy, rx, ry, ang):
                    color = WHITE
                    break
            pixels[i : i + 4] = bytes(color)
    return pixels


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    targets = {
        root / "assets/images/groomgo_logo.png": 192,
        root / "web/favicon.png": 64,
        root / "web/icons/Icon-192.png": 192,
        root / "web/icons/Icon-512.png": 512,
        root / "web/icons/Icon-maskable-192.png": 192,
        root / "web/icons/Icon-maskable-512.png": 512,
    }
    for path, size in targets.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        write_png(path, size, render(size))
        print(f"wrote {path.relative_to(root)} ({size}x{size})")


if __name__ == "__main__":
    main()
