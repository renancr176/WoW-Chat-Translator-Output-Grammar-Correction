"""Gera o .zip do addon para o CurseForge (ou para instalar à mão).
O zip contém só a pasta do addon (a que tem o .toc), como o CurseForge e o WoW esperam.
Uso: python build.py
"""
import pathlib
import re
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent
NAME = "Chat-Translator-Output-Grammar-Correction"
ADDON = ROOT / NAME

toc = (ADDON / f"{NAME}.toc").read_text(encoding="utf-8")
version = re.search(r"^## Version:\s*(\S+)", toc, re.M).group(1)

dist = ROOT / "dist"
dist.mkdir(exist_ok=True)
out = dist / f"{NAME}-{version}.zip"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for path in sorted(ADDON.rglob("*")):
        if path.is_file():
            z.write(path, pathlib.Path(NAME) / path.relative_to(ADDON))
            print("  +", path.relative_to(ROOT))
print(f"gerado: {out}")
