# Repères compacts sur les cartes à plusieurs entrées

Maquette du 1er décembre 2026 sur la v0.291. Un cartouche compact affiche le numéro de l’entrée et son effectif annoncé, par exemple « 2 │ ×6 ». La flèche au départ du trajet reprend la couleur du cartouche et de la prévision. Un filet plus épais distingue l’entrée qui recevra le plus d’ennemis si elle est seule en tête. En combat, les cartouches affichent le numéro. Le survol de la prévision ou d’un cartouche remplit ce dernier et surligne le trajet. L’inspection d’un ennemi remplit le cartouche de son entrée.

![Comparatif sur deux et trois entrées](essais/reperes_routes_v0291/Deux_et_trois_entrees.png)

[Mission 124 en plein écran](essais/reperes_routes_v0291/Mission_124_taille_native.png)

Réutiliser le tracé de la flèche à entrée unique, avec entry_color(index). Dessiner la flèche sous les volumes et le cartouche dans la couche d’interface existante. Le cartouche mesure 24 px de hauteur, 28 px de large pour le numéro seul et au moins 64 px avec l’effectif. L’effectif commence à x + 35 et sa largeur peut agrandir le cartouche. Rayon des coins 4 px. Fond #10271F, filet de 1 px et filet de 2 px si le plus grand effectif est unique. Utiliser l’aire visible comme zone de survol. Garder la hauteur du bord inférieur et la séparation automatique des cartouches.

Vingt-quatre captures dans les missions 2, 123 et 124, dans les deux factions. Les effectifs, le ciblage par survol et l’entrée de l’ennemi inspecté concordent avec la v0.291. Seuls les cartouches et les abords des départs de route changent. La mission 2 à entrée unique est identique sans le lot précédent. Les suites ciblées des libellés, des cartes à trois routes et de la lisibilité passent avec la maquette activée, avec 257 892 contrôles réussis. Le porteur a accepté les cartouches pour le prototype le 1er décembre 2026 (99264595). Le branchement reste à faire.
