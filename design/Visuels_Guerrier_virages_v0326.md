# Guerrier orc — les quatre virages dans les deux sens

![Deux circuits en sens inverse, chaque agrandissement est suivi de la taille native](essais/infanterie_v0326/Guerrier_virage.gif)

À gauche, sens horaire. À droite, sens inverse. Chaque grand circuit ×3 est accompagné du même trajet à taille native. Essai isolé dans Godot, hors combat. Les 256 images de 20 ms couvrent huit cycles du pas, soit deux cycles par côté.

## Ce que montre le virage

Le guerrier passe par un profil au sommet et en bas, par la face ou le dos aux coins latéraux. Chaque dessin intermédiaire apparaît pendant neuf images autour du changement de direction. La hache reste dans la main droite. Le premier profil vers la droite plaçait la hache dans la main éloignée. Sur la planche corrigée, son avant-bras passe devant la poitrine et la main vide reste plus loin.

Les deux jambes gardent leur phase anatomique quand le buste change de vue. L’atelier calcule les points d’appui sur le trajet avant et après le coude. La chaussure dont l’appui est le plus bas à l’écran passe au premier plan. Le pas en suspension rejoint sa prochaine empreinte en courbe.

## Contrôles et suite

- Sur les 576 paires d’images consécutives du tour où un même pied reste en appui, le déplacement maximal du centre d’appui calculé est nul. Le talon et la pointe peuvent pivoter autour de ce centre.
- Les 1 024 silhouettes contrôlées sur fond transparent forment chacune une seule composante au seuil alpha de 50 %. L’image de raccord 256 est identique à la première avant encodage.
- Les changements de dessin du torse et de la hache demeurent francs. Le circuit impose la même phase à tous les virages. Il reste à varier le moment du contact et à travailler les épaules.

## Pour Claude

Conserver le Guerrier actuel. Le contrat à quatre directions sélectionne une vue selon le tronçon courant. L’essai utilise aussi le tronçon voisin. Pour le reproduire il faudrait exposer au rendu la direction avant et après le coin ainsi que la distance signée au coin, sans changer le déplacement du combat. Aucun branchement demandé à ce stade.

![Profils puis dos et face, dessins de travail](essais/infanterie_v0326/cardinal.png)
