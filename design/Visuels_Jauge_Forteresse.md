# Jauge au pied de la forteresse

Maquette du 1er décembre 2026 sur la v0.291. À pleine santé, le bâtiment suffit à indiquer la forteresse. Dès qu’il perd des PV, une jauge apparaît à son pied à la place du libellé. La longueur indique la proportion restante, l’or et le corail reprennent les seuils de dégâts. La jauge se vide quand la forteresse tombe. Les PV exacts restent lisibles dans le panneau de combat et la perte instantanée garde sa bulle existante.

![Quatre états à taille de jeu](essais/jauge_forteresse_v0291/Etats_de_la_forteresse.png)

[Forteresse de la Horde à 5 PV](essais/jauge_forteresse_v0291/Horde_mission_122_taille_native.png)

Dessiner la jauge dans la couche d’interface des légendes du plateau, 27 px sous le centre appuyé de la forteresse. Cadre 70 × 8 px, filet externe sombre de 1 px, intérieur 68 × 6 px. La largeur de remplissage suit les PV divisés par les PV maximum, arrondie au pixel, avec 2 px minimum quand il reste des PV. Deux traits fins indiquent 25 % et 50 %. Utiliser #C8D08C au-dessus de 50 %, #E2BE78 de plus de 25 % à 50 % et #EF8C7C de 0 à 25 %. À zéro, laisser le fond vide avec le contour corail. Le bâtiment, le souverain et la jauge chiffrée de combat gardent leur fonctionnement actuel.

Quarante captures dans les missions 2, 122 et 145, dans les deux factions. Les états mesurés sont 20, 10, 5 et 0 PV sur les captures mises en scène. Lors de la vague 1 jouée sans défense en mission 2, la forteresse passe réellement de 20 à 17 puis à 12 PV. L’essai affiche la bonne proportion et seuls les pixels dans la zone de la légende changent. Les suites ciblées de la forteresse et de la profondeur passent avec 17 189 contrôles réussis. Le porteur a accepté la jauge pour le prototype le 1er décembre 2026 (151a309b). Le branchement reste à faire.
