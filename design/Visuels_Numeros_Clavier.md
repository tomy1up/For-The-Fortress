# Repères de case au clavier

Maquette du 1er décembre 2026 sur la v0.291. Les chiffres s’affichent dans un cartouche en forme de touche, relié au bord du losange. Le cadre et le chiffre de la case sélectionnée sont dorés. Les autres cadres sont vert grisé. En mission 145, le cartouche de la case 3 se rattache à la pointe droite du losange pour éviter le Sapeur placé devant cette case.

![Comparatif après la touche 5](essais/touches_cases_v0291/Repères_après_touche_5.png)

[Mission 145 en plein écran](essais/touches_cases_v0291/Mission_145_taille_native.png)

Garder le dessin dans _draw_slot_numbers, dans la couche d’interface, avec les 2,5 s d’affichage et les 0,4 s d’effacement actuels. Cartouche de 18 × 16 px, angles coupés à 2 px et chiffre de 12 px. Fond #22372F et filet #8EB1A6 pour une autre case. Fond #423822 et filet doré #F4D28C pour la case sélectionnée. Un trait mince rejoint la pointe du losange.

Le centre est par défaut 10 px sous la pointe basse. Si le rectangle du cartouche (20 × 18 px avec marge) rencontre l’encombrement fixe d’un défenseur, essayer le côté droit puis le gauche, à 36 px du centre de la case. Les rectangles des défenseurs sont déduits de la silhouette de repos et couvrent les deux orientations pour éviter de déplacer le repère au fil des poses. Si aucun décalage n’est libre, conserver la position basse pour garder le repère associé à sa case. Ce test ne couvre pas le déplacement des ennemis, la forteresse ni tous les placements possibles.

Seize captures dans les missions 2, 122 et 145, dans les deux factions. La touche 5 sélectionne la même case et affiche les six numéros pendant 2,5 s. Les images avec et sans maquette sont identiques après expiration. Les 249 088 contrôles des suites de lisibilité et de raccourcis passent avec la maquette désactivée. Le porteur a accepté les cartouches pour le prototype le 1er décembre 2026 (1fe19d92). Le branchement reste à faire.

## Dégagement des cartouches sur la v0.294

Maquette acceptée pour le prototype par le porteur le 2 décembre 2026. Quand les places usuelles sont prises ou qu’elles touchent un autre losange, essayer le bas droit puis le bas gauche. Le trait court continue de rejoindre le bord de la case d’origine. La couleur de la case sélectionnée, les dimensions et la durée d’affichage suivent le dessin intégré.

![Comparatif à taille de jeu dans les missions 2 et 145](essais/touches_cases_v0294/Touches_v0294_comparatif.png)

### Placement

- Après les places actuelles, ajouter les centres `(26, 22)` et `(−26, 22)` par rapport au centre de la case.
- Pour chaque place en diagonale, relier la pointe du trait à `(±13, 6,5)` sur le losange et à `(∓4, −8)` par rapport au centre du cartouche.
- Dans l’ordre des cases, chercher le premier rectangle qui reste dans la zone de carte avec sa marge, qui ne touche ni un défenseur, ni une touche déjà posée, ni un losange voisin. Les places en diagonale écartent aussi une zone de protection autour de la forteresse (de −40 à +45 horizontalement et de −65 à +22 verticalement autour de son centre).
- En l’absence de place entièrement libre, choisir parmi les positions usuelles encore libres de cartouche. Préférer un rectangle sans contact avec un défenseur, puis un rectangle sans contact avec un losange voisin, puis l’ordre usuel.

### Contrôles et limites

Sur 1 600 configurations (200 missions, deux factions et quatre peuplements), les 9 600 cartouches donnent les [mesures suivantes](essais/touches_cases_v0294/Mesures.json).

| Contact mesuré | Rendu actuel | Proposition |
| --- | ---: | ---: |
| Encombrement fixe d’un défenseur | 612 | 308 |
| Losange voisin | 290 | 4 |
| Autre cartouche | 0 | 0 |
| En dehors de la zone de carte | 0 | 0 |

Les intersections utilisent le rectangle du cartouche avec un pixel de marge. Elles incluent donc les frôlements des losanges et des rectangles de repos, selon un critère plus large qu’une comparaison par pixels opaques. En dernier recours, un cartouche peut encore passer sur un défenseur ou toucher la forteresse. Le cas de la touche 1 près de la forteresse de la mission 145 reste visible hors du recadrage de la planche.

Douze captures Godot en 1280 × 800 dans les missions 2 et 145, en préparation, à partir de la sélection par les touches 2 et 5. Les 41 924 contrôles du test des repères passent sur la v0.294 de référence. La règle proposée est vérifiée par relevé des emplacements et par maquette. Branchement et régression de la règle intégrée à faire après validation.
