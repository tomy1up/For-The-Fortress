"""Combat filmé d'affilée, à la vitesse minimale ×1,5, lots en parallèle. python film_long.py DOSSIER CAMPAGNE FACTION VAGUE DEBUT SECONDES [LOTS]
Écrit les images dans DOSSIER/CAMPAGNE/l0…"""
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import commun as c

D, camp, fac, vague, t0, sec = sys.argv[1:7]; L = int(sys.argv[7]) if len(sys.argv) > 7 else 5
n = int(float(sec) * 60)
T = [(k, float(t0) + k * 1.5 / 60) for k in range(n)]
def lot(l):
    o = f"{D}/{camp}/l{l}"; os.makedirs(o, exist_ok=True); [os.remove(f"{o}/{f}") for f in os.listdir(o) if f.endswith(".png")]
    q = T[l * n // L:(l + 1) * n // L]
    p = subprocess.run([sys.executable, str(c.DEPOT / "prototype/tests/hidden_desktop.py"), str(c.GODOT), "--path", str(c.DEPOT / "prototype"), "--screen", "1", "--resolution", "2560x1600", "--", f"--capture={o}/w.png", "--capture-state=campaign_menu", f"--capture-faction={fac}", f"--capture-campaign={camp}", "--capture-mountain-defence", "--capture-timeline=" + ",".join(f"{vague}:{t:.4f}" for _, t in q)], capture_output=True, text=True, encoding="utf-8", errors="replace", creationflags=0x08000000)
    return len([f for f in os.listdir(o) if "_t" in f]), len(q), "ERROR" in p.stdout + p.stderr
with ThreadPoolExecutor(L) as e: print(camp, list(e.map(lot, range(L))))
