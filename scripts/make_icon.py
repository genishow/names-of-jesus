#!/usr/bin/env python3
"""Draws the app icon: a soft gold ring of light with a small thin cross inside it,
on the deep blue of the Night theme. Needs Pillow. Run from the project folder."""
from PIL import Image, ImageDraw, ImageFilter

S = 1024
img = Image.new("RGB", (S, S))
px = img.load()
top, bottom = (0x0E, 0x14, 0x24), (0x1A, 0x22, 0x38)
for y in range(S):
    t = y / (S - 1)
    row = tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    for x in range(S):
        px[x, y] = row

gold = (0xE2, 0xB8, 0x66)
glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
g = ImageDraw.Draw(glow)
c, r = S // 2, 300
g.ellipse((c - r, c - r, c + r, c + r), outline=(0xF3, 0xD9, 0xA0, 150), width=70)
glow = glow.filter(ImageFilter.GaussianBlur(46))
img.paste(glow, (0, 0), glow)

ring = Image.new("RGBA", (S * 2, S * 2), (0, 0, 0, 0))
d = ImageDraw.Draw(ring)
c2, r2 = S, r * 2
d.ellipse((c2 - r2, c2 - r2, c2 + r2, c2 + r2), outline=gold + (255,), width=26)
w = 16
d.rounded_rectangle((c2 - w // 2, c2 - 190, c2 + w // 2, c2 + 190), radius=8, fill=gold + (255,))
d.rounded_rectangle((c2 - 120, c2 - 70 - w // 2, c2 + 120, c2 - 70 + w // 2), radius=8, fill=gold + (255,))
ring = ring.resize((S, S), Image.LANCZOS)
img.paste(ring, (0, 0), ring)
img.save("Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png")
print("icon written")
