# Boutique · dégâts par ennemi secondaire

Maquette du 13 décembre 2026 sur la v0.323. Présentation acceptée provisoirement le 13 décembre 2026.

![Bombardier nain](essais/voisins_comparatif_v0323/Bombardier.png)

[Rebond](essais/voisins_comparatif_v0323/Rebond.png) · [Alchimiste](essais/voisins_comparatif_v0323/Alchimiste.png)

## Lecture et intégration proposée

Chaque barre indique les dégâts sur un seul voisin. Garder la condition de déclenchement distincte. Le nombre de cibles reste sur sa propre ligne. En l’absence d’effet, conserver « Aucun » sans barre.

La maquette propose de passer de 65 à 80 sur toutes les barres de dégâts, y compris les dégâts directs entre renforts. Les explosions conditionnelles atteignent 80 au niveau 1. Le porteur a accepté provisoirement le 13 décembre cette extension qui remplace la graduation initialement prévue dans [la fiche des dégâts directs](Visuels_Barres_Degats_Comparatif_v0323.md).

Dans le détail, lire secondary_damage ou volatile_damage selon l’effet. Réutiliser la piste corail de 105 × 7 px aux abscisses 384 et 684, alignée au centre de la ligne standard ou de la ligne décalée sous le bandeau de déclenchement. Arrondir la largeur 105 × dégâts / 80. Ne pas ajouter de ligne secondaire dans la vue entre renforts.

## Contrôles

Atelier Godot isolé en 1280 × 800. Parcours des 760 couples de renforts et 1 864 barres de dégâts dessinées dont 68 secondaires. Contrôle des longueurs sur 44 captures. Inspection de l’explosion immédiate, du rebond et de l’explosion conditionnelle. Aucun changement dans le jeu.
