# Pictogrammes par effet dans les arbres de talents

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. Le joueur retrouve les pictogrammes de caractéristiques du lot 5A au centre des talents. La tour désigne les PV de forteresse, le viseur la portée, l’épée les dégâts directs, le zigzag les rebonds, l’éclat les explosions et le motif violet les malédictions. Le détail du talent garde le chiffre, ses bénéficiaires et son prérequis.

![Comparatif des pictogrammes à taille de jeu](essais/icones_talents_v0294/Talents_avant_apres.png)

[Écran Alliance](essais/icones_talents_v0294/Talents_Alliance.png) · [Écran Horde](essais/icones_talents_v0294/Talents_Horde.png)

## Pour le branchement

Réutiliser la classification existante de `MetaScreen._glyph_for`. Les valeurs 0, 1, 3, 4, 5 et 6 correspondent à `forteresse`, `degats`, `rebond`, `malediction`, `explosion` et `portee`. Un effet mixte conserve la catégorie déjà affichée. Les PNG de 24 px se dessinent en (9, 4) dans les boutons de 42 px, à leur échelle native. Garder la couleur originale des pictogrammes. Opacité de 100 % lorsque le nœud est investi ou disponible, 64 % sinon et 44 % quand le profil est indisponible. Dessiner ensuite les badges d’état, les étoiles et les repères de focus existants. La grille à quatre colonnes, les flèches droites et les rangs gardent leur placement.

## Contrôle

Douze captures Godot à taille native, soit les deux factions avec profil neuf, talents investis et profil indisponible. Les écarts d’image sont confinés aux anciennes et nouvelles zones de dessin de 378 nœuds. Les états, rangs, coordonnées, badges, descriptions au survol et focus clavier ont été comparés sur chaque écran. Les profils en mémoire restent identiques. Les trois suites d’origine totalisent 808 contrôles réussis (états, rangées et lisibilité). [Mesures](essais/icones_talents_v0294/Mesures.json)
