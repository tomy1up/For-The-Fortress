# Intérêts de fin de vague sous le compteur d’or

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Gain d’intérêts auprès du solde d’or de combat](essais/interets_v0295/Interets.gif)

Une pastille ambrée affiche le montant des intérêts près du nouveau solde d’or de combat, sur la même ligne. Le montant provient du versement effectif. La ligne garde son rendu ordinaire si aucun intérêt n’est versé.

## Réglages pour le prototype

- Déclencher sur le versement R-43, porté par l’événement `intérêts +N`. Utiliser le gain de cet événement même si une autre récompense modifie le solde au même instant.
- Aligner une pastille de 40 × 20 px sur la ligne d’or, à 7 px du nombre. Montrer le montant signé en 14 px. Faire apparaître la pastille en 0,10 s et la retirer en 0,95 s, dont 0,28 s de fondu.
- Mesurer la largeur du solde avec la police affichée. Dans la maquette, si la pastille toucherait le libellé, elle occupe temporairement sa place. L’icône des pièces et le solde restent visibles. Le libellé revient à la fin.
- À vérifier lors du branchement : fin de mission, choix de bonus et panneau ouvert. Ne pas rejouer le versement visuel en rouvrant un panneau.

## Contrôles de l’atelier

Sept fins de vague contrôlées dans le moteur, avec un dernier passage témoin réglé à zéro dégât. Le gain courant vaut +7 pour 78 or. Le plafond donne +25 pour 380 or et pour un solde d’essai à neuf chiffres. Le gain reste nul à 7 or et en l’absence du bonus. Les 74 captures vérifient la place de la pastille et le retour au rendu témoin. Deux suites ciblées réussies, 796 contrôles Godot et 17 tests Python. La maquette attend son branchement.
