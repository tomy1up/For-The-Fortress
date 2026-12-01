# Bulle de perte de PV raccourcie

Maquette du 1er décembre 2026 sur la v0.291. La bulle au-dessus de la forteresse donne la perte réelle de PV. Quand un seul ennemi passe, elle affiche « −1 PV ». Quand plusieurs arrivent ensemble, elle indique aussi leur nombre, par exemple « −3 PV · 2 passés ». L’écu fendu et le contour renforcé du coup fatal restent visibles.

![Une arrivée simple et deux arrivées fatales à taille de jeu](essais/perte_pv_compacte_v0291/Alerte_perte_PV_avant_apres.png)

[Mission 122 en plein écran](essais/perte_pv_compacte_v0291/Mission_122_taille_native.png)

Dans le dessin de la bulle, former « −N PV » avec breach_feedback.damage. Ajouter « · N passés » uniquement si breach_feedback.count est supérieur à un. Mesurer la longueur avec la police existante et réduire la largeur du cadre en conséquence. La pointe, les couleurs du cadre, la durée de 2,5 s et le modèle d’agrégation suivent la v0.291. La jauge au pied de la forteresse est affichée dans les deux variantes du comparatif pour isoler le changement de la bulle.

Vingt-quatre captures sur les missions 2 et 122, dans les deux factions. Le premier ennemi passe pendant la vague ordinaire. Le scénario de groupe place deux Brutes dans la même vague et laisse le modèle résoudre les arrivées. Les dégâts sont plafonnés aux 3 PV restants. La bulle raccourcie expire au même instant et le rendu est identique après expiration. Les deux suites ciblées totalisent 23 361 contrôles réussis avec la maquette activée. Le porteur a accepté la bulle courte pour le prototype le 1er décembre 2026 (d0a23898). Le branchement reste à faire.

## Dégager la barre ennemie au départ de la bulle

Maquette du 1er décembre 2026 sur copie v0.291. Au premier dégât en mission 2, la bulle centrée recouvre une partie de la barre d’un ennemi voisin. La maquette choisit une position horizontale à son apparition. Le cartouche garde cette position pendant les 2,5 s de l’alerte et sa pointe vise toujours la forteresse.

![Comparatif au moment des dégâts puis 0,8 seconde après](essais/bulle_barre_degagée_v0291/Bulle_et_barre_avant_apres.png)

[Mission 2 en plein écran](essais/bulle_barre_degagée_v0291/Mission_2_taille_native.png)

Au premier dessin du signal, tester l’ancrage ordinaire puis les déports de ±16, ±32 et ±48 px, à droite puis à gauche. Conserver les limites horizontales de la vue et 12 px entre la pointe et le coin du cartouche. Calculer le recouvrement par rapport aux rectangles des barres déjà dessinées, avec une marge de 3 px. Choisir le premier dégagement complet, ou la moindre surface recouverte si l’espace manque. Recalculer au prochain signal. Le calcul porte sur les positions au moment de l’apparition. Une barre mobile peut ensuite entrer dans la zone de la bulle avant qu’elle expire.

Douze captures dans les deux factions. En mission 2, le recouvrement initial de 60 px² mesuré entre les rectangles tombe à zéro avec un décalage de 32 px. La position reste fixe et la barre dégagée 0,8 s après. En mission 122, le témoin fatal est identique au pixel près. Les 41 contrôles ciblés de perte de PV passent avec la maquette activée. Le porteur a accepté le décalage pour le prototype le 1er décembre 2026 (86ab4ed6). Le branchement reste à faire.
