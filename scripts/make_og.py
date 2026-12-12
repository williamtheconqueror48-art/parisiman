#!/usr/bin/env python3
"""PARISIMAN featured/OG image: cream serif on black, 1200x630."""
from PIL import Image, ImageDraw, ImageFont

SERIF = "/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf"
SERIF_D = "/usr/share/fonts/truetype/noto/NotoSerifDisplay-Regular.ttf"
DEVA = "/usr/share/fonts/truetype/noto/NotoSerifDevanagari-Regular.ttf"
CREAM = (244, 241, 234)
DIM = (154, 149, 138)
RED = (224, 122, 95)

def tracked(draw, xy, text, font, fill, tracking):
    x, y = xy
    for ch in text:
        draw.text((x, y), ch, font=font, fill=fill)
        x += draw.textlength(ch, font=font) + tracking
    return x - tracking

def tracked_width(draw, text, font, tracking):
    return sum(draw.textlength(c, font=font) for c in text) + tracking * (len(text) - 1)

def make(path, w=1200, h=630):
    img = Image.new("RGB", (w, h), (0, 0, 0))
    d = ImageDraw.Draw(img)
    # hairline frame
    d.rectangle([28, 28, w - 29, h - 29], outline=(60, 58, 54), width=1)
    deva = ImageFont.truetype(DEVA, 44)
    title = ImageFont.truetype(SERIF_D, 118)
    sub = ImageFont.truetype(SERIF, 40)
    small = ImageFont.truetype(SERIF, 27)
    # Devanagari centred
    t = "परिसीमन"
    d.text(((w - d.textlength(t, font=deva)) / 2, 78), t, font=deva, fill=RED)
    # PARISIMAN letterspaced centred
    tw = tracked_width(d, "PARISIMAN", title, 26)
    tracked(d, ((w - tw) / 2, 150), "PARISIMAN", title, CREAM, 26)
    # rule
    d.line([(w / 2 - 90, 322), (w / 2 + 90, 322)], fill=RED, width=2)
    lines = [("EVERY FORMULA CHECKED", small, DIM),
             ("THE DELIMITATION, MADE CHECKABLE", small, DIM)]
    # 543 -> 816 with a drawn arrow (serif lacks the glyph)
    a, b = "543", "816"
    aw, bw, gap = d.textlength(a, font=sub), d.textlength(b, font=sub), 74
    x0 = (w - aw - gap - bw) / 2
    d.text((x0, 348), a, font=sub, fill=CREAM)
    ay = 348 + 26
    d.line([(x0 + aw + 14, ay), (x0 + aw + gap - 16, ay)], fill=RED, width=3)
    d.line([(x0 + aw + gap - 30, ay - 9), (x0 + aw + gap - 15, ay)], fill=RED, width=3)
    d.line([(x0 + aw + gap - 30, ay + 9), (x0 + aw + gap - 15, ay)], fill=RED, width=3)
    d.text((x0 + aw + gap, 348), b, font=sub, fill=CREAM)
    y = 428
    for text, font, fill in lines:
        tr = 10 if font is small else 4
        tw = tracked_width(d, text, font, tr)
        tracked(d, ((w - tw) / 2, y), text, font, fill, tr)
        y += 46
    img.save(path)
    print("wrote", path, img.size)

if __name__ == "__main__":
    make("public/og.png")
    make("public/featured.png")
    make("og.png")
    make("featured.png")
