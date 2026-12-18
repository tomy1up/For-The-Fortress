# Guerrier orc — les quatre virages dans les deux sens

> Archive du 18 décembre 2026. Essai articulé écarté par le porteur. Ne pas intégrer ni reprendre cette méthode.

![Deux circuits en sens inverse, chaque agrandissement est suivi de la taille native](essais/infanterie_v0326/Guerrier_virage.gif)

À gauche, sens horaire. À droite, sens inverse. Chaque grand circuit ×3 est accompagné du même trajet à taille native. Essai isolé dans Godot, hors combat. Les 288 images de 20 ms couvrent neuf cycles du pas. Chaque côté dure deux cycles et un quart, ce qui décale le pied porteur à chaque virage.

## Ce que montre le virage

Le guerrier passe par un profil au sommet et en bas, par la face ou le dos aux coins latéraux. Chaque dessin intermédiaire apparaît pendant onze images autour du changement de direction. La hache reste dans la main droite. Le premier profil vers la droite plaçait la hache dans la main éloignée. Sur la planche corrigée, son avant-bras passe devant la poitrine et la main vide reste plus loin.

Les deux jambes gardent leur phase anatomique quand le buste change de vue. L’atelier calcule les points d’appui sur le trajet avant et après le coude. La chaussure dont l’appui est le plus bas à l’écran passe au premier plan. Le pas en suspension rejoint sa prochaine empreinte en courbe.

## Quand le virage tombe en plein pas

Dans le premier essai, la botte en l’air coupait parfois le virage par l’intérieur, au ras de la botte au sol. Le pied levé suit désormais un arc qui préserve l’écartement latéral tout en limitant les enjambées excessives. La correction s’annule avant le contact. La lumière sur la jambe change progressivement avec la profondeur.

Contrôle géométrique complémentaire sur 32 décalages de départ dans chaque sens, soit 18 432 instants. Sur le plan du sol, après correction de la projection verticale, l’écart latéral minimal entre les centres des pieds passe de 22,6 à 73,4 unités de dessin pour une largeur habituelle de 130. Le maximum atteint 163,0. Aucun changement de côté mesuré dans le repère du corps. Le recouvrement visuel de profil reste normal. Ces valeurs concernent les points d’appui calculés, sans mesure du contour des bottes.

## Contrôles et suite

- Sur les 648 paires d’images consécutives du tour où un même pied reste en appui, le déplacement maximal du centre d’appui calculé est nul. Le talon et la pointe peuvent pivoter autour de ce centre.
- Les 1 152 silhouettes contrôlées sur fond transparent forment chacune une seule composante au seuil alpha de 50 %. L’image de raccord 288 est identique à la première avant encodage.
- Les changements de dessin du torse et de la hache demeurent francs. Il reste à travailler les épaules.

## Pour Claude

Conserver le Guerrier actuel. Le contrat à quatre directions sélectionne une vue selon le tronçon courant. L’essai utilise aussi le tronçon voisin. Pour le reproduire il faudrait exposer au rendu la direction avant et après le coin ainsi que la distance signée au coin, sans changer le déplacement du combat. Aucun branchement demandé à ce stade.

![Profils puis dos et face, dessins de travail](essais/infanterie_v0326/cardinal.png)
