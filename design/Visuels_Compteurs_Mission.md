# Compteurs du panneau de mission

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Une tour, une pile de pièces et trois silhouettes permettent de repérer la forteresse, l’or de combat et les ennemis. Les libellés se lisent à gauche et les valeurs s’alignent à droite sur le bord de la jauge. Les PV restent visibles pendant l’alerte de brèche.

![Avant-après en préparation et pendant une brèche](essais/compteurs_mission_v0294/Compteurs_avant_apres.png)

[Voir les chiffres détaillés et la fin de vague](essais/compteurs_mission_v0294/Compteurs_autres_etats.png)

## Pour le branchement

Réutiliser `forteresse_24.png`, `or_24.png` et `ennemis_24.png` du lot 5A au début des lignes actuelles. Le libellé commence 32 px après le pictogramme et utilise un corps de 14 px. Les valeurs sont alignées sur x = 256 dans le panneau. Le corps de référence est de 21 px pour les PV et 16 px pour les autres compteurs. Réduire la police si un nombre exceptionnel menace l’espace entre libellé et valeur.

Le compteur d’ennemis suit `_combat_tally_text`. Avant la vague, l’effectif se lit dans la prévision. Pendant le combat, le compteur indique les ennemis restants. Après la vague, il affiche les éliminés sur l’effectif prévu. Reprendre la couleur actuelle du nombre de PV au moment de la brèche. Les zones de survol des compteurs et le bouton « Chiffres du combat » suivent l’interface actuelle.

## Contrôle

Quatorze scénarios et 28 captures Godot à taille native dans les deux factions. Le contrôle couvre la préparation, les arrivées en combat, la brèche, la fin de vague, la défaite, les chiffres dépliés sur une carte à trois entrées et les longues valeurs de contrôle. Les écarts d’image se limitent aux compteurs, y compris au texte de PV de référence qui débordait avec les grandes valeurs. Les tests de bascule des chiffres conservent le rapport, la vitesse et le décompte. Les trois suites d’origine totalisent 450 contrôles réussis. [Mesures](essais/compteurs_mission_v0294/Mesures.json)
