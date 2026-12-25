"""Le même combat avec le fondu actuel, la chute courte et la chute complète. python geste_combat.py UNITE SORTIE DOSSIER [VERSIONS à refaire]
Éliminations imposées aux mêmes instants (--capture-kills) et mêmes tirages (--capture-seed), sur le bureau caché. Scènes réglées pour un attaquant de la Horde courant.
Pose chaque version dans la copie de travail, puis la retire. Images : DOSSIER/combat ; vidéos : DOSSIER/combat_x1.5.webm et combat_x2.webm."""
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

import commun as c

VERSIONS = [("retirer", "Actuel (0,15 s)"), ("courte", "Courte (0,25 s)"), ("complete", "Complète (0,8 s)")]
# mission, vague, début, fin, éliminations, cadre dans l'écran de 2560x1600, vitesses, titre
SCENES = {
    "marsh41play": (3, 13.6, 18., "14:0,15:2+4,16.4:0+1+3", (980, 290, 1780, 740), (1.5, 2.), "Mission 41, vague 3"),
    "volcano62play": (0, 14.6, 18.2, "15.1:0+1,16.3:1+2", (700, 290, 1500, 740), (1.5, 2.), "Mission 62, vague 1"),
}


def capture(dossier, camp, vit, lot, temps):
    o = dossier / camp / f"x{vit:g}" / f"l{lot}"
    o.mkdir(parents=True, exist_ok=True)
    for f in o.glob("*.png"):
        f.unlink()
    vague, _, _, morts = SCENES[camp][:4]
    p = subprocess.run([sys.executable, str(c.DEPOT / "prototype/tests/hidden_desktop.py"), str(c.GODOT), "--path", str(c.DEPOT / "prototype"), "--screen", "1", "--resolution", "2560x1600", "--",
                        f"--capture={o / 'w.png'}", "--capture-state=campaign_menu", "--capture-faction=alliance", f"--capture-campaign={camp}", "--capture-seed=1", "--capture-mountain-defence", f"--capture-kills={morts}",
                        "--capture-timeline=" + ",".join((f"{vague}:" if vague else "") + f"{t:.4f}" for t in temps)], capture_output=True, text=True, encoding="utf-8", errors="replace", creationflags=0x08000000)
    n = len(list(o.glob("w_*t*.png")))
    if n != len(temps) or "SCRIPT ERROR" in p.stdout + p.stderr:
        raise SystemExit(f"{o} : {n} images sur {len(temps)}\n" + (p.stdout + p.stderr)[-1500:])


def film(d, vit):
    import cv2
    police = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 24)
    v = cv2.VideoWriter(str(d / f"combat_x{vit:g}.webm"), cv2.VideoWriter_fourcc(*"VP90"), 60, (1600, 900))
    for camp, (*_, cadre, _, titre) in SCENES.items():
        I = [[f for l in sorted((d / "combat" / nom / camp / f"x{vit:g}").iterdir()) for f in sorted(l.glob("w_*t*.png"))] for nom, _ in VERSIONS]
        for tour in range(2):
            for ims in zip(*I):
                W = Image.new("RGB", (1600, 900), (9, 14, 16))
                t = ImageDraw.Draw(W)
                for k, (f, (_, nom)) in enumerate(zip(ims, VERSIONS)):
                    a = (k % 2 * 800, k // 2 * 450)
                    W.paste(Image.open(f).convert("RGB").crop(cadre), a)
                    t.text((a[0] + 14, a[1] + 8), nom, font=police, fill="white", stroke_width=3, stroke_fill="black")
                t.text((830, 480), f"Même combat, vitesse ×{vit:g}\n{titre}", font=police, fill="white")
                v.write(cv2.cvtColor(np.asarray(W), cv2.COLOR_RGB2BGR))
    v.release()


if __name__ == "__main__":
    unite, sortie, d = sys.argv[1], sys.argv[2], Path(sys.argv[3]).resolve()
    voulues = sys.argv[4].split(",") if len(sys.argv) > 4 else [n for n, _ in VERSIONS]
    for version in [n for n, _ in VERSIONS[::-1] if n in voulues]:  # finit par « retirer » : la copie de travail est rendue sans la chute
        r = subprocess.run([sys.executable, "-X", "utf8", "geste_installer.py", unite, sortie, version], cwd=c.ICI, capture_output=True, text=True, encoding="utf-8")
        print((r.stdout + r.stderr[-800:]).strip(), flush=True)
        if r.returncode:
            raise SystemExit(1)
        taches = []
        for camp, (_, a, b, _, _, vitesses, _) in SCENES.items():
            for vit in vitesses:
                T = [a + k * vit / 60 for k in range(int((b - a) * 60 / vit))]
                taches += [(d / "combat" / version, camp, vit, l, T[l * len(T) // 2:(l + 1) * len(T) // 2]) for l in range(2)]
        with ThreadPoolExecutor(6) as ex:
            for f in [ex.submit(capture, *t) for t in taches]:
                f.result()
        print("filmé", version, sum(len(t[4]) for t in taches), "images", flush=True)
    with ThreadPoolExecutor(2) as ex:
        list(ex.map(lambda v: film(d, v), (1.5, 2.)))
    print("VIDEOS ok")
