# Boutique · cadence sur six secondes

Maquette du 13 décembre 2026 sur la v0.323. Présentation acceptée provisoirement le 13 décembre 2026.

![Comparaison au renfort choisi](essais/cadence_comparatif_v0323/Renfort.png)

[Lance-éclats gobelin](essais/cadence_comparatif_v0323/Gobelin.png) · [Arquebusière naine](essais/cadence_comparatif_v0323/Arquebusiere.png)

## Lecture

Chaque trait doré représente un tir théorique au niveau 1 sans bonus. L’unité tire dès le départ et dispose toujours d’une cible à portée. Le Mousquetaire tire à 0 et 4 s. La Fronde tire sept fois de 0 à 5,4 s. L’intervalle exact reste lisible et l’infobulle explicite l’hypothèse.

## Intégration proposée

Sur la ligne Intervalle de tir, ajouter « Tirs sur 6 s » et deux tracés à x 384 et 684, largeur 108 px. Pour chaque multiple de l’intervalle de base entre 0 inclus et 6 s exclues, placer un trait de 3 × 12 px à l’abscisse arrondie 105 × temps / 6. Calculer en millisecondes pour les intervalles actuels afin de respecter la borne. La zone de survol mesure 108 × 24 px. Recalculer les deux tracés après chaque navigation et changement de référence.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification de 1 700 tracés, dont les 760 couples de recrues distinctes des deux factions. Contrôle du nombre de traits dans les deux colonnes sur 44 captures. Aucun changement dans le jeu.
