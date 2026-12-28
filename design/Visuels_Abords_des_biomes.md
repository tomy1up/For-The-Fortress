# Les abords du champ de bataille

Direction donnée par le porteur le 28 décembre 2026 pour les prochains décors. Les exemples ci-dessous sont des pistes à essayer. Aucune refonte supplémentaire des cartes existantes n’est décidée ici.

## Composer tout l’écran

Dessiner d’abord un lieu dans lequel passe la route. Prolonger ses matières, sa lumière et sa perspective hors de la zone jouable. Quand le lieu s’y prête, faire courir le sol jusqu’aux bords de l’écran, y compris derrière les panneaux. Le joueur doit pouvoir suivre du regard le passage du terrain jouable au paysage.

- Garder les [dalles centrées sur la route](Decors_biomes.md). Faire disparaître progressivement les joints dans les abords. Une entrée peut venir d’un défilé et la cour de la forteresse se prolonger en terrasse.
- Varier les limites au sein d’une même carte. Un flanc peut s’élever en paroi irrégulière, un autre descendre en talus, un troisième se perdre sous les arbres ou dans l’eau. Éviter la répétition de colonnes cubiques, du vide et d’une pièce monumentale au même endroit.
- Réserver les ruptures franches aux lieux qui les justifient. Une vue lointaine se découvre par une trouée entre deux reliefs reliés au terrain. Le ciel seul ne suffit pas à installer le biome.
- Chaque mission peut avoir sa propre silhouette. Partager des pièces de décor réutilisables et varier leurs groupements, les ouvertures et les hauteurs selon la carte.

## Pistes de composition

| Lieu | Raccord visible entre route et paysage |
| --- | --- |
| Ardoises | Le schiste se fracture en éboulis au pied d’une paroi. Le vide apparaît seulement du côté du ravin. |
| Marais | Les flaques se rejoignent dans une nappe d’eau sous les racines. Des roseaux et des îlots interrompent les berges. |
| Cendres | Une plaine de basalte craquelé remplit l’écran. Des coulées refroidies bordent le passage et une fissure rouge s’enfonce sous une arche. Garder les alertes d’éruption distinctes. |

## Accorder le décor aux personnages

Comparer chaque essai aux unités et aux deux forteresses à taille native. Reprendre leur épaisseur de contour, leurs ombres franches, leurs matériaux et leur vocabulaire architectural. Réserver les contrastes les plus forts aux silhouettes en combat. Toute entrée doit avoir une provenance lisible, avec un seuil dans le prolongement de la première dalle.

## Ardoises — étude du col fortifié

[Sol continu et pièces](essais/decors_biomes/ardoises/) pour une maquette à 1280 × 800. Le pont de bois franchit le torrent en marge du jeu. L’aqueduc rompu et les tunnels maçonnés partagent la pierre des remparts. Le moteur conserve la responsabilité des routes. Aucune route jouable dans le sol commun.

- Le porteur accepte le principe du col et demande des ouvertures prises dans la montagne. Dessiner falaise.png à (0, −12) sur sol.png. Les cinq départs possibles suivent la même pente. Ajouter faille0.png, puis faille1.png et faille2.png selon le nombre de routes, à (−70, −80) du premier centre projeté de chaque voie, en taille native. Ne plus utiliser grotte.png. Assombrir la première dalle au raccord. Garder les accessoires au sol hors de la paroi.
- Dans la copie de contrôle, le personnage commence à 46 % de luminosité et retrouve sa couleur sur 0,69 case. Barre visible dès le premier instant ciblable. Valeurs expérimentales, sans changement de combat.
- Captures locales dans dist/qaArdoises, fl11.png pour les onze tracés, fl21001.png et fl26101.png pour les factions, seuil_col.gif pour la sortie sans défenseur. Vérifier le raccord des pavés avec la cour avant intégration.

## Contrôler à taille de jeu

Comparer plusieurs missions en préparation et en combat, panneau supérieur droit ouvert puis fermé. Vérifier les ombres de contact, l’échelle et la [profondeur](Visuels_Profondeur_Plateau.md) avec une unité de 34 px devant et derrière les éléments hauts. Garder dégagés les entrées, la route, les emplacements et les alertes. Les abords ne doivent suggérer ni seconde route ni emplacement cliquable. Les règles de combat restent identiques.
