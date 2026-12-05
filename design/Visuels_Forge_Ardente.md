# Signal de montée de niveau de la Forge ardente

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![La Forge ardente signale le défenseur qui gagne un niveau](essais/forge_ardente_v0295/Forge_ardente.gif)

L’anneau cuivré et trois étincelles attirent brièvement l’œil vers le badge du défenseur qui gagne un niveau. Le numéro affiché est celui du badge de niveau habituel. Quand aucune unité n’est améliorée, aucun signal n’apparaît.

## Réglages pour le prototype

- Utiliser l’événement effectif `forge <emplacement> niveau <niveau>`. L’atelier vérifie le défenseur de niveau inférieur, le départage par ordre des emplacements et l’arrêt au niveau 3. Conserver le signal sur le seul défenseur concerné.
- Prendre la position déterminée par `level_badge_spot`. Anneau cuivré de 10,5 px, second anneau de rayon 11 à 16 px et trois étincelles. Durée totale de 0,8 s, dont 0,28 s de fondu. Le badge reste lisible pendant le signal.
- Dessiner le signal dans la même passe que le défenseur, juste après son badge, avec la profondeur de son appui au sol. Une silhouette plus proche peut donc le masquer. Au branchement, éviter de superposer le signal de montée de niveau ordinaire au même emplacement et vérifier les recouvrements sur les cartes denses.

## Contrôles de l’atelier

Six fins de vague contrôlées dans le moteur, avec un dernier passage témoin réglé à zéro dégât. Côté Alliance, deux défenseurs sont au niveau 1 et seul le premier est promu. Côté Horde, un défenseur gagne son niveau 3 entre deux autres défenseurs. Les témoins sans bonus et les groupes déjà au niveau 3 gardent leur rendu. Les 46 captures vérifient le ciblage, le voisinage et la disparition du signal. Deux suites ciblées réussies, 1 745 contrôles Godot. La maquette attend son branchement et les essais à vitesse accélérée et en pause.
