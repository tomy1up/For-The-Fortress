# Prochain palier des talents

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Chaque spécialisation affiche une seule jauge, à hauteur du premier palier fermé. Au franchissement d’un seuil, son chiffre devient doré et la jauge passe au seuil suivant.

![Le prochain palier avant et après l’investissement](essais/paliers_talents_v0294/Paliers_comparatif.png)

[Voir les trois spécialisations de la Horde à taille de jeu](essais/paliers_talents_v0294/Paliers_Horde.png)

## Pour l’intégration

- Dans chaque arbre, choisir le premier palier fermé à partir de `boards[tree].opened`. Mettre la jauge à la place du chiffre du seuil. Afficher `boards[tree].progress[tier]` sur `Expanded.THRESHOLDS[tier]` et conserver l’infobulle du seuil.
- La capsule mesure 28 × 22 px, à x = 1 et deux pixels au-dessus du libellé original dans le contenu de l’arbre. Le ratio est centré à 10 px, au-dessus d’une jauge de 22 × 2 px. Le groupe de deux rangées au seuil 20 conserve son accolade.
- Les autres chiffres, les quatre colonnes et les flèches entre talents conservent leurs positions. En cas de sauvegarde bloquée, garder la présentation actuelle sans appliquer de nouvelle jauge.

## Contrôles

192 répartitions dans les deux factions, 3 456 seuils contrôlés et 564 jauges affichées. L’investissement au clavier ouvre le palier 5 et fait passer le compteur de 4/5 à 5/10. Les vérifications sur les rangées et les états des talents passent leurs 256 contrôles de référence. Maquette sans modification du jeu.
