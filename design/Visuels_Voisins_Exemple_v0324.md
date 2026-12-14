# Boutique · statut des recrues voisines

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Renfort choisi et PO insuffisantes](essais/voisins_exemple_v0324/Choix.png)

![Unité acquise et PO insuffisantes](essais/voisins_exemple_v0324/Acquis.png)

[Missions manquantes](essais/voisins_exemple_v0324/Missions.png)

## Intégration proposée

Sur les boutons de navigation du comparatif, réutiliser ShopMarks.card_state pour la destination dans la faction active. Priorité à choisie_24 pour le renfort choisi, sinon reprendre status_tag. La flèche seule indique une recrue achetable. Au survol du bouton, donner le nom puis le statut. Garder l’ordre du catalogue et masquer la direction indisponible aux extrémités.

Dans le bouton de 108 × 76 px, centrer le pictogramme à sa taille native en (19, 55) à gauche ou (89, 55) à droite. Placer le libellé de la flèche à y −4 avec pictogramme et y 9 sans pictogramme. Les enfants laissent passer les clics. Réinitialiser le pictogramme et l’infobulle à chaque changement.

## Contrôles

Atelier Godot isolé en 1280 × 800. Parcours des 760 comparaisons ordonnées. Contrôle des zones de pictogrammes sur 90 captures pour le choix, la possession, les missions, les PO et l’achat possible. Sur profils simulés des deux factions, contrôle des états héroïque et bloqué, puis de la remise à zéro du bouton masqué. Aucun changement dans le jeu.
