# Bouquetin des crêtes · Silhouette

Proposition du 28 novembre 2026 pour les Ardoises. Les cornes annelées, la barbe courte et les sabots fendus donnent son profil au Bouquetin. La robe sable et ardoise et les contours reprennent le registre du Loup et de l’Ours. La pose fixe sert de référence pour les appuis du cycle de marche et la tête basse au début de la charge.

- [Le Bouquetin en combat, à taille de jeu et en agrandi](essais/bouquetin_v0263/Bouquetin_sur_le_plateau.jpg)
- [PNG transparent du Bouquetin](../prototype/assets/enemies/rosters/bouquetin_des_cretes_v001.png)

## Réglages essayés

`enemy.neutral.ibex`, profil 13, utilise `prototype/assets/enemies/rosters/bouquetin_des_cretes_v001.png`. Cadre 526 × 560, ancre (154 ; 560), hauteur de référence 36,9 px. L’échelle 1,05 du modèle donne une hauteur d’environ 39 px sur le plateau. La copie d’essai retire la teinte provisoire pour ce profil et garde l’orientation gauche/droite actuelle de la pose fixe. Elle utilise la même ressource pour les deux factions. Claude Code doit adapter l’assertion de teinte provisoire du profil 13 au branchement.

48 captures sur la v0.263, missions 31 et 37, vague 3, dans les deux factions. Les deux sens ont été vérifiés à taille de jeu. Les tests ciblés donnent 267 contrôles de rendu et 974 contrôles d’attaquants réussis dans la copie, avec l’assertion de teinte d’essai adaptée au profil 13. La silhouette a été validée par le porteur le 28 novembre 2026 (f3c95498). La marche, la charge animée et la mort restent à produire.

## Consigne de l’illustration

Illustration générée avec l’outil intégré, à partir de l’Ours comme référence de style. Demande utilisée en anglais.

> Create a single original 2D alpine ibex enemy game sprite for the same indie isometric tower defense game as the provided bear style reference. Do not reproduce the bear, use that reference for bold dark outlines, clean angular color facets, vivid local tones and readable game proportions only. Transparent background, no ground, no shadow, no scenery, no text. Full animal silhouette, 3/4 lateral view facing right and very slightly towards the camera with mild downward perspective, the near side of torso visible. Clear silhouette between two long thick backward-curving ridged horns, one slightly behind the other; amber eye, broad muzzle, short beard, stocky shoulders, compact sure-footed mountain body and distinctly caprine legs with small dark cloven hooves. Four limbs anatomically joined, four legs differentiated by depth and value, natural planted alert pose, all hooves intact. Fur like muted warm sand and slate-taupe, dark umber limbs, pale tawny muzzle and cream saddle shading, near black outline, horns pale ochre with a few readable broad ridges. Slightly exaggerated proportions (strong neck and horns), coherent with the reference's hand-inked graphic cel-shaded stylized aesthetic and readable at 36px height, no noisy detail. Leave a small transparent margin on every side. Put only one complete ibex on the image.
