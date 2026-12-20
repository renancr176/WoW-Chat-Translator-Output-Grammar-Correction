"""Gera o logo do addon (desenho original, sem partir de nenhuma imagem de outro addon):
um balão de chat com "Aa" e um selo verde de "certo".
  Media/logo.tga   128 px, o que o .toc usa (TGA sem compressão, 32 bits BGRA, origem embaixo à esquerda)
  Media/logo.png   128 px, o mesmo em PNG
  art/logo-512.png 512 px, para a imagem do projeto no CurseForge
Uso: python tools/make_logo.py
Também grava tools/logo_preview.png (64 px e 128 px lado a lado) para conferir.
"""
import pathlib
import struct

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
MEDIA = ROOT / "Chat-Translator-Output-Grammar-Correction" / "Media"

NAVY_TOP = (28, 44, 92)
NAVY_BOTTOM = (10, 18, 44)
GOLD = (233, 182, 58)
WHITE = (250, 250, 250)
INK = (24, 34, 70)
GREEN = (36, 170, 84)


def font(size):
    for name in ("ariblk.ttf", "arialbd.ttf", "DejaVuSans-Bold.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def render(size):
    S = 4 * size                      # desenha em 4x e reduz: bordas suaves
    u = S / 128                       # medidas em pixels de um ícone de 128
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

    # fundo: quadrado arredondado com degradê vertical e borda dourada
    grad = Image.new("RGBA", (S, S))
    gd = ImageDraw.Draw(grad)
    for y in range(S):
        t = y / (S - 1)
        c = tuple(int(NAVY_TOP[i] + (NAVY_BOTTOM[i] - NAVY_TOP[i]) * t) for i in range(3)) + (255,)
        gd.line([(0, y), (S, y)], fill=c)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([2 * u, 2 * u, S - 2 * u, S - 2 * u], radius=22 * u, fill=255)
    img.paste(grad, (0, 0), mask)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([2 * u, 2 * u, S - 2 * u, S - 2 * u], radius=22 * u, outline=GOLD, width=int(5 * u))

    # balão de chat
    d.rounded_rectangle([16 * u, 20 * u, 112 * u, 86 * u], radius=16 * u, fill=WHITE)
    d.polygon([(34 * u, 84 * u), (30 * u, 106 * u), (56 * u, 84 * u)], fill=WHITE)

    # "Aa" no balão
    f = font(int(46 * u))
    text = "Aa"
    box = d.textbbox((0, 0), text, font=f)
    tw, th = box[2] - box[0], box[3] - box[1]
    d.text((56 * u - tw / 2 - box[0], 53 * u - th / 2 - box[1]), text, font=f, fill=INK)

    # selo verde com "certo"
    cx, cy, r = 94 * u, 92 * u, 24 * u
    d.ellipse([cx - r - 3 * u, cy - r - 3 * u, cx + r + 3 * u, cy + r + 3 * u], fill=NAVY_BOTTOM)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=GREEN)
    d.line([(cx - 12 * u, cy + 1 * u), (cx - 3 * u, cy + 10 * u), (cx + 13 * u, cy - 9 * u)],
           fill=WHITE, width=int(7 * u), joint="curve")

    return img.resize((size, size), Image.LANCZOS)


def write_tga(img, path):
    w, h = img.size
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 8)
    rows = []
    px = img.load()
    for y in range(h - 1, -1, -1):    # origem embaixo à esquerda
        row = bytearray()
        for x in range(w):
            r, g, b, a = px[x, y]
            row += bytes((b, g, r, a))
        rows.append(bytes(row))
    path.write_bytes(header + b"".join(rows))


MEDIA.mkdir(parents=True, exist_ok=True)
(ROOT / "art").mkdir(exist_ok=True)
icon = render(128)
write_tga(icon, MEDIA / "logo.tga")
icon.save(MEDIA / "logo.png")
render(512).save(ROOT / "art" / "logo-512.png")
preview = Image.new("RGBA", (64 + 128 + 24, 136), (40, 40, 40, 255))
preview.paste(render(64), (8, 36), render(64))
preview.paste(icon, (80, 4), icon)
preview.save(ROOT / "tools" / "logo_preview.png")
print("gerado:", MEDIA / "logo.tga", MEDIA / "logo.png", ROOT / "art" / "logo-512.png")
