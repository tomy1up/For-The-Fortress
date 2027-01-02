# Taupe des galeries · Pose fixe

Pose approuvée par le porteur le 28 novembre 2026 (786499f8) pour le profil 17, `enemy.neutral.mole`, qui apparaît à partir de la vague 3 des missions 131 à 140. Le dos est bas, les pattes avant larges et les griffes ivoire. Le museau rose et les reflets froids du pelage se détachent du décor minier.

[Avant-après sur le plateau](essais/taupe_v0270/Taupe_sur_le_plateau.png) · [Dessin source transparent](essais/taupe_v0270/source_taupe.png)

Le PNG de plateau `prototype/assets/enemies/rosters/taupe_des_galeries_v001.png` fait 81 × 50 px. Cadre (0, 0, 81, 50), ancre (37, 50), hauteur 36,5 px avant l’échelle 0,85 du profil, soit environ 31 px sur le plateau. Au branchement, retirer la teinte provisoire du profil 17 et adapter l’assertion correspondante.

80 captures de la vague 4 sur la v0.270 avant et après remplacement, missions 131 et 134, Alliance et Horde. Les positions, orientations et états de passage sous terre relevés sont identiques avant et après. Les pixels de quatre monticules isolés sont identiques entre les deux versions. Les trois suites ciblées totalisent 6 987 contrôles réussis dans la copie d’essai, dont le chapitre Éboulement complet pour les deux factions. La marche en surface est proposée ci-dessous. Le passage sous terre est présenté à la fin de la fiche. L’élimination est présentée à la fin de la fiche.

Dessin produit avec l’outil d’image intégré, à partir de la Tortue gardienne comme référence de style. Consigne utilisée

> Create one ORIGINAL animal game sprite, the Tunnel Mole, for the same stylized 2D isometric fantasy tower defense game as the turtle reference (style reference only). A stocky low quadrupedal mole facing screen right in a shallow three-quarter overhead view; broad compact wedge of charcoal-violet velvety fur, slight slate-blue highlights, a protruding blunt pink nose and two tiny eyes, small barely visible ears or no outer ears. Two unmistakable oversized splayed shovel-like forepaws with thick ivory digging claws and both small hind feet planted under the hips; near paw in clear silhouette, far paw separated with readable perspective. Low forward digging stance and compact torso, recognizable as a mole at a 31-pixel game height. Use a bold clean dark outline, angular cel shading in larger graphic blocks, sparing fur tufts, matte color. Same visual language as the turtle, but anatomically a natural mole, no shell. No helmet, no clothing, no instruments, no crystal accessories, no dirt mound or particles, no ground, no shadow or glow. Single entire creature, no text, actual fully transparent background and generous margins.

## Marche en surface

Deux planches de 64 poses, walk et walk_up, avec une foulée de 16 px liée à la distance parcourue. Appuis décalés entre les pattes avant et arrière, léger transfert de poids entre l’épaule et la hanche. La montée utilise une vue de trois quarts dos avec la même phase de foulée. Cellule de 90 × 68 px, ancre (40, 56), hauteur de cadre de 45 px. La silhouette est dessinée pour la pente. Le moteur n’applique aucune inclinaison supplémentaire dans l’essai.

512 captures retenues sur la v0.270, vague 4 des missions 131 et 134 dans les deux factions. La mission 131 montre la marche de face et l’entrée dans le sol. La mission 134 montre la marche de dos sur une montée après un passage sous terre. Le montage conserve le monticule du jeu. Les 3 072 contrôles de contour à taille native ne révèlent aucun fragment isolé de plus d’un pixel. Le validateur signale zéro problème sur 78 dossiers. Les quatre suites ciblées totalisent 2 775 contrôles réussis dans la copie d’essai, avec l’assertion de planche provisoire du profil 17 adaptée.

- [Marche côté Alliance](essais/taupe_marche_v0270/Taupe_marche_alliance.gif)
- [Marche côté Horde](essais/taupe_marche_v0270/Taupe_marche_horde.gif)
- [Dessin de la vue de dos](essais/taupe_marche_v0270/source_dos.png)

Dessin de dos produit avec l’outil d’image intégré à partir de la Taupe approuvée. Consigne utilisée

> Draw a matching rear three-quarter view of this exact approved game mole for the same isometric 2D game. The mole crawls away toward upper right. Camera sees its back and rump near lower left, the top of its body and the near broad forepaw at upper right, not a frontal face. Keep anatomy very close to the reference: low wide dark violet furry body, two large cream-clawed splayed forepaws attached at the shoulders, two smaller cream-clawed hind feet under the rump, short unexceptional tail if visible, pink nose hidden or only a sliver in profile. Four feet total with distinct toe endpoints and natural partial occlusion. Slight top-down 3/4 isometric camera. Broad graphic angular fur planes, bold charcoal outline, consistent purple/slate palette, shape legible at 31px high. One complete mole, actual transparent cutout, no ground or shadows, no visible haze, no spotlight, no text.

Marche validée le 29 novembre 2026 (98444613). Copier animation.json, walk.png et walk_up.png de ce lot dans assets/animations/enemy.neutral.mole/.

## Marche à quatre vues

Marche adoptée par le porteur le 1er janvier 2027 (« Oui, on la garde »), à 31 px de haut. Elle remplace les deux planches décrites ci-dessus. Publiée en v0.357 ; les anciennes `walk.png` et `walk_up.png` sont retirées avec l'accord du porteur (« Oui, publie »).

