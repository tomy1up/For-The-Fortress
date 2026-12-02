# Icônes de combat du lot 5A

Le porteur a validé pour le prototype la première planche de style le 2 décembre 2026. Le même jour, le porteur a validé le lot complet pour le prototype. Il est prêt pour le branchement.

![Lot complet à taille de jeu](essais/icones_interface_lot5/Lot_5A_en_situation.png)

Les 14 pictogrammes sont dans [le dossier d’assets](../prototype/assets/ui/icons/). Les six motifs du pilote sont repris dans leurs versions validées. Les huit nouveaux se distinguent par leur silhouette, notamment le rayon d’effet et la portée sur le plateau, ainsi que l’explosion et la brûlure.

| Motif ajouté | Lecture |
| --- | --- |
| Trois silhouettes | Nombre d’ennemis |
| Étoile d’impact | Explosion |
| Trajectoire avec un point de rebond et une flèche | Rebond |
| Volute recourbée | Malédiction |
| Flamme à cœur clair | Brûlure |
| Cadre à coins ouverts autour de trois points | Nombre de cibles touchées |
| Anneau circulaire à flèches sortantes | Rayon d’effet |
| Deux chevrons vers le haut | Niveau du défenseur |

Le contrôle du lot complet avec `check_icons.py --lot 5A --planche` donne 39 fichiers attendus, 39 livrés, 0 à revoir. Le contraste mesuré sur fond de panneau va de 6,4 à 13,2 pour 1. Chaque PNG garde une marge minimale d’un pixel. Les 16 PNG du pilote sont identiques aux originaux. Les extraits sont composés sur des captures de la v0.294 et les deux échantillons de dégâts sur la durée illustrent les pictogrammes. Le contrôle interactif reste à faire après branchement.

## Planche de style validée

Essai initial du 2 décembre 2026 sur la v0.294.

![Comparatif à taille réelle](essais/icones_interface_lot5/Planche_style_5A.png)

La maquette montre le panneau de mission, la prévision de vague et la fiche du défenseur. Les nombres restent visibles en permanence. Les deux valeurs ajoutées à la fiche du défenseur illustrent uniquement l’encombrement de la cadence et de la portée. L’infobulle gardera les libellés complets après branchement.

| Motif | Lecture |
| --- | --- |
| Pile de pièces | Or de combat |
| Cœur | Points de vie des ennemis |
| Tour crénelée | Vie de la forteresse et dégâts qu’elle subit |
| Épée | Dégâts directs |
| Chronomètre | Intervalle entre deux attaques |
| Ellipse avec un point central et un rayon | Portée sur le plateau |

Les [PNG d’essai](essais/icones_interface_lot5/style_5a/) suivent le [format commun](Format_icones_interface.md). Le contrôle officiel sur un exemplaire temporaire de l’inventaire filtré au périmètre de la planche compte 16 fichiers conformes à leurs tailles natives, dont six à 16 px. Les contrastes mesurés sur le fond du panneau vont de 6,4 à 11,8 pour 1. Chaque dessin conserve au moins un pixel de marge. Le comparatif est une maquette sur capture. Le rendu interactif, les infobulles et les boutons désactivés seront contrôlés après intégration.
