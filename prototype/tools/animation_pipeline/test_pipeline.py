"""Run the importer twice and exercise the scene in a disposable project."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

from PIL import Image, ImageDraw

import process_spritesheet as pipeline


HERE = Path(__file__).resolve().parent


def run(lab, godot):
    for sub in ("scripts/units", "scenes/units"):
        shutil.copytree(HERE.parents[1] / sub, lab / sub)
    tools = lab / "tools/animation_pipeline"
    tools.mkdir(parents=True)
    shutil.copy(HERE / "godot_importer.gd", tools)
    shutil.copy(HERE / "smoke.gd.txt", lab / "smoke.gd")
    (lab / "project.godot").write_text("config_version=5\n")
    for key in [(0, 255, 0), (255, 0, 255)]:
        image = Image.new("RGB", (96, 80), key)
        draw = ImageDraw.Draw(image)
        for i, (x, y) in enumerate([(5, 6), (55, 4), (4, 50), (56, 48)]):
            draw.rectangle((x, y, x+16, y+22), (50+i*15, 60, 90))
            draw.line((x, y, x+16, y), tuple(n//2 for n in key))
        cells = list(pipeline.sprites(pipeline.unkey(image), None))
        assert [int(a[2, 2, 0]) for a in cells] == [50, 65, 80, 95]
        assert all(max(a[0, 0, :3]) == 0 and a[0, 0, 3] == 128 for a in cells)
        fixed = pipeline.normalize(list(pipeline.sprites(pipeline.unkey(image), "2x2", (24, 40))), 40, True)
        assert fixed[0].getbbox()[0] - fixed[2].getbbox()[0] == 1
        image.save(lab / "key.png")
        for action in ("idle", "walk", "attack", "death"):
            clip = action + ("_se" if key[1] else "_ne")
            loop = action in ("idle", "walk")
            subprocess.run([sys.executable, HERE / "process_spritesheet.py",
                            "--input", "key.png", "--output_dir", "assets/units",
                            "--unit_name", "demo", "--anim_name", clip,
                            "--target_height", "48", "--loop", str(loop)], cwd=lab, check=True)
            folder = lab / "assets/units/demo"
            with Image.open(folder / f"{clip}_preview.gif") as preview:
                assert preview.n_frames == 4 and ("loop" in preview.info) == loop
            with Image.open(folder / f"{clip}_sheet.png") as sheet:
                assert sheet.size == (152, 48)
            assert (folder / f"{clip}_contact.png").exists()
    for flags in (["--import"], ["--fixed-fps", "60", "--quit-after", "200", "--script", "res://smoke.gd"]):
        result = subprocess.run([godot, "--headless", "--path", lab, *flags], timeout=90,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                encoding="utf-8", errors="replace")
        if result.returncode or "ERROR:" in result.stdout or ("--script" in flags and "ISO OK" not in result.stdout):
            raise RuntimeError(result.stdout)
    print("ISO OK")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--godot", default="godot")
    with TemporaryDirectory(prefix="iso_td_") as tmp:
        run(Path(tmp), parser.parse_args().godot)
