# Repère de ralentissement à l'impact (v0.285)

**Statut.** Décision du porteur du 1er décembre 2026 : « Oui, aligne-les », à la suite des badges du Marchand et de l'Alchimiste (v0.283 et v0.284).

| Unité | Départ du projectile | Givre au sol avant | Givre au sol en v0.285 |
| --- | --- | --- | --- |
| Mage de givre | 0,36 s | dès le tir (0 s) | à l'impact (0,48 s) |
| Chaman des marais | 0,40 s | dès le tir (0 s) | à l'impact (0,52 s) |
| Paladin du Rempart | 0,46 s | à l'impact (0,63 s) | inchangé |

- Le repère arrive avec la perte de PV affichée. S'il est déjà visible, il le reste au tir suivant ; deux tirs rapprochés l'affichent à la première arrivée.
- Un ralentissement qui ne vient pas d'un de ces tirs (Chausse-trappes, Temps suspendu, entrée de la carte) s'affiche aussitôt, comme avant.
- **Rendu seulement** : le modèle ralentit toujours l'ennemi dès le tir. Aucune règle ni valeur ne change.
- Code : `slow_display_pending` et `SLOW_DISPLAY_TYPES` (`valley_view.gd`) remplacent la règle propre au Paladin.

## Contrôles

- Régression complète : 170 suites sur 170, 316 735 contrôles Godot, 17 tests Python. Nouveau test `test_slow_display_v285.gd` (114 contrôles) : règle des trois unités (attente, arrivée, renouvellement, tirs rapprochés, pièges, entrée de carte), une partie avec chacune des deux unités (jamais en avance, jamais en retard, aucun clignotement), et aucune autre unité entravante oubliée.
- **Combat inchangé** : 104 parties complètes identiques à la v0.284 ; `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 249 conformes ; les deux autres sont celles du Chaman des marais (givre absent avant l'arrivée du feu follet), regardées, références renouvelées puis recontrôlées.
- Gestes du Mage de givre et du Chaman des marais regardés image par image dans une partie.
- Aucun essai en jeu par le porteur à ce stade.

## Limite

- L'ennemi ralentit dès le tir dans le combat : pendant le geste, il avance déjà moins vite alors que le givre n'est pas encore affiché. C'était déjà le cas pour le Paladin. L'aligner changerait les règles.
