# Pictogrammes dans les bonus acquis

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. Les mêmes motifs que dans les offres permettent de retrouver les effets déjà actifs. Ils s’affichent à gauche des chiffres. Une flèche rouge sur le motif de portée indique par exemple que **Cadence effrénée** augmente la cadence et réduit la portée.

![Avant-après avec quatre bonus acquis](essais/bonus_acquis_v0294/Bonus_acquis_avant_apres.png)

[Voir les sept bonus en Héroïque à taille de jeu](essais/bonus_acquis_v0294/Bonus_acquis_Heroique.png)

## Pour le branchement

Dans `_update_bonus_panel`, reprendre les associations validées de `design/icones_interface.json` dans les cartes de l’inventaire. Dans la maquette, les pictogrammes de 24 px partent du bord gauche des effets actuels, avec un pas vertical de 28 px. Les pastilles de 16 px se placent à (13, 13) sur l’effet concerné. Sur **Pluie de feu**, cibles et rayon sont côte à côte sur la première ligne et les dégâts secondaires gardent leur pictogramme sur la deuxième. Comme dans les offres, la flèche de **Pacte de sang** marque la tour.

Réserver 40 px à gauche des chiffres et de la portée de l’effet, ou 59 px pour Pluie de feu. Conserver les titres, les portraits des bénéficiaires et les boutons aux mêmes positions. La mise en page conserve les textes en entier, avec une police ajustée sur les effets les plus longs. La colonne de pictogrammes est rattachée à la carte pour disparaître en même temps qu’elle à l’ouverture du détail.

## Contrôle

Les 75 bonus des deux factions ont été essayés dans les dispositions de trois à huit cartes, soit 988 présentations contrôlées. La huitième carte sert de cas de charge, tandis que la capture héroïque illustre le plafond actuel de sept bonus. Les 24 captures sont à 1280 × 800. Les différences restent entre le nom et les portraits. Douze ouvertures et fermetures du détail ont conservé le focus du bon bouton au retour et gardé la partie d’essai identique. Les suites de choix, de défilement et de cache du panneau totalisent 302 contrôles de référence réussis. [Mesures](essais/bonus_acquis_v0294/Mesures.json)
