"""Reproducible original pixel HUD assets for Mineward's mobile touch schemes."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "engine/textures/base/pack"
OUT.mkdir(parents=True, exist_ok=True)

# Unlike the original round Luanti glyphs, every action uses the same
# square double-bevel treatment, reduced contrast and transparent fill.
def tile(pressed=False):
    im = Image.new("RGBA", (32, 32))
    d = ImageDraw.Draw(im)
    d.rectangle((1, 1, 30, 30), fill=(25, 28, 27, 218))
    d.rectangle((2, 2, 29, 29), fill=(81, 86, 79, 208) if pressed else (163, 169, 158, 161))
    d.line((2, 2, 29, 2), fill=(211, 216, 201, 193), width=1)
    d.line((2, 2, 2, 29), fill=(210, 215, 202, 184), width=1)
    d.line((29, 3, 29, 29), fill=(51, 54, 50, 203), width=1)
    d.line((3, 29, 29, 29), fill=(51, 54, 50, 203), width=1)
    d.rectangle((4, 4, 27, 27), outline=(112, 117, 107, 115))
    return im

DARK = (25, 29, 25, 249)
LIGHT = (228, 233, 219, 230)


def arrow(d, direction="up", color=DARK):
    shapes = {
        "up": [(8, 18), (16, 9), (24, 18), (20, 18), (20, 24), (12, 24), (12, 18)],
        "down": [(8, 14), (16, 23), (24, 14), (20, 14), (20, 8), (12, 8), (12, 14)],
        "left": [(18, 8), (9, 16), (18, 24), (18, 20), (24, 20), (24, 12), (18, 12)],
        "right": [(14, 8), (23, 16), (14, 24), (14, 20), (8, 20), (8, 12), (14, 12)],
        "ne": [(12, 8), (24, 8), (24, 20), (20, 16), (13, 23), (9, 19), (16, 12)],
        "nw": [(8, 8), (20, 8), (16, 12), (23, 19), (19, 23), (12, 16), (8, 20)],
        "se": [(24, 24), (12, 24), (16, 20), (9, 13), (13, 9), (20, 16), (24, 12)],
        "sw": [(8, 24), (8, 12), (12, 16), (19, 9), (23, 13), (16, 20), (20, 24)],
    }
    d.polygon(shapes[direction], fill=color)


def make_icon(name):
    im = tile()
    d = ImageDraw.Draw(im)
    r = lambda box, fill=DARK: d.rectangle(box, fill=fill)
    line = lambda coords, width=2: d.line(coords, fill=DARK, width=width)

    if name == "pause":
        for y in (10, 15, 20):
            r((8, y, 23, y + 2))
    elif name == "chat":
        d.rectangle((7, 8, 24, 19), outline=DARK, width=2)
        d.polygon([(11, 19), (11, 24), (17, 19)], fill=DARK)
        for x in (11, 15, 19):
            r((x, 13, x + 1, 14))
    elif name == "emotes":
        r((13, 7, 18, 12))
        r((14, 13, 17, 20))
        line([(14, 14), (9, 17), (7, 11)], 3)
        line([(17, 14), (23, 11), (25, 7)], 3)
        line([(15, 19), (11, 25)], 3)
        line([(16, 19), (21, 25)], 3)
    elif name == "camera":
        r((8, 10, 23, 22))
        r((12, 8, 18, 10))
        d.rectangle((12, 12, 19, 19), fill=LIGHT)
        d.rectangle((14, 14, 17, 17), fill=DARK)
    elif name == "jump":
        arrow(d, "up")
        r((8, 25, 24, 26))
    elif name == "sneak":
        arrow(d, "down")
        r((8, 25, 24, 26))
    elif name == "sprint":
        for dx in (0, 7):
            d.polygon([(8+dx, 9), (14+dx, 9), (20+dx, 16),
                       (14+dx, 23), (8+dx, 23), (14+dx, 16)], fill=DARK)
    elif name == "overflow":
        for x in (8, 14, 20):
            r((x, 14, x+3, 17))
    elif name == "inventory":
        for row in range(3):
            for col in range(3):
                x, y = 7 + col * 6, 7 + row * 6
                d.rectangle((x, y, x+4, y+4), outline=DARK)
    elif name == "dig":
        # Pixel sword.
        d.polygon([(23, 6), (26, 8), (26, 13), (16, 23),
                   (12, 19), (22, 9)], fill=DARK)
        line([(9, 17), (17, 25)], 3)
        line([(13, 22), (7, 28)], 3)
    elif name == "place":
        d.polygon([(16, 6), (24, 10), (24, 20), (16, 25), (8, 20), (8, 10)],
                  outline=DARK, width=2)
        line([(8, 10), (16, 15), (24, 10)])
        line([(16, 15), (16, 25)])
    elif name == "drop":
        d.rectangle((8, 7, 23, 15), outline=DARK, width=2)
        d.polygon([(12, 17), (20, 17), (20, 21), (24, 21), (16, 27), (8, 21), (12, 21)], fill=DARK)
    elif name == "zoom":
        d.ellipse((7, 7, 20, 20), outline=DARK, width=3)
        line([(19, 19), (25, 25)], 4)
    else:
        raise ValueError(name)
    return im


for name in ("pause", "chat", "emotes", "camera", "jump", "sneak", "sprint",
             "overflow", "inventory", "dig", "place", "drop", "zoom"):
    make_icon(name).save(OUT / f"mw_touch_{name}.png", optimize=True)

# The D-pad's center is filled by the independently handled sneak button;
# all eight directions light up and map to a native discrete movement sector.
sectors = ((1, 0, "up"), (2, 0, "ne"), (2, 1, "right"), (2, 2, "se"),
           (1, 2, "down"), (0, 2, "sw"), (0, 1, "left"), (0, 0, "nw"))
for state in range(-1, 8):
    im = Image.new("RGBA", (96, 96))
    for i, (x, y, direction) in enumerate(sectors):
        cell = tile(i == state)
        d = ImageDraw.Draw(cell)
        arrow(d, direction, LIGHT if i == state else DARK)
        if i % 2 and i != state:
            # De-emphasize diagonals without hiding their touch targets.
            cell.putalpha(cell.getchannel("A").point(lambda a: a * 2 // 3))
        im.alpha_composite(cell, (x*32, y*32))
    suffix = "" if state < 0 else f"_{state}"
    im.save(OUT / f"mw_touch_dpad{suffix}.png", optimize=True)

# Joystick is square-framed like the other controls, with a readable center.
bg = Image.new("RGBA", (96, 96))
d = ImageDraw.Draw(bg)
d.rounded_rectangle((7, 7, 88, 88), radius=8, outline=(33, 36, 31, 204),
                    width=3, fill=(135, 141, 125, 77))
d.rounded_rectangle((11, 11, 84, 84), radius=5, outline=(225, 230, 212, 128), width=1)
for box in ((45, 15, 50, 20), (45, 75, 50, 80), (15, 45, 20, 50), (75, 45, 80, 50)):
    d.rectangle(box, fill=(33, 36, 31, 170))
bg.save(OUT / "mw_touch_joystick_base.png", optimize=True)

thumb = tile()
d = ImageDraw.Draw(thumb)
d.rectangle((9, 9, 22, 22), outline=DARK, width=2)
d.rectangle((13, 13, 18, 18), fill=LIGHT)
thumb.save(OUT / "mw_touch_joystick_thumb.png", optimize=True)
bg.alpha_composite(thumb, (32, 32))
bg.save(OUT / "mw_touch_joystick_idle.png", optimize=True)
