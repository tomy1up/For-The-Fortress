# Virages des deux gardes face au Capitaine orc

Atelier Godot du 14 décembre 2026 sur la v0.324. Rendu natif de ValleyView sur quatre routes de contrôle.

Le bouclier des deux gardes change de main au virage des colonnes 1 et 3. Le Capitaine orc conserve sa latéralité. La bascule de vue reste instantanée pour les trois. Ne pas ajouter de miroir pour adoucir la transition.

Trajet piloté à une case par seconde pour synchroniser les trois lignes. Les 101 images à 50 images par seconde couvrent une case avant et une après le sommet. Le saut à la fin de la boucle est la remise au départ du comparatif. La vitesse réelle propre à chaque unité et les collisions visuelles avec les voisins ne sont pas simulées.

Contrôle des images juste avant et au changement de segment. Dans la troisième colonne, les deux gardes restent de face et inversent les bras, tandis que le Capitaine passe d’une vue de dos à l’autre. Dans les deuxième et quatrième colonnes, le changement de pente révèle surtout l’absence de dos chez les deux gardes. Prévoir quatre vues dessinées du Garde royal avant de travailler les poses intermédiaires.

![Essai sur routes de contrôle](essais/silhouettes_v0324/Virages_gardes.gif)
