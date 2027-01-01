"""Draws the app icons: the HOUSE FULL board with its bulbs."""
import math
import sys
from PIL import Image, ImageDraw, ImageFont

S = 1024
font_file = sys.argv[1]  # Bungee-Regular.ttf


def draw(scale):
    im = Image.new('RGB', (S, S), '#7A0C22')
    d = ImageDraw.Draw(im)
    for x in range(0, S, 4):
        t = 0.5 + 0.5 * math.cos(x / S * math.pi * 10)
        d.rectangle([x, 0, x + 4, S], fill=(int(86 + 62 * t), int(8 + 12 * t), int(24 + 20 * t)))
    m = S / 2
    w, h = 455 * scale, 365 * scale
    d.rounded_rectangle([m - w, m - h, m + w, m + h], 70 * scale, fill='#C22A2A')
    b = 62 * scale
    d.rounded_rectangle([m - w + b, m - h + b, m + w - b, m + h - b], 40 * scale, fill='#1D0509')
    e, r = 31 * scale, 17 * scale
    spots = []
    for i in range(11):
        x = m - w + e + (2 * w - 2 * e) * i / 10
        spots += [(x, m - h + e), (x, m + h - e)]
    for i in range(1, 8):
        y = m - h + e + (2 * h - 2 * e) * i / 8
        spots += [(m - w + e, y), (m + w - e, y)]
    for x, y in spots:
        d.ellipse([x - r, y - r, x + r, y + r], fill='#FFE08A')
    for text, size, y, color in (('HOUSE', 190, -125, '#FFD34E'), ('FULL', 275, 95, '#FF5A4D')):
        d.text((m, m + y * scale), text, font=ImageFont.truetype(font_file, int(size * scale)), fill=color, anchor='mm')
    return im


full, safe = draw(1.03), draw(0.8)
for name, im, size in (
    ('icons/Icon-192', full, 192), ('icons/Icon-512', full, 512),
    ('icons/Icon-maskable-192', safe, 192), ('icons/Icon-maskable-512', safe, 512),
    ('icons/apple-touch-icon', full, 180), ('favicon', full, 48),
):
    im.resize((size, size), Image.LANCZOS).save(f'web/{name}.png')
