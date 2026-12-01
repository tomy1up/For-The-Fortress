# Repères de case au clavier

Maquette du 1er décembre 2026 sur la v0.291. Les chiffres s’affichent dans un cartouche en forme de touche, relié au bord du losange. Le cadre et le chiffre de la case sélectionnée sont dorés. Les autres cadres sont vert grisé. En mission 145, le cartouche de la case 3 se rattache à la pointe droite du losange pour éviter le Sapeur placé devant cette case.

![Comparatif après la touche 5](essais/touches_cases_v0291/Repères_après_touche_5.png)

[Mission 145 en plein écran](essais/touches_cases_v0291/Mission_145_taille_native.png)

Garder le dessin dans _draw_slot_numbers, dans la couche d’interface, avec les 2,5 s d’affichage et les 0,4 s d’effacement actuels. Cartouche de 18 × 16 px, angles coupés à 2 px et chiffre de 12 px. Fond #22372F et filet #8EB1A6 pour une autre case. Fond #423822 et filet doré #F4D28C pour la case sélectionnée. Un trait mince rejoint la pointe du losange.

Le centre est par défaut 10 px sous la pointe basse. Si le rectangle du cartouche (20 × 18 px avec marge) rencontre l’encombrement fixe d’un défenseur, essayer le côté droit puis le gauche, à 36 px du centre de la case. Les rectangles des défenseurs sont déduits de la silhouette de repos et couvrent les deux orientations pour éviter de déplacer le repère au fil des poses. Si aucun décalage n’est libre, conserver la position basse pour garder le repère associé à sa case. Ce test ne couvre pas le déplacement des ennemis, la forteresse ni tous les placements possibles.

Seize captures dans les missions 2, 122 et 145, dans les deux factions. La touche 5 sélectionne la même case et affiche les six numéros pendant 2,5 s. Les images avec et sans maquette sont identiques après expiration. Les 249 088 contrôles des suites de lisibilité et de raccourcis passent avec la maquette désactivée. Le porteur a accepté les cartouches pour le prototype le 1er décembre 2026 (1fe19d92). Le branchement reste à faire.
