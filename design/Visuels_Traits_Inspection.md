# Traits des champions dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Fiches avant et après à taille de jeu](essais/traits_inspection_v0295/Traits_avant_apres.png)

[Voir le même champion sur le plateau entier](essais/traits_inspection_v0295/Champion_taille_native.png)

Chaque trait du champion associe le pictogramme visible près de sa jauge de vie à son nom dans la fiche de droite. Le titre de la fiche identifie déjà le champion. Une malédiction en cours a son propre repère violet à la suite des traits.

## Pour l’intégration

Sur la ligne de statut du champion, placer un cadre par trait dans l’ordre du modèle. Chaque cadre mesure 24 px de haut, avec un écart de 4 px entre les cadres. Réutiliser les cellules de 11 × 11 px de `CHAMPION_TRAITS_TEXTURE` avec un pas de 12 px. Afficher chaque cellule à 22 px avec un filtrage au pixel le plus proche. Placer l’icône à (1, 1) et le nom en 12 px à x = 25. Mesurer le nom pour déterminer la largeur et réserver 4 px après le texte. Le pictogramme de malédiction utilise `malediction_16`. La fiche ne grandit pas sur les configurations essayées.

Conserver les descriptions actuelles des traits et le comportement de l’inspection au survol. Afficher « Maudit » tant que la liste des malédictions contient l’identifiant du champion inspecté. L’ennemi ordinaire conserve sa fiche. Les glyphes et les autres éléments du plateau gardent leur profondeur actuelle.

## Contrôles

Seize captures à taille de jeu, dans les deux factions, avec un ennemi ordinaire puis des champions à un trait et deux traits, avec ou sans malédiction. Les champions ont été préparés dans l’atelier pour contrôler les combinaisons voulues. Les 66 paires de traits ont été essayées avec une malédiction dans chacune des factions, soit 132 mises en page. Les valeurs de combat et l’identifiant survolé concordent avant et après. Les captures des ennemis ordinaires sont identiques et les seules différences se trouvent sur la ligne de statut des champions. Les suites de référence de l’inspection et des champions passent 278 contrôles. Le branchement et la vérification en campagne restent à faire après validation.
