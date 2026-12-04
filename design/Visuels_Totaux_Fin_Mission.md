# Totaux de mission sous le plateau

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Victoire et défaite à taille de jeu](essais/resultat_plateau_v0295/Totaux_avant_apres.png)

[Voir la victoire avec le plateau entier](essais/resultat_plateau_v0295/Victoire_taille_native.png)

Après une victoire ou une défaite, la ligne « Total mission » rassemble trois chiffres. L’épée indique les ennemis éliminés, la tour ceux qui sont passés et les pièces l’or gagné pendant le combat. Le titre situe les chiffres à l’échelle de la mission. Le panneau de gauche affiche les chiffres de la dernière vague et l’or disponible. Le détail reste dans le Bilan.

## Pour l’intégration

À l’emplacement de la ligne d’aide sous le plateau, réserver 98 px au titre. Utiliser trois cadres de 137 × 28 px, espacés de 8 px, à partir de y = −2 par rapport à la ligne. Réutiliser `degats_16`, `forteresse_16` et `or_16`. Dans chaque cadre, placer l’icône à (7, 6), la valeur à x = 29 et le libellé à x = 65. Agrandir la place de la valeur au besoin en mesurant sa largeur. Garder les libellés lisibles avec les totaux longs. Teinter le nombre de passages en corail et l’or en doré uniquement lorsque le total correspondant est positif.

Lire `total_killed`, `total_escaped` et `total_income` sur le modèle. Afficher le bandeau sous le plateau seulement après une victoire ou une défaite. Il cède la place au Bilan lorsqu’il est ouvert. L’infobulle de synergie reste accessible sur la ligne d’aide si un défenseur est sélectionné. Les cadres sont dans l’interface et ne participent pas à la profondeur du plateau.

## Contrôles

Seize captures à 1280 × 800 sur le Gué. Dans chaque faction, une partie de référence a été simulée jusqu’à la victoire et une mission sans défenseurs jusqu’à la défaite. Les douze valeurs affichées correspondent aux totaux des parties. Sur les comparatifs de fin de mission, seuls les pixels du bandeau changent. Les paires en préparation et dans le Bilan sont identiques. Le rapport reste identique avant et après. Les suites de référence du bilan et du rapport passent 346 contrôles. Le branchement et ses tests restent à faire après validation.
