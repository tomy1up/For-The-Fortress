# Zones d’effet dans le détail des offres

Maquette contrôlée sur le Gué et à la Grotte aux Cristaux en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Zones d’effet d’Embuscade et de Dernier rempart](essais/bonus_zones_offre_v0298/Zones_bonus_Comparatif.png)

[Voir Dernier carré sur le trajet de l’entrée 3](essais/bonus_zones_offre_v0298/Dernier_carre_Entree_3.png)

Embuscade, Dernier rempart et Dernier carré colorent en bleu la partie du trajet où les ennemis subissent le bonus de dégâts. Le point marque la limite. Quand plusieurs routes se rejoignent, le joueur sélectionne une entrée pour voir la zone qui s’applique aux ennemis de cette route. Le bouton actif reprend le contour bleu du tracé.

## Pour l’intégration

- Afficher cet aperçu dans R-29, R-30 et H-15. Reprendre les seuils et les multiplicateurs de la partie. Embuscade concerne le début du trajet, avec un seuil pouvant varier selon la faction et la version des règles. Dernier rempart et Dernier carré concernent la fin.
- Couper chaque route selon la distance parcourue dans les coordonnées du plateau, puis retranscrire les points sur la miniature. Garder la distinction par route après la jonction. Le tracé se dessine sur la chaussée et sous les pièces de décor, les entrées, les emplacements et la forteresse.
- Réutiliser la miniature de campagne. Réserver les boutons aux cartes à plusieurs entrées, avec la première sélectionnée à l’ouverture. Garder la description et les boutons de choix et de retour. Pour les règles historiques, employer la même source pour les chiffres de la description et de la miniature.

## Contrôles de l’atelier

44 captures et trente trajets contrôlés, dans les deux factions, en entrée unique et à trois entrées. Vérification du bonus moteur de part et d’autre des limites affichées, y compris les anciens seuils d’Embuscade et de Dernier carré. Seize captures couvrent les changements d’entrée et quatorze comparaisons avant/après limitent les changements à la zone d’aperçu. Vérifier la navigation au clavier entre les entrées au branchement. Les deux suites ciblées passent avec 1 745 contrôles Godot et 17 contrôles Python.
