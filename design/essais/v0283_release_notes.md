# Prototype v0.283 — Badge du Marchand à l'impact

| Unité | Départ du projectile | Badge avant | Badge en v0.283 |
| --- | --- | --- | --- |
| Marchand mercenaire | 0,40 s | dès le tir (0 s) | à l'impact de la pièce (0,52 s) |
| Pillard gobelin | 0,36 s | à l'impact du jeton (0,48 s, ou 0,36 s à bout portant) | inchangé |

- Le badge arrive avec la perte de PV affichée. S'il est déjà visible, il le reste au tir suivant.
- **Rendu seulement** : le pillage prend toujours effet dès le tir, +120 % d'or si l'ennemi est éliminé dans les 4 s. Aucune règle ni valeur ne change.

Fiche : `design/Badge_Marchand_v0283.md`.

## Contrôles

- Régression complète : 169 suites sur 169, 316 617 contrôles Godot, 17 tests Python. `test_shop_effects.gd` : l'ancien contrôle du badge immédiat est remplacé par quatre contrôles (instant d'arrivée, renouvellement, tir suivant, bout portant) et celui des deux tirs sur la même cible est adapté.
- **Combat inchangé** : 104 parties complètes identiques à la v0.282 ; `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 249 conformes ; les deux autres sont celles du Marchand (badge absent avant l'arrivée de la pièce), regardées, références renouvelées puis recontrôlées. Une série héroïque a demandé un second essai, réussi (écart à la limite du seuil).
- Gestes du Marchand et du Pillard regardés image par image dans une partie.
- Aucun essai en jeu par le porteur à ce stade.
