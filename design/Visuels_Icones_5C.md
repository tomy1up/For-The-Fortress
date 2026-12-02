# Icônes de bonus du lot 5C

Maquette sur la v0.294 validée pour le prototype par le porteur le 2 décembre 2026. Les cartes conservent leurs effets chiffrés et leurs textes de règle. Le pictogramme principal permet de repérer l’effet. La pastille précise la condition. Pour une contrepartie, la flèche vers le bas est attachée à la statistique réduite.

![Icônes intégrées aux maquettes de cartes](essais/icones_interface_lot5/Lot_5C_en_situation.png)

![Pastilles de condition à taille native](essais/icones_interface_lot5/Lot_5C_pastilles.png)

Les 13 effets sont dessinés en 24 et 32 px et les 26 pastilles en 16 px. Les motifs de condition restent identifiables par leur forme. Le cadre teinté aide à distinguer le type de condition : défenseur, cible, déclenchement ou contrepartie. La lecture fine reste portée par le libellé et le détail de la carte.

## Points de branchement

- Sur une offre, utiliser une case de 32 px pour l’effet. `or` dispose d’une version native de 24 px dans l’inventaire. La centrer dans cette case. Dans les bonus acquis, utiliser les versions de 24 px à taille native.
- Ancrer la pastille dans le coin inférieur de la case de l’effet auquel elle s’applique, avec 4 px de débord à droite et en bas. Réserver l’espace correspondant avant le texte et entre les lignes.
- Pour **Vétérans** (R-08), le chevron double signale la catégorie. Le seuil exact varie selon la faction et reste dans le texte.
- Pour **Vue dégagée** (R-17), conserver la part de bonus des autres défenseurs côté Horde. La pastille de portée longue qualifie la ligne à +20 %.
- Pour **Élite sacrifiée** (R-25), poser la pastille Vétérans sur le gain et la flèche de contrepartie sur la baisse. Garder les deux seuils propres à la faction dans le texte.
- Pour **Pacte de sang** (H-12), la perte par vague concerne uniquement les PV de la forteresse. Poser la flèche sur cette ligne. Si le déclenchement est déjà écrit sur la même ligne, cette flèche suffit.

## Contrôles

`python prototype/tools/check_icons.py --lot 5C` valide les 52 PNG du lot. Le contrôle global valide les 117 PNG des trois lots. Chaque dessin de 5C conserve un pixel de marge. Contraste sur fond de panneau de 5,3 à 11,4 pour 1. Les 150 entrées du manifeste (75 bonus dans deux factions) ont des fichiers pour les effets principaux, les contreparties et les conditions répertoriées. La vérification porte sur les ressources et les compositions sur captures. Le contrôle en jeu suit le branchement.
