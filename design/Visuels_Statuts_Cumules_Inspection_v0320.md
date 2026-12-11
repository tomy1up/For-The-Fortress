# Capacités et protections dans la fiche d’inspection

Maquette contrôlée sur la v0.320, acceptée pour le prototype par le porteur le 11 décembre 2026. À intégrer.

![Comparatif des statuts cumulés sur quatre attaquants](essais/statuts_cumules_v0320/Capacites_et_protections.png)

La fiche utilise le cadre et le pictogramme propres à chaque effet. Le Cor d’alarme laisse la charge du Bouquetin et les Braises du Golem visibles. La protection de la Gardienne et la régénération de Gueule-de-Vase s’affichent ensemble. Un champion protégé garde ses traits et les états associés.

## Pour l’intégration

- Conserver les cadres de `InspectionMarks` et leurs données. Lorsque plusieurs familles sont présentes, afficher d’abord le bouclier et les traits éventuels, puis la protection, la capacité propre de l’attaquant et la malédiction éventuelle. Chaque cadre conserve l’icône, la palette et l’infobulle de sa famille.
- Poser les groupes de cadres dans l’espace disponible, avec 5 px d’écart et un pas de 28 px au retour à la ligne. Les cadres de 22 px se centrent dans la rangée de 24 px. Garder le cadre des Braises et leur vignette ensemble. Garder les effets temporaires sur la rangée suivante.
- Conserver le trait du seuil de charge sur la jauge et les fiches à une seule famille telles qu’elles sont. La fiche grandit avec ses rangées. Le rendu lit les statuts réels, sans modifier l’affectation des champions ou les règles de protection.

## Contrôles de l’atelier

Quatre combinaisons construites dans l’atelier Godot, reproduites dans les deux factions. Les boucliers du Golem et du Bouquetin proviennent d’une impulsion du Cor d’alarme déclenchée dans l’atelier. L’inspection montre la protection détectée par le jeu, et le soin de Gueule-de-Vase sur un tronçon inondé. Les 20 captures incluent un témoin par faction, identique au pixel près. Les 24 cadres de la maquette ont été contrôlés dans la largeur de la fiche. Les différences restent dans la zone des statuts et des effets. Les données de combat restent identiques.

Les suites ciblées `test_inspection_marks_v309.gd` et `test_biome_inspection_v310.gd` passent sur le jeu actuel (4 494 contrôles Godot et 17 contrôles Python). L’atelier vérifie séparément le rendu proposé.
