# Signal du Dernier souffle

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Le Dernier souffle en Alliance et en Horde](essais/dernier_souffle_v0295/Dernier_souffle.gif)

Quand le bonus sauve la forteresse, son icône apparaît près du bâtiment dans un losange doré. Trois étincelles montent et le signal s’efface en 0,9 s. Le losange et l’or distinguent ce sauvetage unique du cercle vert d’un passage bloqué. Les jauges affichent les PV résultant du bonus.

## Réglages pour le prototype

- Déclencher sur l’événement effectif `dernier souffle` du bonus R-53. Le signal est affiché une fois par mission, selon le modèle. Un passage ordinaire ou une défaite après consommation ne déclenche pas le signal.
- Icône `dernier_souffle_24`, 24 × 24 px au centre d’un losange de 36 × 36 px. Départ des étincelles sur le bord supérieur, montée sur 0,55 s et fondu général sur les dernières 0,28 s.
- Sur le Gué, le centre du signal se trouve à (+63, −18) du centre projeté de la forteresse. Au branchement, reprendre le placement de repli du signal de blocage. Dégager les silhouettes et jauges, y compris sur les cartes denses.

## Contrôles de l’atelier

42 captures dans les deux factions. Dans le scénario, une arrivée ordinaire laisse la forteresse à 1 PV. L’arrivée fatale suivante déclenche le bonus à 11/20 PV côté Alliance et à 26/26 PV côté Horde. Une nouvelle arrivée fatale après consommation produit une défaite. Le rendu est identique au témoin après fondu. Deux suites ciblées réussies, 450 contrôles Godot et 17 tests Python. La maquette attend son branchement et les essais en situation avec arrivées simultanées, accélération et pause.
