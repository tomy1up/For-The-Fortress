# Badge de volatilité de l'Alchimiste à l'impact (v0.284)

**Statut.** Décision du porteur du 1er décembre 2026 : « Oui, aligne-le », à la suite du badge du Marchand (`Badge_Marchand_v0283.md`).

| Unité | Départ du projectile | Badge avant | Badge en v0.284 |
| --- | --- | --- | --- |
| Alchimiste | 0,40 s | dès le tir (0 s) | à l'impact de la fiole (0,52 s) |
| Gobelin des braises | 0,40 s | à l'impact de la braise (0,52 s, ou 0,40 s à bout portant) | inchangé |

- Le badge arrive avec la perte de PV affichée. S'il est déjà visible, il le reste au tir suivant ; il n'apparaît pas sur un ennemi qui a explosé.
- **Rendu seulement** : la cible est toujours marquée dès le tir (80 dégâts autour d'elle si elle meurt dans les 4 s). Aucune règle ni valeur ne change.
- Les six unités qui posent un badge (marque, butin, volatilité) l'affichent maintenant au geste ou à l'impact, dans les deux factions.
- Code : `VOLATILE_DISPLAY_TYPES` (`valley_view.gd`) contient maintenant l'Alchimiste (39) et le Gobelin des braises (44).

## Contrôles

- Régression complète : 169 suites sur 169, 316 621 contrôles Godot, 17 tests Python. `test_shop_effects.gd` : l'ancien contrôle du badge immédiat est remplacé par cinq contrôles (instant d'arrivée, renouvellement, tir suivant, bout portant, ennemi déjà explosé).
- **Combat inchangé** : 104 parties complètes identiques à la v0.283 ; `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 249 conformes au premier passage. Les deux autres sont une série du Paladin (mission 171), sans rapport : sa respiration suit le temps réel et se décalait sous la charge des contrôles lancés en parallèle. Rejouée seule, elle est conforme trois fois sur trois. Aucune référence renouvelée.
- Gestes de l'Alchimiste et du Gobelin des braises regardés image par image dans une partie.
- Aucun essai en jeu par le porteur à ce stade.

## Constaté, non touché

- Le repère de ralentissement au sol du Mage de givre et du Chaman des marais apparaît encore dès le tir, dans les deux factions ; celui du Paladin attend l'impact. Aligné en v0.285 (`Ralentissement_impact_v0285.md`).
