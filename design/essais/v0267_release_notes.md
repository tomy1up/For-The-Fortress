# Prototype v0.267 — Héroïque : encart et fiche des nouveautés

Choix du porteur du 28 novembre 2026 : mieux annoncer ce qui attend le joueur en Héroïque. Mise en page de prototype à confirmer.

## Ce qui change

- Dans l'onglet **Héroïque** de l'écran de campagne, un encart à droite du chemin des missions montre :
  - les pictogrammes des traits possibles des champions (effet au survol) ;
  - le nombre de bonus héroïques débloqués ;
  - les nouveautés du chapitre (nouveau trait, nouveau bonus, rappels, troisième choix héroïque, champions à deux traits).
- **« Voir le détail »** ouvre une fiche complète du chapitre : chaque trait avec son effet, chaque bonus héroïque débloqué avec son effet, les nouveautés marquées « NOUVEAU ».
- Rien ne change dans l'onglet Normal ni en combat.

Fiche : `design/Ecran_Heroique_v0267.md`.

## Contrôles

- Régression complète : 156 suites sur 156, 266 868 contrôles Godot, 17 tests Python. Nouvelle suite `test_heroic_overview.gd` (29 contrôles, deux factions).
- Paquet Windows vérifié : 1 050 cas et 702 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Captures inspectées, depuis les sources puis le jeu exporté : encart des chapitres 3, 11 et 20, fiche des chapitres 3, 11 et 20. Une première capture montrait des effets de bonus trop longs, qui débordaient du panneau : la fiche affiche désormais l'effet court et la portée, avec la description complète au survol.
