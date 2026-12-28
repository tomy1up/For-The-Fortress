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

Le porteur a refusé la paroi rectiligne et son assemblage de rochers répétés. [Étude de la mission 21](essais/decors_biomes/ardoises/col_m21.webp) en attente d’avis. Un sentier en lacet sort du défilé en hauteur, une cavité sous un surplomb enneigé abrite le passage bas. Composer la géographie et ses accès ensemble, en vérifiant la silhouette du relief avec les panneaux ouverts.

Maquette uniquement. Les pavés servent de repère visuel et devront rester tracés par le moteur. Ne pas brancher cette image. Pour éviter une apparition sur le premier pavé, étudier avec Claude une approche visuelle depuis le coude et le fond de la cavité sans avancer la prise pour cible. Captures locales de la copie Godot dans dist/qaArdoises, gorge_21001.png et gorge_21101.png.

### Essai de sortie des deux passages

Simulation locale dist/qaArdoises/passages.gif, Guerrier orc, 48 poses de walk_se. Le [premier plan](essais/decors_biomes/ardoises/premier_plan_m21.png) est un repère de profondeur de 440 × 280 à placer en (310, 50) sur la maquette. Seuls les marcheurs en approche passent derrière cette roche. Garder les autres unités, les effets de combat et les indications à leur profondeur habituelle. Relever le contour sur le décor définitif avant intégration.

Coordonnées indicatives des pieds dans le cadre 1280 × 800, avant le premier pavé.

- 1, derrière l’éperon puis dans le virage — (532,124), (574,147), (585,154), (610,165), (630,185).
- 2, sous la voûte puis à la lumière — (331,248), (364,266), (397,274), (430,283), (442,287).

Dans cet essai les silhouettes restent opaques et s’éclaircissent à la sortie. Pour le jeu, prévoir l’approche d’après le calendrier de vague, sans cible ni barre avant le départ réel. Recaler la fin sur la position exacte et conserver la phase de marche au raccord. Vérifier les grandes unités et le lancement immédiat de la première vague. Aucune anticipation de combat testée ici.

### Entrée 1 au premier pavé

Le porteur retient la grotte 2. Pour l’entrée 1 uniquement, remplacer le long trajet d’approche présenté plus haut par un éperon au départ de la voie. Simulation locale dist/qaArdoises/seuil1.gif. Étude court_e1.png à (479,21) sur le col M21 et relief21_e1.png à (479,50) devant les marcheurs de la première voie. La marche démarre à (631,187.5) sur le trajet existant. Aucun parcours supplémentaire pour cette entrée. Vérifier en combat le tout premier tir, la barre et les grands gabarits car le départ peut être masqué par la roche. Essai hors moteur sans changement du ciblage.

## Contrôler à taille de jeu

Comparer plusieurs missions en préparation et en combat, panneau supérieur droit ouvert puis fermé. Vérifier les ombres de contact, l’échelle et la [profondeur](Visuels_Profondeur_Plateau.md) avec une unité de 34 px devant et derrière les éléments hauts. Garder dégagés les entrées, la route, les emplacements et les alertes. Les abords ne doivent suggérer ni seconde route ni emplacement cliquable. Les règles de combat restent identiques.
