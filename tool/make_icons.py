"""Draws The Burn as the launcher and notification icons (public mark).

Run from the repo root: python3 tool/make_icons.py  (needs Pillow)
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw

RES = Path("android/app/src/main/res")
TONER = (13, 12, 11, 255)
STOCK = (233, 225, 205, 255)
WHITE = (255, 255, 255, 255)
CLEAR = (0, 0, 0, 0)


def stipple():
    rnd = random.Random(1999)
    dots = []
    while len(dots) < 150:
        d = 0.34 + (rnd.random() ** 1.6) * 0.42
        a = rnd.random() * 2 * math.pi
        dots.append((math.cos(a) * d, math.sin(a) * d, 0.045 - d * 0.03))
    while len(dots) < 200:
        d = 0.78 + rnd.random() * 0.2
        a = rnd.random() * 2 * math.pi
        dots.append((math.cos(a) * d, math.sin(a) * d, 0.016))
    return dots


DOTS = stipple()


def burn(size, ink, ground, scale=1.0, fine=True):
    """Supersampled burn, scaled inside the canvas."""
    ss = 4
    big = size * ss
    img = Image.new("RGBA", (big, big), ground)
    draw = ImageDraw.Draw(img)
    c = big / 2
    half = big / 2 * scale
    draw.ellipse([c - half * 0.3, c - half * 0.3, c + half * 0.3, c + half * 0.3], fill=ink)
    for x, y, r in DOTS:
        if not fine and r < 0.02:
            continue
        rr = max(r * half, ss * (1.2 if fine else 2.2))
        if not fine:
            rr *= 1.4
        cx, cy = c + x * half, c + y * half
        draw.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=ink)
    return img.resize((size, size), Image.LANCZOS)


densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
for name, k in densities.items():
    d = RES / f"mipmap-{name}"
    d.mkdir(parents=True, exist_ok=True)
    burn(int(48 * k), STOCK, TONER, 0.82).save(d / "ic_launcher.png")
    # Adaptive foreground: 108dp canvas, burn inside the 66dp safe zone.
    burn(int(108 * k), STOCK, CLEAR, 0.6).save(d / "ic_launcher_foreground.png")
    n = RES / f"drawable-{name}"
    n.mkdir(parents=True, exist_ok=True)
    burn(int(24 * k), WHITE, CLEAR, 0.95, fine=False).save(n / "ic_stat_tyler.png")
print("icons written")
