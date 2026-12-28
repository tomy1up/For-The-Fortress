# Prototype v0.350 — Le Gué, chouette et miniatures

**La chouette de pierre est dans l'axe du mur**
- Dans les missions 1 à 20, la chouette sculptée suit maintenant la pente de la falaise : tête, sourcils et flanc de pierre. La v0.348 était sortie avec une version plus ancienne, vue de face.

**Des miniatures en relief**
- Dans le menu de campagne, la fiche des missions 1 à 20 montre le plateau en relief, avec la silhouette de la carte.
- Le détail des bonus en combat montre la même miniature. La zone d'effet et les repères des défenseurs restent visibles.
- Les miniatures des autres biomes ne changent pas.

**Aucune règle ni valeur de jeu ne change.**

Chouette corrigée par Codex, retour du porteur du 28 décembre 2026. Miniatures demandées par le porteur le même jour. Fiche : `design/Decors_biomes.md`.

## Contrôles

- **Régression complète** : 218 suites sur 218, 2 270 412 contrôles Godot, 22 tests Python.
- **Miniatures** : aux cinq tailles employées, le chemin et les emplacements tombent au milieu des dalles, les décors sont au sol et tout tient dans le cadre. Cinq défauts introduits exprès, cinq détectés. Les miniatures des 171 cartes sans relief sont identiques au pixel près.
- **Régression visuelle** : 269 écrans comparés. 158 sans écart. Sur les 111 vues du Gué, seuls la chouette et le numéro de version changent. Six écrans de menu avaient été renouvelés avant, pour les miniatures.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 293 sources conformes au projet. Sur 16 écrans comparés, le jeu exporté est identique aux sources.
- **Regardé en jeu** : la chouette en combat dans les deux factions et dans les miniatures, le menu de campagne et deux fiches de bonus.

## Limites

- Les autres biomes gardent leur plateau plat et leurs miniatures plates, en attendant leurs dessins définitifs.
- La cascade, la cour dallée et les teintes du chemin hors du Gué sont un habillage de prototype à confirmer.
