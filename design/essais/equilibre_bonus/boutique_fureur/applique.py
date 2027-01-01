"""Écrit les valeurs de `valeurs.json` dans une copie du jeu : `python applique.py <dossier du prototype>`. Fiche, carte et spécialisations par `tune_shop.py` ; celles du Traqueur, hors recettes, baissent dans la même proportion ; le texte du Totem suit sa marque."""
import json, pathlib, subprocess, sys
H = pathlib.Path(__file__).resolve().parent; P = pathlib.Path(sys.argv[1]).resolve(); subprocess.run([sys.executable, "-X", "utf8", str(P / "tools/tune_shop.py"), str(H / "valeurs.json")], check=True)
p = P / "scripts/shop_catalogue.gd"; t = p.read_bytes().decode("utf-8")
for a, b in (('au détriment du rebond.","damage":42.5,"secondary_damage":6.5}', 'au détriment du rebond.","damage":29.75,"secondary_damage":4.55}'), ('impact principal réduit.","damage":30.0,"secondary_damage":9.2,', 'impact principal réduit.","damage":21.0,"secondary_damage":6.44,'),
             ('Les autres défenseurs infligent +55 % à la cible marquée 4 s, mais il ne blesse presque pas.', 'Les autres défenseurs infligent +20 % à la cible marquée 4 s, mais il ne blesse presque pas.')):
    assert t.count(a) == 1 or t.count(b) == 1, a; t = t.replace(a, b)
p.write_bytes(t.encode("utf-8"))
