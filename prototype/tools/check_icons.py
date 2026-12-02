"""Contrôle des icônes de l'interface (lot 5 de la revue de lisibilité), d'après `design/icones_interface.json`.

    python prototype/tools/check_icons.py                      # ce qui manque, ce qui n'est pas au format
    python prototype/tools/check_icons.py --lot 5A             # un sous-lot seulement
    python prototype/tools/check_icons.py --planche sortie.png # planche de toutes les icônes livrées, à 1x et 4x sur le fond des panneaux

Code de sortie 0 quand toutes les icônes demandées sont présentes et au format. Format attendu : `design/Format_icones_interface.md`.
"""
import argparse
import json
import pathlib
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[2]
PANEL = (16, 41, 35)  # fond des panneaux
MINIMUM_CONTRAST = 3.0  # rapport de contraste du dessin avec ce fond (repère WCAG pour les éléments graphiques)


def luminance(color):
    parts = [value / 255 for value in color[:3]]
    parts = [value / 12.92 if value <= 0.03928 else ((value + 0.055) / 1.055) ** 2.4 for value in parts]
    return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]


def contrast(image):
    """Contraste des pixels les plus clairs du dessin (un quart d'entre eux) avec le fond des panneaux."""
    flat = Image.new("RGB", image.size, PANEL)
    flat.paste(image, (0, 0), image)
    opaque = [flat.getpixel((x, y)) for y in range(image.height) for x in range(image.width) if image.getpixel((x, y))[3] >= 128]
    if not opaque:
        return 0.0
    values = sorted((luminance(color) for color in opaque), reverse=True)
    values = values[:max(1, len(values) // 4)]
    ground = luminance(PANEL)
    bright = sum(values) / len(values)
    return (max(bright, ground) + 0.05) / (min(bright, ground) + 0.05)


def problems(path, size):
    image = Image.open(path)
    found = []
    if image.mode != "RGBA":
        found.append(f"mode {image.mode} au lieu de RGBA")
    image = image.convert("RGBA")
    if image.size != (size, size):
        found.append(f"{image.width}x{image.height} au lieu de {size}x{size}")
    box = image.getchannel("A").getbbox()
    if box is None:
        return found + ["image vide"]
    if max(box[2] - box[0], box[3] - box[1]) < size * 0.6:
        found.append(f"dessin de {box[2] - box[0]}x{box[3] - box[1]}, trop petit dans son cadre")
    if image.getchannel("A").getextrema()[0] > 0:
        found.append("fond non transparent")
    ratio = contrast(image)
    if ratio < MINIMUM_CONTRAST:
        found.append(f"contraste {ratio:.1f} avec le fond des panneaux (au moins {MINIMUM_CONTRAST:.0f})")
    return found


def expected(manifest, lot):
    for name, entry in manifest["icones"].items():
        if lot and entry["lot"] != lot:
            continue
        folder = ROOT / manifest["exceptions"].get(name, manifest["dossier"])
        for size in entry["tailles"]:
            yield name, entry["lot"], size, folder / f"{name}_{size}.png"


def sheet(files, output):
    cell, columns = 150, 8
    rows = (len(files) + columns - 1) // columns
    board = Image.new("RGB", (cell * columns, max(1, rows) * cell), PANEL)
    draw = ImageDraw.Draw(board)
    for index, (name, _, size, path) in enumerate(files):
        x, y = index % columns * cell, index // columns * cell
        image = Image.open(path).convert("RGBA")
        board.paste(image, (x + 6, y + 6), image)
        large = image.resize((min(96, image.width * 4), min(96, image.height * 4)), Image.NEAREST)
        board.paste(large, (x + 50, y + 6), large)
        draw.text((x + 6, y + 110), f"{name}\n{size} px", fill=(222, 219, 196))
    board.save(output)
    print(f"planche : {output} ({len(files)} images)")


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser()
    parser.add_argument("--lot", choices=["5A", "5B", "5C"])
    parser.add_argument("--planche")
    args = parser.parse_args()
    manifest = json.loads((ROOT / "design/icones_interface.json").read_text(encoding="utf-8"))
    files = list(expected(manifest, args.lot))
    missing, wrong, present = [], 0, []
    for entry in files:
        name, lot, size, path = entry
        if not path.exists():
            missing.append(f"{name}_{size}")
            continue
        present.append(entry)
        for text in problems(path, size):
            wrong += 1
            print(f"À REVOIR {path.name} : {text}")
    folder = ROOT / manifest["dossier"]
    known = {path.name for _, _, _, path in expected(manifest, None)}
    for path in sorted(folder.glob("*.png")) if folder.exists() else []:
        if path.name not in known:
            wrong += 1
            print(f"À REVOIR {path.name} : nom inconnu du manifeste")
    if missing:
        print(f"MANQUENT ({len(missing)}) : " + ", ".join(missing))
    if args.planche and present:
        sheet(present, args.planche)
    print(f"ICONES demandées={len(files)} livrées={len(present)} à revoir={wrong}")
    sys.exit(0 if not missing and not wrong else 1)


if __name__ == "__main__":
    main()
