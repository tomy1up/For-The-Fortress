# Gestes de tir, silhouettes lissées et décor volcanique (v0.331)

**Statut.** Lots livrés par Codex sur `art/codex` du 14 au 19 décembre 2026. Le porteur a demandé leur fusion le 19 décembre 2026 (« Oui, fusionner »). Codex les intègre avec un accord de principe, sous réserve des retours du porteur : le rendu reste un habillage de prototype à confirmer.

**Aucune règle ni valeur de jeu ne change.**

## Ce qui change à l'écran

Sur chaque planche de tir, les lignes alternent v0.330 puis v0.331, à 0,02, 0,15, 0,30 et 0,45 s après le tir.

![Rôdeur elfe](essais/lots_codex_v0331/Rodeur.png)

- **Rôdeur elfe** : 20 poses sur 0,60 s. Il lâche la flèche, en prend une autre au carquois, réarme et revient en garde.

![Mousquetaire nain](essais/lots_codex_v0331/Mousquetaire.png)

- **Mousquetaire nain** : 16 poses sur 0,48 s. Éclair à la bouche, recul, fumée, retour en garde.
- **Départ du tir** : toujours immédiat pour les deux, comme avant.
- **Silhouettes lissées** : toutes les planches des défenseurs et des attaquants de faction (206 avec Gueule-de-Vase, l'Aigle et le Revenant) sont réduites avec leurs mipmaps. Les contours scintillent moins ; poses, tailles et instants sont inchangés.

![Missions 67 et 75](essais/lots_codex_v0331/Missions_67_75.png)

- **Mission 67** : les basaltes forment deux amas. **Mission 75** : les fumerolles se regroupent près du premier coude. Les routes et les emplacements ne bougent pas.

## Correction d'intégration

Dans la planche livrée, les bottes du Mousquetaire tombaient 9 px à droite du centre de l'emplacement : il aurait sauté d'un bord à l'autre en se retournant. L'appui passe de x = 126 à 181,5 dans `animation.json`, et le départ du tir de (43 ; −31) à (34 ; −30) dans `shop_art.gd`, pour rester à la bouche du canon. Aucun dessin n'est modifié.

## Ce qui reste hors du jeu

- **Études à quatre orientations fixes** et nouvelle marche du Guerrier orc : Codex demande de conserver les marches actuelles.
- **Scène modèle** `scenes/units/unit_template.tscn`, `scripts/units/` et `tools/animation_pipeline/` : atelier avec ses propres dégâts de démonstration. Ni chargé par le jeu, ni présent dans le paquet Windows.

## Limites

- Le lissage rend les petits attaquants un peu moins contrastés : à juger en jeu par le porteur.
- Sur une cible presque à la verticale, le Rôdeur et le Mousquetaire tirent encore dans une pose horizontale. Codex propose des variantes inclinées, à dessiner.
- Codex note que ces deux gestes restent sous sa cible de 120 poses.
- Aucun essai en jeu par le porteur à ce stade.

## Contrôles

- **régression complète** : 214 suites sur 214, 2 199 067 contrôles Godot, 17 tests Python. Un premier passage avait échoué sur des contrôles Python de l'exporteur, à cause d'un réglage d'encodage du lancement ; le test n'en dépend plus et toute la régression a été relancée ;
- **défauts introduits exprès** : 9 détectés sur 9 par le nouveau `test_visuals_v331.gd`, témoin sans défaut propre ;
- **ancien test adapté** : `test_visuals_v282.gd` exigeait que l'Arbalète lourde ne soit pas lissée ; il exige maintenant l'inverse ;
- **paquet** : 1 050 cas sans erreur, 1 239 contrôles de sources. Sur 1 049 captures comparées à la v0.330, 471 sont identiques, 490 ne diffèrent que par le numéro de version et 88 montrent des écarts sur le plateau. Les principales ont été agrandies et regardées : silhouettes lissées et décor des missions 67 et 75 ;
- **régression visuelle** sur l'export, bureau caché : 251 captures, dont 84 changées par ces lots, toutes sur le plateau. Les 47 scènes concernées (111 images de référence) ont été mises à jour, puis les 251 captures recomparées : aucun écart.
