"""Gera o logo do addon: o logo do Chat-Translator com uma faixa "GRAMMAR" (verde do "certo"), para o jogador
reconhecer que é um complemento dele.
  Media/logo.tga   128 px, o que o .toc usa (formato que o WoW sempre aceitou)
  Media/logo.png   128 px, o mesmo em PNG
  art/logo-512.png 512 px, para a imagem do projeto no CurseForge
Uso: python tools/make_logo.py <pasta do ChatTranslator-0.9.5>
Também grava tools/logo_preview.png (64 px e 128 px lado a lado) para conferir.
O arquivo sai no mesmo formato do original: TGA sem compressão, 32 bits BGRA, origem embaixo à esquerda.
"""
import pathlib
import struct
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = pathlib.Path(sys.argv[1]) / "ChatTranslator" / "Media" / "logo.tga"
OUT = ROOT / "Chat-Translator-Output-Grammar-Correction" / "Media" / "logo.tga"

BORDER = (36, 170, 84, 255)     # verde do "certo" (borda)
FILL = (12, 24, 52, 255)        # azul-escuro
TEXT = (255, 255, 255, 255)     # branco

original = Image.open(SRC).convert("RGBA")


def render(size):
    """O logo no tamanho pedido: o original redimensionado e a faixa desenhada nesse tamanho (fica nítida)."""
    base = original if size == original.size[0] else original.resize((size, size), Image.LANCZOS)
    W = H = size
    u = size / 128                  # medidas abaixo estão em pixels de um ícone de 128
    S = 4                           # desenha 4x maior e reduz: bordas suaves
    layer = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    k = u * S
    x0, y0, x1, y1 = 7 * k, 91 * k, W * S - 7 * k, 121 * k
    d.rounded_rectangle((x0, y0, x1, y1), radius=7 * k, fill=BORDER)
    pad = 3 * k
    d.rounded_rectangle((x0 + pad, y0 + pad, x1 - pad, y1 - pad), radius=5 * k, fill=FILL)
    text = "GRAMMAR"
    fsize = int(40 * k)
    while True:                     # a maior fonte que cabe na faixa
        font = ImageFont.truetype("C:/Windows/Fonts/ariblk.ttf", fsize)
        l, t, r, b = d.textbbox((0, 0), text, font=font)
        if r - l <= (x1 - x0) - 10 * k and b - t <= (y1 - y0) - 10 * k:
            break
        fsize -= S
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    d.text((cx - (r - l) / 2 - l, cy - (b - t) / 2 - t), text, font=font, fill=TEXT)
    out = base.copy()
    out.alpha_composite(layer.resize((W, H), Image.LANCZOS))
    return out


out = render(original.size[0])
W, H = out.size

# PNG do mesmo tamanho, ao lado do TGA, e um PNG grande para a imagem do projeto no CurseForge
OUT.parent.mkdir(parents=True, exist_ok=True)
out.save(OUT.with_suffix(".png"))
print("gerado:", OUT.with_suffix(".png"))
big = ROOT / "art" / "logo-512.png"
big.parent.mkdir(exist_ok=True)
render(512).save(big)
print("gerado:", big)

# TGA como o original: tipo 2, 32 bpp, descritor 8 (8 bits de alfa, origem embaixo à esquerda)
header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, W, H, 32, 8)
rows = []
px = out.load()
for y in range(H - 1, -1, -1):
    row = bytearray()
    for x in range(W):
        r_, g_, b_, a_ = px[x, y]
        row += bytes((b_, g_, r_, a_))
    rows.append(bytes(row))
OUT.write_bytes(header + b"".join(rows))
print("gerado:", OUT)

# pré-visualização: 64 px (tamanho real na lista de AddOns) e 128 px, sobre fundo cinza
prev = Image.new("RGBA", (64 + 128 + 30, 138), (60, 60, 60, 255))
prev.alpha_composite(out.resize((64, 64), Image.LANCZOS), (5, 37))
prev.alpha_composite(out, (64 + 20, 5))
prev.save(ROOT / "tools" / "logo_preview.png")
