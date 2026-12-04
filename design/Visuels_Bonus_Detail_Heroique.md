# Bonus sur la fiche de chapitre héroïque

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. La colonne des bonus reprend les pictogrammes des offres en combat. Les noms et les descriptions courtes s’alignent de haut en bas. Le repère « Nouveau » se place à droite de la ligne du bonus débloqué dans le chapitre.

![Fiche des bonus au chapitre 11](essais/bonus_detail_heroique_v0294/Bonus_chapitre_11.png)

[Voir l’écran actuel](essais/bonus_detail_heroique_v0294/Bonus_avant.png) · [Voir la liste complète au chapitre 20](essais/bonus_detail_heroique_v0294/Bonus_chapitre_20.png)

## Pour l’intégration

- Dans `heroic_overview.gd`, utiliser le code du bonus et le côté de la faction pour lire les associations du [lot 5C](icones_interface.json). Les effets font 24 px et les pastilles 16 px. Dans la maquette, le premier effet commence à x = 586, les suivants au pas de 30 px. Le titre et la description démarrent à x = 657.
- La pastille se place au coin inférieur droit de l’effet qu’elle qualifie, avec un décalage de (12, 11) depuis son coin supérieur gauche. Pour Perce-armures, la condition « Lourds » accompagne les dégâts. Pour Pacte de sang, la flèche de contrepartie accompagne la forteresse et le texte garde la perte par vague.
- Le texte « Nouveau » est aligné à droite en x = 1156, sur la ligne du titre, à 12 px. Conserver le survol avec la description complète et le nombre de bonus débloqués. Garder la colonne des champions et le retour au parcours.

## Contrôles

40 fiches de chapitre dans les deux factions, 418 lignes et 30 nouveautés. Toutes les descriptions courtes tiennent dans leur colonne, y compris au chapitre 20. Huit captures avant et après. Les différences de pixels restent dans la liste des bonus. Le test de référence de la fiche héroïque passe ses 29 contrôles et les 52 images de 5C passent le validateur. Maquette sans modification du jeu.
