# PV, menace et butin des attaquants

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Le cœur désigne les PV de l’ennemi, la tour les PV perdus par la forteresse si l’ennemi l’atteint, et la pile de pièces l’or de combat. Seule la perte fatale est mise en corail et accompagnée du mot « Défaite ».

![Avant-après de la prévision et de l’inspection](essais/pv_ennemis_v0294/Ennemis_avant_apres.png)

[Voir la prévision sur le plateau à trois entrées](essais/pv_ennemis_v0294/Prevision_en_jeu.png)

## Pour le branchement

Réutiliser `pv_16.png`, `forteresse_16.png` et `or_16.png` du lot 5A. Dans `_update_wave_forecast`, aligner le cœur à x = 0 et la tour à x = 92 dans la ligne actuelle de statistiques de chaque groupe. Placer les valeurs 20 px après chaque pictogramme. Les PV annoncés restent ceux d’un ennemi du groupe. Le pied affiche la pile de pièces et le butin maximal, suivi de « si tous éliminés ».

Dans `_update_enemy_inspector`, les trois pictogrammes prennent le début des lignes actuelles de PV, de menace et de butin. Décaler le texte de 22 px. Conserver le format produit par `_enemy_health_text`, y compris les décimales de la campagne, et les valeurs exactes de la jauge. La ligne « Défaite si cet ennemi passe » s’affiche sous la menace quand la perte est fatale. Garder les portraits, les statuts, les repères d’entrée, les infobulles de groupe et leurs interactions aux positions actuelles.

## Contrôle

Les deux factions ont été contrôlées sur 440 prévisions issues de 22 cartes de campagne, soit 1 197 groupes. Les 25 identités ont été essayées dans 76 inspections avec des PV de forteresse variés. Les 28 captures montrent des états de test, dont une vague finale à trois entrées et une arrivée fatale. Les variations d’image sont confinées aux valeurs des panneaux. La consultation conserve l’état du modèle, l’ennemi inspecté, les statuts et les infobulles. Les quatre suites d’origine totalisent 143 428 contrôles réussis. [Mesures](essais/pv_ennemis_v0294/Mesures.json)
