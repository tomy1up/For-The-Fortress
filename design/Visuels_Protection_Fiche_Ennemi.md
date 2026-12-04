# Protection de la Gardienne dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Trois états de protection à taille de jeu](essais/gardienne_fiche_v0295/Protection_avant_apres.png)

[Voir l’ennemi protégé et la Gardienne sur le plateau entier](essais/gardienne_fiche_v0295/Protection_taille_native.png)

La fiche de la Tortue gardienne montre la part des dégâts qu’elle peut absorber et le nombre de voisins protégés. La fiche du voisin affiche la part redirigée avec le même bouclier bleu que celui de la Gardienne sur le plateau. Une Gardienne seule affiche « Aucun voisin protégé » avec un bouclier atténué. La malédiction garde sa propre pastille violette.

## Pour l’intégration

Sur la ligne de statut, utiliser des cadres de 22 px de haut séparés de 5 px. Placer les pictogrammes à gauche et le texte de 12 px à x = 23. Le bouclier reprend le dessin et la palette du repère sur le plateau. Réutiliser `ennemis_16` pour le nombre de voisins et `malediction_16` pour l’état maudit.

Lire les liens via `inspected_protection_links()` et la proportion nominale via `Model.Banks.SHARE`. La part effectivement transférée à chaque coup dépend des PV disponibles de la Gardienne. Le nombre correspond aux liens de la Gardienne inspectée. La pastille du voisin disparaît dès que son lien se rompt. Les champions gardent la priorité de leur fiche de traits. Le plateau et l’ordre de profondeur suivent leur affichage actuel.

## Contrôles

Seize captures à taille de jeu, dans les deux factions, en atelier sur la carte du Gué. Elles couvrent une Gardienne avec deux voisins protégés, un voisin protégé et maudit, la disparition du lien à la mort de la Gardienne et la Gardienne isolée. Les différences se limitent à la ligne de statut. Après la perte de protection, les paires de captures sont identiques. Les liens et les valeurs de combat concordent avant et après l’application de la maquette. Les suites de référence de la Gardienne et de son inspection passent 735 contrôles. Le branchement et la vérification en campagne restent à faire après validation.
