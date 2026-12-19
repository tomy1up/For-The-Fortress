"""Convert a keyed or transparent PNG to grounded, fixed-size animation cells."""
import argparse
import json
import math
from pathlib import Path
import re

import cv2
import numpy as np
from PIL import Image, ImageDraw


def parse_bool(value):
    if value.lower() in ("1", "true", "yes"):
        return True
    if value.lower() in ("0", "false", "no"):
        return False
    raise argparse.ArgumentTypeError("true or false")


def unkey(image):
    rgba = np.asarray(image.convert("RGBA")).copy()
    if np.any(rgba[:, :, 3] == 0):
        return rgba
    rgb = rgba[:, :, :3].astype(np.float32)
    border = np.concatenate((rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]))
    key = min(([0, 255, 0], [255, 0, 255]),
              key=lambda k: np.median(np.max(abs(border - k), axis=1)))
    if np.median(np.max(abs(border - key), axis=1)) > 30:
        raise ValueError("Expected transparent, green or magenta background")
    r, g, b = rgb.transpose(2, 0, 1)
    excess = g - np.maximum(r, b) if key[1] else np.minimum(r, b) - g
    bg = (excess >= 245).astype(np.uint8)
    edge = cv2.dilate(bg, np.ones((5, 5), np.uint8)) > 0
    spill = np.where(edge, np.clip(excess / 255, 0, 1), 0)
    spill[bg > 0] = 1
    alpha = 1 - spill
    color = (rgb - spill[..., None] * key) / np.maximum(alpha[..., None], 1e-6)
    rgba[:, :, :3] = np.clip(np.rint(color), 0, 255)
    rgba[:, :, 3] = np.rint(alpha * 255)
    return rgba


def sprites(rgba, grid, origin=None):
    mask = (rgba[:, :, 3] >= 16).astype(np.uint8)
    h, w = mask.shape
    if grid:
        cols, rows = map(int, grid.split("x"))
        if not (0 < cols <= w and 0 < rows <= h):
            raise ValueError("Invalid grid")
        for j in range(rows):
            for i in range(cols):
                cell = rgba[j*h//rows:(j+1)*h//rows, i*w//cols:(i+1)*w//cols]
                x, y, cw, ch = cv2.boundingRect((cell[:, :, 3] >= 16).astype(np.uint8))
                if not cw:
                    raise ValueError(f"Empty cell {i},{j}")
                if origin is None:
                    yield cell[y:y+ch, x:x+cw]
                else:
                    # Keep the original registration across support-foot changes.
                    ox, oy = origin
                    if not (0 < ox < cell.shape[1] and 0 < oy <= cell.shape[0]):
                        raise ValueError("Origin outside cell")
                    if y + ch > oy or w % cols or h % rows:
                        raise ValueError("Use equal cells and place origin below all visible pixels")
                    half = max(ox, cell.shape[1]-ox)
                    yield np.pad(cell[:oy], ((0, 0), (half-ox, half+ox-cell.shape[1]), (0, 0)))
        return
    contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    boxes = sorted((cv2.boundingRect(c) for c in contours if cv2.contourArea(c) >= 4),
                   key=lambda a: (a[1], a[0]))
    while boxes:
        _, top, _, height = boxes[0]
        row = [box for box in boxes if box[1] < top + height * .6]
        boxes = boxes[len(row):]
        for x, y, cw, ch in sorted(row):
            yield rgba[y:y+ch, x:x+cw]


def normalize(cells, target, fixed=False):
    if not cells:
        raise ValueError("No sprites")
    scale = target / max(len(c) for c in cells)
    offsets = []
    for c in cells:
        if fixed:
            offsets.append(c.shape[1] / 2)
            continue
        # Use the contact strip, excluding the weapon and outstretched hands.
        xs = np.where(c[-max(1, round(len(c)*.035)):, :, 3] >= 16)[1]
        offsets.append((int(xs.min()) + int(xs.max()) + 1) / 2)
    half = math.ceil(max(max(x, c.shape[1]-x) for c, x in zip(cells, offsets))*scale)+1
    frames = []
    for c, x in zip(cells, offsets):
        size = tuple(max(1, round(n*scale)) for n in c.shape[1::-1])
        im = Image.fromarray(c).resize(size, Image.Resampling.LANCZOS)
        frame = Image.new("RGBA", (2*half, target))
        frame.paste(im, (half-round(x*scale), target-im.height))
        frames.append(frame)
    return frames


def export(args, frames):
    folder = args.output_dir / args.unit_name
    folder.mkdir(parents=True, exist_ok=True)
    name = args.anim_name
    w, h = frames[0].size
    n = len(frames)
    sheet = Image.new("RGBA", (w*n, h))
    checker = Image.new("RGB", (w, h), "#36474b")
    draw = ImageDraw.Draw(checker)
    for y in range(0, h, 12):
        for x in range(0, w, 12):
            if (x//12 + y//12) % 2:
                draw.rectangle((x, y, x+11, y+11), fill="#526367")
    cols = min(8, math.ceil(math.sqrt(n)))
    contact = Image.new("RGB", (cols*w, math.ceil(n/cols)*h), "#263739")
    preview = []
    for i, frame in enumerate(frames):
        frame.save(folder / f"{name}_{i:02}.png")
        sheet.paste(frame, (i*w, 0))
        tile = checker.copy()
        tile.paste(frame, mask=frame.getchannel("A"))
        contact.paste(tile, (i%cols*w, i//cols*h))
        preview.append(tile)
    sheet.save(folder / f"{name}_sheet.png")
    contact.save(folder / f"{name}_contact.png")
    ticks = [round(i*100/args.fps) for i in range(n+1)]
    preview[0].save(folder / f"{name}_preview.gif", save_all=True,
                    append_images=preview[1:], optimize=False,
                    duration=[10*max(1,b-a) for a,b in zip(ticks,ticks[1:])],
                    **({"loop": 0} if args.loop else {}))
    data = dict(animation=name, frame_width=w, frame_height=h, frame_count=n,
                fps=args.fps, loop=args.loop, anchor=[w//2, h], sheet=f"{name}_sheet.png")
    (folder / f"{name}_metadata.json").write_text(json.dumps(data, indent=2)+"\n", encoding="utf8")
    print(f"{folder} / {name}: {n} x {w}x{h} @ {args.fps} fps")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--output_dir", type=Path, required=True)
    parser.add_argument("--unit_name", required=True)
    parser.add_argument("--anim_name", required=True)
    parser.add_argument("--fps", type=float, default=12)
    parser.add_argument("--loop", type=parse_bool, nargs="?", const=True, default=True)
    parser.add_argument("--target_height", type=int, default=256)
    parser.add_argument("--grid", help="columnsxrows for detached elements, e.g. 10x6")
    parser.add_argument("--origin", nargs=2, type=int, metavar=("X", "Y"),
                        help="shared ground point within already registered grid cells")
    args = parser.parse_args()
    if args.origin and not args.grid:
        parser.error("--origin requires --grid")
    if not all(re.fullmatch(r"[a-zA-Z0-9_-]+", v) for v in (args.unit_name, args.anim_name)):
        parser.error("Use letters, digits, underscores or hyphens")
    if not 0 < args.fps <= 1000 or args.target_height < 1:
        parser.error("Invalid fps or target_height")
    try:
        with Image.open(args.input) as im:
            cells = list(sprites(unkey(im), args.grid, args.origin))
        export(args, normalize(cells, args.target_height, bool(args.origin)))
    except (ValueError, OSError) as exc:
        parser.error(str(exc))


if __name__ == "__main__":
    main()
