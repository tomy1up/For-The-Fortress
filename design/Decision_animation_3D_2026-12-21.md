# Animation des unités en 3D rendue en sprites

## Décision

Décision du porteur, 21 décembre 2026 : les unités sont animées en 3D rendue en sprites. Cette règle remplace celle du 18 décembre 2026, qui imposait de dessiner chaque pose image par image et interdisait les marionnettes articulées.

Le modèle est créé à partir des vues de référence de Codex, puis gréé et animé dans Blender. Il est ensuite rendu en isométrique, avec la palette, les traits et le contour du jeu. Les animations dessinées actuelles restent en jeu jusqu'à leur remplacement contrôlé.

## Pourquoi

- **Le dessin pose par pose n'a pas abouti.** Du 18 au 21 décembre, trois tours de 24 poses dessinées pour la marche du Guerrier orc ont été jugés « pas fluides du tout » par le porteur. Chaque pose, générée séparément, ne se raccorde pas au pixel près à la suivante, et le joueur pourra zoomer jusqu'à ×2.
- **Le rendu 3D est fluide.** Un premier essai avec un orc libre de droits (CC0, Quaternius) a été jugé « parfaitement fluide » le 21 décembre.
- **Notre orc a été reproduit fidèlement.** Le modèle a été créé à partir des trois vues de Codex (face, profil, dos). Le porteur l'a jugé concluant le 21 décembre : « Concluant, on avance ».

## Répartition

Décision du porteur, 21 décembre 2026. **Codex** fournit les vues de référence (face, profil, dos, armes) et juge le rendu. **Claude Code** se charge du modèle, du squelette, des animations, du rendu et de l'intégration au jeu.

## Chaîne de fabrication

Les outils sont hors du dépôt, dans `C:\Projet\.tools\essai3d\`.

1. **Références (Codex).** Codex fournit les vues de face, de profil (côté droit, visage tourné vers la droite) et de dos du personnage, en 1 280 px sur fond transparent, ainsi que l'arme à part.
2. **Modèle (Tripo, mode « Images multi-vues vers 3D »).**
   - La vue de face va dans la case « Avant », le profil dans « Droite », le dos dans « Retour ».
   - Le modèle est créé en **privé**, avec le modèle H3.5, un maillage Ultra et 300 000 polygones.
   - La texture est générée sans PBR, avec l'option « Supprimer l'éclairage ».
   - Il est exporté en GLB.
3. **Squelette et marche (`rig_tripo.py`).**
   - Les articulations sont relevées sur la vue de face du modèle et les poids sont calculés par distance aux os.
   - La marche de référence (`source_marche48.json`, 48 images par cycle) est transférée sur notre squelette.
   - Pour le Guerrier orc, la tête est relevée de 15° et agrandie ×1,25, pour garder les proportions du dessin.
4. **Arme (`hache_main.py`).** L'arme est placée dans la main droite, dans une pose fixe par rapport au buste.
5. **Rendu (`rendu_rig.py`).**
   - Caméra orthographique isométrique 2:1, case de 256 px, personnage de 174 px de haut.
   - Ombrage en aplats, couleurs ramenées à la palette du dessin.
   - Le rendu produit aussi des passes d'aplat et de profondeur.
6. **Traits et contour (`traits2d.py`).** Les traits intérieurs sont tracés aux ruptures de profondeur, c'est-à-dire là où un membre passe devant un autre. Le contour de silhouette fait 4 px dans la case de 256.

## Contrôles

- Chaque animation est contrôlée en vidéo à 60 images/s, à taille de jeu (environ 34 px de haut) et au zoom ×2, y compris le raccord de fin de cycle.
- Le rendu est comparé au dessin de référence de Codex : silhouette, couleurs, lisibilité du visage et de l'arme.
- Pour la marche, l'avance au sol est calée sur la foulée mesurée, soit 85 px par cycle dans la case de 256, environ 16,6 px en jeu.

## Intégration au jeu : marche du Guerrier orc (21 décembre 2026)

- **Dossier** : `prototype/assets/animations/enemy.horde.warrior/`, au format de `design/Format_animations.md`, avec `directions` = `four`. Quatre planches sans miroir, `walk_se`, `walk_sw`, `walk_ne` et `walk_nw`, car la hache est dans la main droite ; `walk` reprend la vue sud-est.
- **Poses** : 48 par cycle, comme Codex le recommandait, dans des cases de 128 × 128 px. Les rendus sont faits en 256 px puis réduits en alpha prémultiplié.
- **Orientation du squelette dans Blender** : 90° pour le sud-est, 0° pour le sud-ouest, 180° pour le nord-est, 270° pour le nord-ouest.
- **Cadrage commun** : échelle fixe (`ortho_scale` = 17) et racine du squelette ancrée en (128, 205) dans la case de rendu, soit `foot` = (64 ; 102,5). Le point d'appui est ainsi le même dans les quatre vues.
- **Taille** : le personnage mesure environ 30,8 px de jeu, comme l'ancienne marche dessinée, d'où `display_height` = 47,51.
- **Avance** : `mode` = `distance` et `stride` = 14,28 px de jeu par cycle. La foulée est mesurée sur le pied posé dans la vue sud-est, pour qu'il ne glisse pas.
- **Import** : `mipmaps/generate=true` dans chaque `.import`, comme les autres planches d'unités ; Godot écrit `false` par défaut.
- **Publication** : v0.333.
- **Assemblage** : `planches_jeu.py`, hors dépôt, produit les quatre planches et `animation.json`.
- **Contrôlé** : le validateur indique 92 dossiers et 0 problème. Les suites `test_animation_library`, `test_enemy_art`, `test_elimination_signal` et `test_enemy_walk` passent. Les captures en combat (mission 41, Alliance) montrent les quatre vues, les virages et les recouvrements avec un défenseur placé devant. Vidéo en jeu à 60 images/s.
- **Anciennes planches** : `walk.png`, `walk_up.png` et `walk_down.png` (marche dessinée, 2,5 Mo) ont été retirées du dossier le 21 décembre avec l'accord du porteur ; elles restent dans l'historique Git.

## Points ouverts

- **Retouches demandées par Codex** : filet sombre sous le bandana et à la mâchoire, reflet clair sur le tranchant, hache légèrement écartée vers l'extérieur.
- **Abonnement Tripo.** Il a été pris par le porteur, puis résilié ; il reste actif jusqu'au 21 janvier 2027. Les modèles sont à exporter avant cette date. D'après les conditions de Tripo, les modèles créés pendant l'abonnement restent la propriété du porteur et ne servent pas à entraîner leurs modèles.
