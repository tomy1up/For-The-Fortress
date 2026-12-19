# Survol croisé des entrées dans la prévision de vague

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Prévision avant et après à taille de jeu](essais/survol_prevision_v0295/Survol_avant_apres.png)

[Voir le trajet de l’entrée 2 ciblé depuis la prévision](essais/survol_prevision_v0295/Trajet_cible.png) · [Voir les groupes éclairés depuis l’entrée 3](essais/survol_prevision_v0295/Groupes_depuis_la_carte.png)

Survoler une puce « Entrée » dans la prévision met en évidence son trajet sur le plateau. Survoler le nom du groupe montre l’ensemble de ses trajets et remplit ses puces. Depuis le plateau, survoler le cartouche d’une entrée remplit les puces de cette entrée dans tous les groupes concernés.

## Pour l’intégration

Sur un survol dans le panneau, vérifier la zone d’une puce visible avant la zone de son groupe. Reprendre le numéro d’entrée du modèle, converti en indice, pour `highlighted_entries`. Associer le remplissage au groupe survolé. Depuis un cartouche du plateau, garder le ciblage courant et remplir toutes les puces dont le numéro correspond. Remplir la puce avec sa couleur d’entrée, éclaircir le filet de 20 % et utiliser un texte sombre `#10271F`. Restaurer le style de repos lorsque le pointeur sort.

Garder le survol du groupe, ses infobulles et les règles existantes sur les cartes à une seule entrée ou les vagues à un seul groupe. Utiliser les zones visibles recalculées par la prévision. Le surlignage du trajet reste dans sa couche au sol et les cartouches gardent leurs propres zones de survol.

## Contrôles

Trente-deux captures à taille de jeu, dans les deux factions, sur les missions 1, 123 et 124. Le survol a été piloté aux coordonnées réelles des panneaux et des cartouches. Les paires sans survol, à entrée unique et à groupe unique sont identiques. Les autres différences se limitent aux puces de la prévision ou, au survol d’une puce, au surlignage du trajet. Les effectifs et les données de partie concordent avant et après. Les trois suites de référence passent 144 599 contrôles, dont une revue de 8 000 prévisions de campagne. Le branchement et la vérification à la souris en campagne restent à faire après validation.
