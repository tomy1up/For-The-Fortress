# Réparations de la forteresse en fin de vague

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Gain de points de vie affiché sous la forteresse](essais/reparations_v0295/Reparations.gif)

Une pastille verte apparaît sous la jauge de la forteresse quand une vague rend des PV. Elle affiche le gain effectif en entier avec l’icône de soin. Les bonus qui se cumulent produisent un seul total. Quand la forteresse est déjà à son maximum, aucune pastille n’apparaît.

## Réglages pour le prototype

- Lire le gain dans le traitement des réparations de fin de vague, en comparant les PV immédiatement avant et après ce soin. Une différence calculée sur la vague entière mêlerait le soin et les dégâts.
- Afficher `soin_24` à 16 px et un nombre signé dans une pastille de 56 × 22 px. Sur le Gué, son centre est à (0, +52) du centre projeté de la forteresse. Le signal remonte de 4 px en 0,75 s et dure 0,95 s, dont 0,28 s de fondu.
- Prévoir un emplacement de repli quand la jauge ou une annotation occupe l’espace. Si un autre retour concerne la même forteresse à cet instant, préserver la lisibilité des deux. Contrôler les cartes denses, la fin de mission, la pause et la vitesse accélérée lors du branchement.

## Contrôles de l’atelier

Sept fins de vague contrôlées dans le moteur, avec un dernier passage témoin réglé à zéro dégât. Le bonus seul rend 2 PV, le cumul Horde en rend 8 et le plafond réduit le gain à 1 lorsque la forteresse est à 19/20. Les témoins à pleine vie ou sans bonus ne produisent aucun signal. Les 74 captures isolent la zone de la pastille, qui retrouve le rendu témoin après fondu. Deux suites ciblées réussies, 488 contrôles Godot et 17 tests Python. La maquette attend son branchement.
