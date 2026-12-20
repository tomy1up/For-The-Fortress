# Prototype v0.332 — États lisibles dans les vagues denses

**En combat**
- Quand les ennemis se suivent de près, leurs états (marque, pillage, volatilité) se placent contre leur barre de vie et ne recouvrent plus ceux du voisin.
- Chaque état a un signe simple : losange rose, pièce dorée, éclat orange.
- Survoler un ennemi dans un groupe encadre ses états en doré. Les états voisins qui gêneraient s'effacent le temps du survol.
- La rangée laisse visible la jauge de bouclier.

Un ennemi isolé garde ses grands symboles. **Aucune règle ni valeur de jeu ne change.**

Maquettes de Codex, intégrées à la demande du porteur le 20 décembre 2026. Dimensions et seuils de prototype à confirmer. Fiche : `design/Etats_vagues_denses_v0332.md`.

## Contrôles

- **régression complète** : 215 suites sur 215, 2 199 200 contrôles Godot, 17 tests Python ;
- **défauts introduits exprès** : 14 détectés sur 14 par le nouveau `test_visuals_v332.gd` (133 contrôles), témoin sans défaut propre ;
- **paquet** : 1 239 contrôles de sources sans erreur. Sur 1 049 captures comparées à la v0.331, 487 sont identiques, 558 ne diffèrent que par le numéro de version et 4 par l'instant d'une animation. Rejouées, ces quatre captures varient aussi d'un passage à l'autre d'une même version ;
- **vagues serrées** : ces captures ne contiennent pas de groupe dense portant des états. Ils ont été contrôlés à part, sur les sources, avec des états imposés : vague serrée, boucliers, survol et confluent de la mission 70, dans les deux factions, puis en mouvement sur 12 images par faction ;
- **régression visuelle** sur l'export, bureau caché : 251 captures, aucun écart.

## Limites

- Deux ennemis presque superposés au croisement de deux voies peuvent encore se masquer ; le survol les départage.
- Les signes sont petits : à juger en jeu.
- Aucun essai en jeu par le porteur à ce stade.