- **Dessins** : le sud-est est l'illustration validée, les trois autres vues sont de Codex (`9ffdc9f8`), acceptées par le porteur le 1er janvier 2027 (« Oui, les six »). Quatre vues réelles, aucune en miroir, trois griffes à chaque patte.
- **Planches** : `walk_se`, `walk_sw`, `walk_ne`, `walk_nw`, 48 poses de 256 × 256 px, foulée de 16,338 px avant l'échelle 0,85, soit 13,9 px affichés (13,6 avant). Ordre des pattes inchangé : chaque patte arrière se pose, puis l'avant du même côté un quart de cycle plus tard.
- **Taille** : 31 px affichés, comme la pose fixe validée. L'ancienne marche en faisait environ 25.
- **Passage sous terre** : effets, durées et règles inchangés. `sunk_pose` mesure maintenant la descente sur le corps et non sur la case ; `BURROW_DEPTH` garde le rythme validé le 29 novembre 2026. Comparé à l'ancienne marche aux mêmes instants : une sortie et une entrée sur la mission 131, une entrée de dos sur la 134.
- **Regardé** : les 192 poses ; combat sur les missions 131 et 134 dans les deux camps, sur la 138 côté Horde, virages, élimination, vitesses ×1,5 et ×2.
- **Vue nord-ouest** : aucune route des missions 131 à 140 ne monte vers la gauche. Regardée en Héroïque, mission 172, vague 4, dans les deux camps (1er janvier 2027) ; c'est la seule mission trouvée où la Taupe monte de ce côté, parmi les dix des Mines et les dix rappels héroïques suivants.
- **Contrôles** : ceux de la v0.357, dans [ses notes](essais/v0357_release_notes.md). Deux captures de référence renouvelées (mission 134 à 13 s, les deux camps) ; seule la Taupe y change.
- **Pour reprendre** : réglages dans `design/unites_3d/enemy.neutral.mole/unite.json`, scripts des calques dans `C:/Projet/.tools/animation_3d/enemy.neutral.mole/` (`face.py`, `dos.py`, `config.py`), rendu `quadrupede/essai7/`.

## Passage sous terre

Un bourrelet de terre se forme quand la Taupe s’enfonce. Le monticule roule sur la route en rejetant quelques cailloux vers l’arrière, puis s’affaisse à la remontée. La marche conserve sa phase et reprend dès la réapparition. Le prototype conserve les positions de combat, les fenêtres où la Taupe est ciblable et la règle de la dernière case. Le monticule reste l’indicateur pendant la phase souterraine.

Trois planches pour effect.mole_burrow, cellules de 116 × 72 px, ancre (58, 53), hauteur de cadre 43 px. warning joue les 24 poses d’entrée en progress sur les 0,20 premières cases sous terre. walk joue les 48 poses du monticule en mode distance (foulée de 16 px projetés). rise joue les 24 poses de sortie sur les 0,21 premières cases en surface, en convertissant cette progression en âge de planche. La pose courante de la marche est décalée puis rognée au ras du sol à l’entrée et à la sortie. Orienter les projections de terre d’après le sens à l’écran, en gardant le montage purement visuel.

544 captures de la vague 4 sur la v0.270, missions 131 et 134, Alliance et Horde. L’enfouissement, le déplacement souterrain et la remontée sont visibles dans les quatre séquences. La mission 134 montre la remontée sur une pente. Le validateur signale zéro problème sur 79 dossiers. Les quatre suites ciblées totalisent 4 561 contrôles réussis dans la copie d’essai.

- [Passage sous terre côté Alliance](essais/taupe_souterrain_v0270/Taupe_souterrain_alliance.gif)
- [Passage sous terre côté Horde](essais/taupe_souterrain_v0270/Taupe_souterrain_horde.gif)

Passage sous terre validé le 29 novembre 2026 (720f1976), à brancher.

## Élimination

À l’impact visuel, la Taupe s’affaisse puis s’efface au point d’appui en 0,18 s. Un souffle gris et quelques éclats de roche retombent sur place. Le signal dure 0,32 s et reste distinct du monticule brun qui avance pendant l’enfouissement.

Proposition de branchement après validation. Jouer effect.mole_elimination/death en remplacement des particules génériques du profil 17. La planche contient 24 poses de 96 × 66 px, ancre (48, 45), hauteur de cadre 41 px et échelle d’effet 0,84. Garder la dernière pose de marche et le sens du trajet pour l’affaissement. En cas d’arrivée visuelle différée du projectile, garder cette pose entière jusqu’à l’impact. L’essai regroupe les effets d’élimination distants de 26 px et de 65 ms au plus.

216 captures de combat sur la v0.270, missions 131 et 134, vague 4, Alliance et Horde. Chaque capture montre une seule élimination déclenchée en surface. On voit la descente de face sur la 131 et la montée de dos sur la 134. Validateur à zéro problème sur 80 dossiers et 1 309 contrôles ciblés réussis dans la copie d’essai.

- [Élimination côté Alliance](essais/taupe_elimination_v0270/Taupe_elimination_alliance.gif)
- [Élimination côté Horde](essais/taupe_elimination_v0270/Taupe_elimination_horde.gif)

Élimination validée le 29 novembre 2026 (2e73e8ce), à brancher.
