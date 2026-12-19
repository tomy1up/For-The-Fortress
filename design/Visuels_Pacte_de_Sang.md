# Signal du Pacte de sang sur les PV de la forteresse

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Le Pacte de sang réduit le maximum de PV en fin de vague](essais/pacte_sang_v0295/Pacte_de_sang.gif)

La pastille « −1 max » s’affiche brièvement sur la ligne de la forteresse. Le trait cuivré souligne le nouveau maximum, à droite de la barre oblique. L’icône, les deux valeurs et la jauge restent visibles. Au minimum de 1 PV maximum, la ligne garde son rendu ordinaire.

## Réglages pour le prototype

- Déclencher sur l’événement effectif `pacte <nouveau maximum>` du bonus H-12. La variation des PV actuels ne suffit pas à identifier le déclenchement. À pleine vie, les PV actuels suivent le nouveau plafond. Une réparation pendant la même fin de vague peut augmenter les PV actuels alors que le plafond baisse.
- La pastille de 57 × 20 px prend brièvement la place du libellé de la forteresse. Souligner le maximum avec un trait de 2 px, aligné sous ses chiffres selon la police affichée. Durée totale de 1,05 s, dont 0,28 s de fondu. Rétablir le libellé à la fin.
- Vérifier lors du branchement la fin de mission, la pause, la vitesse accélérée et les autres retours du même instant. La maquette du Pacte seule a été dessinée pour l’essai de cumul.

## Contrôles de l’atelier

Sept fins de vague contrôlées dans le moteur, avec un dernier passage témoin réglé à zéro dégât. Une forteresse blessée passe de 12/20 à 12/19, une forteresse intacte de 20/20 à 19/19 et le cumul avec Réparations de 12/20 à 14/19. À 1/1 ou sans Pacte, aucun signal. Les 80 captures vérifient que le repère reste sur la ligne de PV, puis que cette ligne retrouve son rendu ordinaire. La maquette attend son branchement.
Les deux suites ciblées totalisent 1 783 contrôles Godot réussis.
