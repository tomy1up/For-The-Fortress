# Décor adverse dans les miniatures des citadelles

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (f61811e7), à brancher.

![Avant-après à taille de jeu](essais/miniatures_citadelles_v0275/Miniatures_citadelles_avant_apres.png)

[Écran complet de la mission 100](essais/miniatures_citadelles_v0275/Mission_100_ecran_complet.png)

## Dessin essayé

Pour les missions 81 à 100, les tours, étendards, portails et remparts de la citadelle sont ceux de la faction adverse. La forteresse située au bout du chemin appartient au joueur. Au Pont-levis, les deux versions utilisent les mêmes routes avec des textures de décor différentes.

Lire les pièces via `DecorArt.props(map_id, "citadel", faction_jouee)`. Ce chargement sélectionne déjà la faction adverse. Privilégier une tour puis un étendard parmi les pièces qui tiennent, puis la première pièce restante dans l’ordre du décor. Examiner chaque modèle avant une seconde occurrence. Limiter la sélection à trois pièces. Utiliser l’échelle et les marges de la [nécropole](Visuels_Miniatures_Necropole.md). Mettre les textures réduites en cache par texture source et dimensions pour distinguer deux variantes de même taille. Dessiner après la chaussée et avant les repères. Aucun fichier image d’exécution supplémentaire.

## Contrôles

Seize captures des missions 82, 94 et 100, avec la mission 140 en témoin, dans les deux factions. Les différences se limitent au décor de la miniature. Les deux paires du témoin sont identiques pixel par pixel. Les vingt cartes ont été contrôlées dans les deux factions pour les trois positions et l’identité des textures sources. Les suites de l’aperçu de campagne, du décor et de la Garnison passent avec 40 253 contrôles réussis.
