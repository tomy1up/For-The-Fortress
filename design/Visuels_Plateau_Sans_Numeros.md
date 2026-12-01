# Plateau sans étiquettes d’emplacement

Décision du porteur le 1er décembre 2026. Retirer les étiquettes permanentes E1 à E6 du plateau. Maquette vérifiée sur une copie de la v0.283, à intégrer par Claude Code.

![Avant-après en préparation, à taille de jeu](essais/plateau_sans_numeros_v0283/Plateau_sans_numeros.png)

[Six défenseurs au Lac Noir](essais/plateau_sans_numeros_v0283/Lac_noir_ecran_complet.png) · [Combat à L’Entrée de la Mine](essais/plateau_sans_numeros_v0283/Mine_combat_ecran_complet.png).

Les losanges indiquent les emplacements. Le doré indique la sélection. L’aide clavier conserve 1 à 6 et la fiche affiche le numéro de l’emplacement sélectionné. Les numéros d’entrée des ennemis restent visibles là où plusieurs routes commencent.

Dans le rendu actuel, garder la partie de dessin des pointes dorées de `_draw_slot_marker` et retirer le texte E1 à E6 et le fond de son cartouche. La position des unités, les zones interactives, les raccourcis et les prévisions sont conservés. Les essais de décalage et d’ordre de dessin des cartouches sont clos.

16 captures appariées dans les deux factions. Quatre situations : plateau vide, aperçu d’achat, six défenseurs en préparation, six défenseurs en combat. Le contrôle vérifie que le titre de la fiche, l’aide clavier et les étiquettes d’entrée restent en place. Quatre suites totalisent 2 236 contrôles ciblés réussis. L’export jouable reste à vérifier après intégration.

## Désert et littoral

Huit captures complémentaires sur la copie v0.283. Missions 101 et 161, dans les deux factions, en préparation sur un plateau vide et en aperçu d’achat. Les losanges gardent leur contour actuel. Sur le littoral, le losange près de la forteresse reste repérable malgré le recouvrement partiel par la tour.

![Désert et littoral à taille de jeu](essais/reperes_desert_littoral_v0283/Desert_et_littoral.png)
