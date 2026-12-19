# Accélération du Scorpion dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Comparatif de la fiche en alerte et en rafale](essais/scorpion_inspection_v0295/Scorpion_avant_apres.png)

[Voir la rafale sur le plateau entier](essais/scorpion_inspection_v0295/Scorpion_taille_native.png)

Lorsqu’une tempête est possible, la fiche du Scorpion des dunes affiche « Vitesse normale » entre les rafales, y compris pendant l’alerte. La pastille devient dorée lorsque la rafale lui donne son accélération. Le pictogramme reprend celui de la prévision et de l’affixe. La jauge de vie et le temps du bandeau de tempête gardent leur fonctionnement actuel.

## Pour l’intégration

Sur la ligne de statut, utiliser un cadre de 22 px de haut et le pictogramme de la Tempête de sable. Pour un Scorpion, vérifier `storm_enabled()` pour la présence du repère et `storm_active_now()` ainsi que l’intervalle `boost_start`–`boost_until` pour l’état doré. Le multiplicateur indique l’effet de la rafale, calculé à partir de `1 + boost_rate`. Il ne décrit pas une vitesse finale cumulant tous les effets. Réserver la place adjacente aux autres statuts. En l’absence de tempête, garder la ligne habituelle. Les PV restent affichés en entiers.

## Contrôles

Vingt-quatre captures dans les deux factions sur Le Mirage, mission 111. Un calendrier d’atelier a fait apparaître un Scorpion avant la rafale et un autre pendant. Les avances en distance ont été vérifiées pendant l’alerte, pendant la rafale et après. Les paires du fantassin témoin et du cas sans tempête sont identiques. Les autres différences se limitent à la ligne de statut. Les trois suites ciblées totalisent 6 331 contrôles de référence réussis. L’intégration et ses tests restent à faire après validation.
