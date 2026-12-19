# Prototype v0.331 — Gestes de tir, silhouettes lissées et décor volcanique

**Deux gestes de tir**
- Le Rôdeur elfe lâche sa flèche, en reprend une au carquois et réarme.
- Le Mousquetaire nain tire avec un éclair, du recul et de la fumée.
- Le tir part au même instant qu'avant.

**Sur le plateau**
- Les contours de tous les défenseurs et des attaquants des deux factions sont plus réguliers à taille de jeu.
- Mission 67 : les basaltes forment deux amas. Mission 75 : les fumerolles entourent le premier coude.

**Aucune règle ni valeur de jeu ne change.**

Dessins de Codex, intégrés à la demande du porteur le 19 décembre 2026. Habillage de prototype à confirmer. Fiche : `design/Lots_Codex_v0331.md`.

## Contrôles

- **régression complète** : 214 suites sur 214, 2 199 067 contrôles Godot, 17 tests Python. Un premier passage avait échoué sur des contrôles Python de l'exporteur, à cause d'un réglage d'encodage du lancement ; le test n'en dépend plus et toute la régression a été relancée ;
- **défauts introduits exprès** : 9 détectés sur 9 par le nouveau `test_visuals_v331.gd`, témoin sans défaut propre ;
- **ancien test adapté** : `test_visuals_v282.gd` exigeait que l'Arbalète lourde ne soit pas lissée ; il exige maintenant l'inverse ;
- **paquet** : 1 050 cas sans erreur, 1 239 contrôles de sources. Sur 1 049 captures comparées à la v0.330, 471 sont identiques, 490 ne diffèrent que par le numéro de version et 88 montrent des écarts sur le plateau. Les principales ont été agrandies et regardées : silhouettes lissées et décor des missions 67 et 75 ;
- **régression visuelle** sur l'export, bureau caché : 251 captures, dont 84 changées par ces lots, toutes sur le plateau. Les 47 scènes concernées (111 images de référence) ont été mises à jour, puis les 251 captures recomparées : aucun écart.

## Limites

- Le lissage rend les petits attaquants un peu moins contrastés : à juger en jeu.
- Sur une cible presque à la verticale, ces deux défenseurs tirent encore dans une pose horizontale.
- Aucun essai en jeu par le porteur à ce stade.
