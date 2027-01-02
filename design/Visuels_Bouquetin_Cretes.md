# Bouquetin des crêtes · Silhouette

Proposition du 28 novembre 2026 pour les Ardoises. Les cornes annelées, la barbe courte et les sabots fendus donnent son profil au Bouquetin. La robe sable et ardoise et les contours reprennent le registre du Loup et de l’Ours. La pose fixe sert de référence pour les appuis du cycle de marche et la tête basse au début de la charge.

- [Le Bouquetin en combat, à taille de jeu et en agrandi](essais/bouquetin_v0263/Bouquetin_sur_le_plateau.jpg)
- [PNG transparent du Bouquetin](../prototype/assets/enemies/rosters/bouquetin_des_cretes_v001.png)

## Marche et charge dans quatre vues · 2 janvier 2027

**Adoptées par le porteur le 2 janvier 2027 (« Oui, l'adopter »).** Une peinture de Codex par direction, sans miroir ni inclinaison du moteur. Cette section remplace les planches et l'inclinaison décrites plus bas dans « Marche » et « Charge » ; la silhouette fixe et l'élimination ne changent pas.

- Marche : quatre temps, rythme approuvé le 28 novembre 2026, 48 poses par vue, foulée 15,931 avant l'échelle 1,05 (16,7 px affichés).
- Charge : tête abaissée de 3 / 5,7 / 8,4 / 10,8°, épaules engagées, sabots levés plus haut. 24 poses pour les degrés 1 à 3, 48 pour le degré 4. Règles et durées inchangées.
- Sources : `design/unites_3d/enemy.neutral.ibex/`. Teintes des vues sud-ouest et de dos accordées au sud-est ; au nord-ouest, pointe de la corne proche écartée du garrot.
- Lecture des planches de charge en arrière-plan dès le premier Bouquetin : sans elle, la première charge figeait l'image environ 0,4 s.
- Contrôles : les 48 poses des quatre vues pour la marche et les quatre degrés, sur planches ; deux combats filmés à ×1,5, mission 31 (Alliance) et mission 35 (Horde), vague 6.
- Limite : de dos, la charge se remarque moins que de face.

## Réglages essayés

`enemy.neutral.ibex`, profil 13, utilise `prototype/assets/enemies/rosters/bouquetin_des_cretes_v001.png`. Cadre 526 × 560, ancre (154 ; 560), hauteur de référence 36,9 px. L’échelle 1,05 du modèle donne une hauteur d’environ 39 px sur le plateau. La copie d’essai retire la teinte provisoire pour ce profil et garde l’orientation gauche/droite actuelle de la pose fixe. Elle utilise la même ressource pour les deux factions. Claude Code doit adapter l’assertion de teinte provisoire du profil 13 au branchement.

48 captures sur la v0.263, missions 31 et 37, vague 3, dans les deux factions. Les deux sens ont été vérifiés à taille de jeu. Les tests ciblés donnent 267 contrôles de rendu et 974 contrôles d’attaquants réussis dans la copie, avec l’assertion de teinte d’essai adaptée au profil 13. La silhouette a été validée par le porteur le 28 novembre 2026 (f3c95498). La marche, la charge animée et la mort restent à produire.

## Consigne de l’illustration

Illustration générée avec l’outil intégré, à partir de l’Ours comme référence de style. Demande utilisée en anglais.

> Create a single original 2D alpine ibex enemy game sprite for the same indie isometric tower defense game as the provided bear style reference. Do not reproduce the bear, use that reference for bold dark outlines, clean angular color facets, vivid local tones and readable game proportions only. Transparent background, no ground, no shadow, no scenery, no text. Full animal silhouette, 3/4 lateral view facing right and very slightly towards the camera with mild downward perspective, the near side of torso visible. Clear silhouette between two long thick backward-curving ridged horns, one slightly behind the other; amber eye, broad muzzle, short beard, stocky shoulders, compact sure-footed mountain body and distinctly caprine legs with small dark cloven hooves. Four limbs anatomically joined, four legs differentiated by depth and value, natural planted alert pose, all hooves intact. Fur like muted warm sand and slate-taupe, dark umber limbs, pale tawny muzzle and cream saddle shading, near black outline, horns pale ochre with a few readable broad ridges. Slightly exaggerated proportions (strong neck and horns), coherent with the reference's hand-inked graphic cel-shaded stylized aesthetic and readable at 36px height, no noisy detail. Leave a small transparent margin on every side. Put only one complete ibex on the image.

## Marche · 120 poses

Le cycle part de la silhouette validée. Les sabots arrière et avant se posent successivement. Le cycle conserve au moins deux appuis. Le sabot qui porte le poids accompagne la progression sur la route, puis se replie pendant son retour. La tête, les épaules et le bassin bougent avec les appuis. La phase dépend de la distance parcourue.

L’essai reprend les deux variantes de pente et l’inclinaison de 13,3° des marches de l’Ours et de la Tortue. Le corps tourne d’un bloc autour de l’ancre. Le changement gauche-droite reste instantané au virage.

- [Descente, virage et montée en combat, Alliance à ×1](essais/bouquetin_marche_v0263/Bouquetin_marche_alliance_x1.gif)
- [Relecture accélérée, Alliance à ×2](essais/bouquetin_marche_v0263/Bouquetin_marche_alliance_x2.gif)
- [Relecture côté Horde à ×1](essais/bouquetin_marche_v0263/Bouquetin_marche_horde_x1.gif)

Les deux planches de 60 images sont dans `design/essais/bouquetin_marche_v0263/`. Cadre 132 × 118, ancre (50 ; 106), hauteur d’affichage 51 px, foulée de 16 px en mode distance. Le validateur a été lancé après copie des planches dans `assets/animations/enemy.neutral.ibex/` dans un projet isolé. Le jeu choisit `walk_up` lorsqu’il monte à l’écran. L’essai ajoute le Bouquetin à `ROUTE_TILTED_WALKERS`.

432 captures sur la mission 31, vague 3, dans les deux factions. La relecture à ×2 prend une image de combat sur deux. Vérification de 2 880 contours à taille de jeu sur les deux pentes, avec miroir et décalages d’un demi-pixel. Aucun fragment opaque isolé aux seuils testés. Validateur à zéro problème sur 72 dossiers. Les suites bibliothèque, marche et pose fixe totalisent 1 781 contrôles réussis. Marche validée par le porteur le 28 novembre 2026 (6b9c4c9b). La pose spéciale de charge et la mort restent à animer.

## Charge · Mise en mouvement et récupération

Proposition sur la v0.264. Le Bouquetin abaisse la tête et engage les épaules, avec des sabots qui se lèvent davantage entre deux appuis. La tête et les cornes suivent la même déformation autour de l’encolure. Le mouvement revient progressivement à la marche. La phase de foulée reste liée à la distance et garde la même ancre d’une posture à l’autre.

- [Charge en ligne droite, Alliance](essais/bouquetin_charge_v0264/Bouquetin_charge_alliance.gif)
- [Charge après un virage, Horde](essais/bouquetin_charge_v0264/Bouquetin_charge_horde.gif)
- [Comparaison à vitesse de déplacement identique](essais/bouquetin_charge_v0264/Bouquetin_charge_comparatif.jpg)

Les quatre degrés de posture sont dans `essais/bouquetin_charge_v0264/enemy.neutral.ibex.charge_*`. Chacun comporte une planche `walk` et `walk_up` de 60 images. Ils partagent avec la marche le cadre 132 × 118, l’ancre (50 ; 106), la hauteur 51 px et la foulée 16 px. Dans la copie d’essai, sélectionner le degré le plus proche de l’effort visuel, nul en marche, pendant la charge propre au profil 13 (`charged`, `boost_until` et `boost_rate` égal à `Attackers.CHARGE_RATE`). Le raccord à l’aller dure 0,28 s, et le retour commence 0,33 s avant la fin du bonus de vitesse. Les deux fondus suivent une interpolation douce dans le temps de combat. L’orientation, l’inclinaison et la phase sont calculées comme pour la marche. Les planches sont des ressources de rendu, et le profil d’ennemi reste `enemy.neutral.ibex`.

492 captures sur la mission 31 en v0.264, avec comparaison des deux rendus dans chaque faction. L’essai amène les PV à 45 % à un instant choisi, puis laisse le moteur déclencher la charge réelle. Les positions, les changements de sens et les durées correspondent entre rendus. Les journaux confirment 2 secondes de charge à +70 % de vitesse. 11 520 contrôles de contour à taille de jeu, sans fragment aux seuils testés. Validateur à zéro problème sur 76 dossiers. Bibliothèque, marche et attaquants de biome passent, soit 2 492 contrôles. Charge validée par le porteur le 28 novembre 2026 (3fd547c7). La mort reste à animer.

## Élimination · Poussière au sol

Le Bouquetin garde sa dernière posture, y compris en charge, et sa silhouette s’efface en 0,15 s. Une petite bouffée de poussière et quelques gravillons restent au sol pendant 0,25 s. Des éliminations proches partagent un seul effet pour dégager la route.

- [GIF en combat, une élimination en charge et trois éliminations groupées](essais/bouquetin_elimination_v0264/Bouquetin_elimination_en_combat.gif)
- [Comparatif du groupe après le fondu](essais/bouquetin_elimination_v0264/Bouquetin_elimination_groupe.jpg)

La planche `effect.ibex_elimination/death` comprend 15 images de 92 × 68, ancre (46 ; 46), hauteur d’affichage 68 px avant échelle 0,77. L’essai reprend le regroupement de la Garnison à moins de 43 px et 45 ms, avec agrandissement de 14 % par ennemi supplémentaire jusqu’à trois. Utiliser l’ancre d’élimination et l’âge visuel déjà calculé avec le délai de projectile. Cet habillage remplace les particules provisoires du profil 13. Si le Bouquetin est en charge à l’élimination, mémoriser le début et la fin du bonus de vitesse dans l’événement visuel pour retrouver le degré de posture à figer. Le fondu conserve les dimensions de la silhouette.

152 captures sur la v0.264, mission 31 dans les deux factions. Les éliminations sont déclenchées par le moteur avec des dégâts injectés à l’instant choisi. Les deux rendus ont les mêmes positions et résultats. Le journal confirme un seul effet partagé pour le groupe de trois. Validateur à zéro problème sur 77 dossiers. Les trois suites ciblées passent, soit 318 contrôles. Le porteur valide le rendu de l’élimination le 28 novembre 2026 (9ce24ce7).
