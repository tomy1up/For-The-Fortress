# Signal de passage bloqué près de la forteresse

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Signal de passage bloqué dans les deux factions](essais/signal_protections_v0295/Signal_de_blocage.gif)

À l’arrivée d’un attaquant bloqué, le pictogramme de la protection qui a servi apparaît brièvement près de la forteresse. Le même pictogramme figure dans le compteur de protections du panneau gauche. Le cercle vert et le pictogramme s’effacent ensemble. Lors d’un passage avec dégâts, le retour de dégâts du jeu reste le seul signal.

## Réglages pour le prototype

- Utiliser le résultat réel du passage (`herse` ou `muraille`). Ne pas déduire un blocage de la seule différence de PV sur une mise à jour qui peut traiter plusieurs arrivées.
- Réutiliser `herse_24` et `forteresse_16`, dessinés sur 16 × 16 px dans un médaillon de 26 px. Anneau extérieur de rayon 14 à 18 px pendant 0,24 s. Signal de 0,55 s au total, avec fondu sur les dernières 0,22 s.
- Sur le Gué, le médaillon est à (+63, −18) du centre de la forteresse projetée. Pour le branchement, prévoir une place de repli quand cet espace touche un élément du plateau ou un panneau. Garder le signal comme annotation écran et dégager la silhouette de la forteresse, les unités et les jauges.
- Tester au branchement les arrivées simultanées, les cartes à plusieurs entrées, la vitesse accélérée et la pause. La maquette montre des passages successifs isolés. Elle n’est pas branchée au jeu.

## Contrôles de l’atelier

Les deux factions ont été contrôlées dans le moteur. Le modèle a produit un événement Herse avec PV inchangés, puis un événement Muraille avec PV inchangés, puis un passage avec perte de PV après épuisement des protections. Les 54 captures couvrent les deux signaux et le témoin avec dégâts. La comparaison d’images confirme que le signal est localisé et que le plateau retrouve exactement son rendu de départ après le fondu.
Les deux suites ciblées (bonus héroïques et rareté) totalisent 1 783 contrôles de référence réussis.
