---
name: verify
description: Voir For the Fortress! fonctionner pour de vrai après un changement - captures du jeu sur un bureau caché, parties en combat, régression visuelle. À utiliser pour lancer le jeu, prendre une capture ou vérifier un changement visible, au-delà des tests.
---

# Vérifier dans le jeu

Le porteur utilise ce PC pendant le travail : aucune fenêtre du jeu ne doit s'ouvrir chez lui. Tout lancement passe par `prototype/tests/hidden_desktop.py` ; un hook refuse les autres. S'il demande à voir le jeu, préfixer la commande par `FORTRESS_VISIBLE=1` : sa confirmation lui est alors demandée.

## Choisir le contrôle

- **Règle ou calcul** : `python prototype/tests/run_regression.py --test <suite>.gd`.
- **Écran ou plateau** : capture, ci-dessous.
- **Animation, effet, projectile** : suite d'images avec `--capture-timeline=<instants>`, mode d'emploi dans `design/Captures_en_combat.md`, aux vitesses ×1,5 (minimum du jeu) et ×2.
- **Effet de bord visuel** : `python prototype/tests/visual_regression.py [--only NOM] [--group GROUPE]` (caché par défaut ; détails dans `design/Regression_visuelle.md`).

## Capturer

Depuis les sources, ou en remplaçant Godot par le `For_the_Fortress.exe` d'un paquet vérifié :

```
python prototype/tests/hidden_desktop.py "C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe" --path prototype --screen 1 -- "--capture=<chemin absolu>.png" --capture-state=campaign_menu --capture-faction=alliance --capture-campaign=marsh44play --capture-mountain-defence
```

- `--capture-campaign` : `marsh<N>play` pour les marais, `mountain<N>play` pour les Ardoises. Les autres états et options sont lus dans `prototype/scripts/main.gd` (chercher `--capture`).
- Ne pas ajouter `--minimized` : une fenêtre réduite peut ne jamais enregistrer l'image.
- Écrire les images dans le scratchpad ou `dist/`.

## Juger

Ouvrir l'image avec Read et la regarder ; un fichier créé ne prouve rien. Contrôler à taille de jeu, dans les deux factions, avec un recouvrement dans les deux sens de profondeur pour tout élément du plateau. Essayer aussi un cas limite : vague dense, texte le plus long, état vide, bouton inactif.

Arrêter un jeu bloqué que l'on a lancé par son numéro de processus, pas par son nom : le porteur joue peut-être.

Rapporter ce qui a été regardé, les nombres obtenus et ce qui n'a pas été vérifié.
