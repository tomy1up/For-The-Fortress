# Braises du Golem dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Le Golem avant l’éclatement et une Braise inspectée](essais/golem_inspection_v0295/Golem_et_braises.png)

[Voir les deux Braises sur le plateau entier](essais/golem_inspection_v0295/Braises_taille_native.png)

La fiche du Golem de magma annonce « 2 Braises à l’élimination » avec le pictogramme d’explosion et le portrait de la Braise. Les deux Braises reprennent la route du Golem. La malédiction garde son propre repère dans la fiche.

## Pour l’intégration

Sur la ligne de statut du profil `Attackers.GOLEM`, placer un cadre de 22 px de haut avec `explosion_mort_24`. Lire le nombre de Braises dans `Attackers.EMBERS`. À droite, ajouter le portrait du profil `Attackers.EMBER` dans un cadre de 26 × 22 px. Garder la distinction entre l’élimination du Golem, qui crée les Braises, et son arrivée à la forteresse. La fiche de la Braise ne reçoit pas le repère du Golem. Conserver les PV entiers et la place des autres statuts.

## Contrôles

Seize captures à taille de jeu dans les deux factions sur Le Cratère fumant, mission 71. L’atelier a utilisé le modèle pour éliminer le Golem, vérifier l’apparition des deux Braises et inspecter une Braise issue de l’éclatement. Un Golem qui atteint la forteresse ne crée aucune Braise. Les paires de la fiche de la Braise sont identiques. Les autres différences se limitent à la ligne de statut. Les deux suites ciblées totalisent 1 060 contrôles de référence réussis. L’intégration et ses tests restent à faire après validation.
