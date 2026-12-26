# Animation des unités en 3D rendue en sprites

> **Pour animer une unité, suivre le [guide](Guide_animation_unites.md)**, qui fait foi pour la méthode depuis le 22 décembre 2026. Cette fiche garde l'historique de la décision et des deux versions de la marche du Guerrier orc. La chaîne de fabrication et l’intégration du 21 décembre décrites ci-dessous sont remplacées par celles du guide.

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

## Marche adoptée : peinture animée par le squelette 3D (22 décembre 2026)

Décision du porteur, 22 décembre 2026 : « Oui, on garde ». Cette marche remplace celle de la v0.333, dont il jugeait le rendu trop éloigné du dessin (traits absents, corps maigre, posture droite). Elle est au format décrit plus haut, avec les différences ci-dessous.

- **Haut du corps** : les peintures (sud-est et nord-est : `seed_se.png` et `seed_ne.png` de Codex, dans `design/essais/guerrier_iso/` ; sud-ouest : peinture de Codex du 22 décembre, `74d881c3`) sont découpées en pièces. Le squelette 3D place et incline chaque pièce à chaque pose. Le contour et les traits entre pièces sont retracés à épaisseur constante.
- **Jambes** : modélisées en volume (cuisse, rotule, revers, tige, pied), avec hanche, genou, cheville et orteils. Elles sont peintes avec les couleurs relevées dans les mêmes peintures.
- **Mouvement** : le talon se pose, le pied porte le corps à plat, puis pousse sur la pointe. Le rebond du corps est le même sur les deux pas.
- **Vues** : quatre vues réelles, sans miroir. Le porteur a refusé la première version, dont les vues de gauche étaient des miroirs : « mon orc qui a une hache en main droite ne doit pas l'avoir en main gauche après un virage, il doit garder sa cohérence physique intégrale durant toute sa présence ». La vue sud-ouest, d'abord composée par Claude Code, a été refusée sept fois pour son bras droit, puis peinte par Codex à la décision du porteur. La vue nord-ouest est composée avec les pièces de Codex (`design/unites_3d/enemy.horde.warrior/`). Le même pied se pose à la même pose dans les quatre directions.
- **Teintes** : la vue de dos est ramenée aux teintes de la face, égales à celles du sprite d'origine.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 63,32 (personnage d'environ 34 px en jeu), `foot` = (128 ; 208,8), `stride` = 17,466 px de jeu par cycle.
- **Survol** : la zone suit le corps visible (`body` = 42, 61, 159, 156 dans la case de 256 px), et non la case entière.
- **Poids** : 5,3 Mo pour les quatre planches.

**Essais écartés** : le modèle 3D rendu avec des teintes ajustées, puis des jambes découpées dans la peinture et pivotées à plat. Des morceaux de peinture ne font pas une jambe : les cuisses se tordaient et les bottes sortaient de la jupe.

**Outils** : la chaîne a été réécrite pour servir à toutes les unités, dans `prototype/tools/animation_3d/` (`python unite.py tout enemy.horde.warrior`). Rejouée sur l'orc, elle recouvre les planches adoptées par le porteur à 99,2 % en moyenne et 99,0 % au minimum, dans les vues sud-est et nord-est. Les essais d'origine sont hors dépôt, dans `C:\Projet\.tools\essai3d\`.

**Contrôles**
- Pieds : pendant l'appui à plat, ils glissent de 0,26 px en jeu d'après le modèle, et de 0,3 à 0,4 px sur les images rendues.
- Haut du corps : identique à la version validée par le porteur, au décalage vertical du rebond près.
- Combat : 180 images de la mission 41 et 180 de la mission 62 à 60 images/s, avec virages, dans les quatre directions. Les recouvrements avec les défenseurs sont corrects.
- Vitesse ×2 : contrôlée en gardant une image sur deux de cette séquence, soit environ 17 images par cycle. Le mouvement reste lisible de face et de dos.
- Tests : régression complète 215/215 (2 199 408 contrôles, 17 tests Python), validateur 92 dossiers et 0 problème.
- Régression visuelle : 251 captures, 51 références différentes de la v0.333, toutes regardées. Seuls les orcs y changent. Références renouvelées, puis recontrôlées sans écart.
- Jeu exporté : 1 240 contrôles de sources et 1 049 captures sans erreur, après correction du survol, que la première vérification avait refusé.

## Fantassin humain (22 décembre 2026)

Décision du porteur, 22 décembre 2026 : « Oui, on la garde », à la première présentation. Il avait choisi cette unité le même jour (« Oui, le Fantassin »).

- **Peintures** : les quatre orientations fixes de Codex du 16 décembre (`design/essais/gardes_v0325/fantassin.png`, commit `3ef8bb45`), séparées sans retouche. Publiée en v0.335. Aucune vue composée ni en miroir ; épée dans la main droite partout.
- **Squelette** : modèle de l'orc, épaules resserrées. Rien n'a été envoyé à Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 58,81 (personnage d'environ 34 px en jeu), `foot` = (128 ; 208,8), `stride` = 16,222 px de jeu par cycle, `body` = 64, 60, 128, 157. Quatre planches, 5,0 Mo.
- **Planches retirées avec son accord** : `walk.png`, `walk_up.png` et `walk_down.png` (6,5 Mo), conservées dans Git.

## Colosse troll (22 décembre 2026)

Décision du porteur, 22 décembre 2026 : « Oui, on la garde », à la première présentation. Il avait choisi cette unité le même jour (« Le Colosse troll »).

- **Peintures** : les quatre orientations fixes de Codex du 17 décembre (`design/essais/siege_v0326/siege_colosse.png`, commit `99914681`), séparées sans retouche. Masse dans la main droite partout. Le pied gauche en nord-ouest est peint du mauvais côté (relevé par le porteur) ; il ne sert pas, les jambes étant refaites en volume.
- **Squelette** : modèle de l'orc, bras droit resserré. Rien n'a été envoyé à Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 58,96 (personnage d'environ 34 px en jeu), `foot` = (128 ; 209,6), `stride` = 19,877 px de jeu par cycle, `body` = 63, 61, 137, 160. Quatre planches, 6,2 Mo.
- **Nouveau dans la chaîne** : trait de Codex gardé au lieu d'être retracé, bottes d'armure (bande, clous, bout large), épaulière lointaine attachée au buste.
- **Planches retirées avec son accord** : `walk.png`, `walk_up.png` et `walk_down.png` (8,2 Mo), conservées dans Git. Publiée en v0.336 à sa demande (« Oui, publie »).

## Brise-remparts nain (23 décembre 2026)

Décision du porteur, 23 décembre 2026 : « Oui, on la garde », à la deuxième présentation. Il avait choisi cette unité le 22 décembre (« Le Brise-remparts nain »). À la première, il a jugé l'animation « parfaite » hormis trois défauts, corrigés depuis : textures manquantes entre la barbe et le bras, buste sud-ouest vu de face, jambes désaxées sous le buste.

- **Peintures** : les quatre orientations fixes de Codex du 17 décembre (`design/essais/siege_v0326/siege_brise-remparts.png`, commit `abe96da9`). Marteau dans la main droite partout. **Retouches de Claude Code** : bassin sud-ouest tourné vers la gauche, flancs cachés dessinés ; script et peinture d'origine dans `design/unites_3d/enemy.alliance.siegebreaker/references/`.
- **Squelette** : modèle de l'orc. Rien n'a été envoyé à Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 62,23 (personnage d'environ 34 px en jeu, marteau compris), `foot` = (128 ; 200,3), `stride` = 17,642 px de jeu par cycle, `body` = 47, 60, 160, 150. Quatre planches, 6,1 Mo.
- **Nouveau dans la chaîne** : bottes de plusieurs matières, armure rigide, jonctions de traits, morceaux cachés peints à part, recentrage du buste au-dessus des jambes, contrôle de cet axe.
- **Réserve signalée au porteur** : la tête du marteau garde le même angle à l'écran en sud-est et en sud-ouest, comme dans les peintures.
- **Planches retirées avec son accord** : `walk.png`, `walk_up.png` et `walk_down.png` (5,7 Mo), conservées dans Git. Publiée en v0.337 à sa demande (« Oui, publie »).
- **Marteau du nord-est (26 décembre 2026)** : le porteur a demandé le 24 décembre que la face plate soit tournée vers le dos du nain. Repeint par Codex (`e0284845`, trois images). Claude Code a rendu et installé la seule vue nord-est ; le marteau passe devant le casque, la prise et le manche sont inchangés. 110 contrôles sur 110. Montré au porteur le jour même.
- **Marteau du sud-est (26 décembre 2026)** : en voyant cette marche, le porteur a relevé que le marteau du sud-est « n'est pas positionné correctement par rapport aux autres positions ». La tête y est peinte comme au sud-ouest, d'un quart de tour à côté de l'axe avant-arrière du nain. Repeint par Codex (`901f7b1b`, six images avec le raccord du nord-est), sur la demande du porteur de passer par lui (« il faut pas hésiter à demander ») et d'après la maquette `references/maquette_marteau_se.png`. Vues sud-est et nord-est rendues et installées, les deux autres planches inchangées ; le marteau ne touche ni le casque ni le visage, le bras reste fermé au coude. 110 contrôles sur 110. **Adopté par le porteur le 26 décembre 2026** (« Oui, l'adopter »).

## Capitaine humain (23 décembre 2026)

Décision du porteur, 23 décembre 2026 : « Oui, on la garde », à la première présentation de la marche. Il avait choisi cette unité le même jour (« Le Capitaine humain ») et relevé un défaut sur la peinture avant toute animation : « attention la hache est tordue ».

- **Peintures** : livraison de Codex `ac232cc7` (branche `art/codex`), sud-ouest repeint en trois quarts et hallebarde droite dans les quatre vues. **Finitions de Claude Code** : plastron sous le manche, contours manquants, bague du fer, restes bleus autour du pouce, or et bleu du sud-ouest accordés au sud-est ; script et peintures d'origine dans `design/unites_3d/enemy.alliance.garrison/references/`.
- **Squelette** : modèle de l'orc. Rien n'a été envoyé à Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 63,3 (personnage d'environ 34 px en jeu), `foot` = (128,0 ; 210,0), `stride` = 20,006 px de jeu par cycle, `body` = 42, 71, 169, 149. Quatre planches, 5 Mo.
- **Nouveau dans la chaîne** : arme à deux mains rigide (`deux_mains`) et sa mesure sur les images, traits prolongés sous les pièces de devant (`trait.suite`).
- **Rigidité** : dans les deux vues de face, l'écart entre les mains varie de 0,2 px au plus et l'angle avec le manche de 0,16° au plus sur les 48 poses. De dos, une main ou les deux sont cachées : contrôle à l'œil seulement.
- **Réserves signalées au porteur** : bottes un peu plus larges que sur la peinture, surtout de dos ; acier et bleu plus sombres de dos, comme dans la peinture.
- **Planches retirées avec son accord** : `walk.png`, `walk_up.png` et `walk_down.png` (7,3 Mo), conservées dans Git. Publiée en v0.338 à sa demande (« Oui, publie »).
- **Bras repris le 24 décembre 2026**, avec son accord (« Oui, corrige ») : l'arme et les bras montaient et descendaient deux fois par pas à contretemps du buste, comme chez le Chef de guerre. Réglage `deux_mains.rebond: 0` : la plus forte secousse passe de 3,8–4,7 px à 0,9–1,1 px dans les quatre vues ; aucun pixel ne change en dehors des bras et de l'arme.
- **Bottes reprises le 24 décembre 2026**, à sa demande (« cette botine parfois perd de la texture à la jonction de la jambe, ca se joue sur quelques pixels ») : le contour de la jambe s'arrêtait avant de toucher le tabard. Il passe maintenant entier derrière le tissu, dans les quatre vues (`trait.raccord`). Seuls des pixels de trait manquants ont été ajoutés.
- **Genou repris le 25 décembre 2026**, à sa demande (« le genou est tronqué comme si un rectangle empechait le genou de monter ») : de dos, un masque destiné à cacher la hanche coupait en biais la cuisse et la genouillère quand le genou se lève. La limite suit maintenant le squelette et reste arrondie (`jambes.commun.genou`). 22 poses changent en nord-est et 20 en nord-ouest, uniquement autour du genou ; aucune de face ; aucun pixel retiré. Le porteur : « ca me parait propre par contre lors de la montée du genou je vois qu'il manque un chouillat de contour ou de texture encore ».
- **Creux du genou levé repris le 25 décembre 2026**, à cette demande : un ou deux pixels de fond clignotaient entre la cuisse, la ceinture et l'avant-bras. Le trait remplit maintenant ce creux progressivement, de dos seulement.
- **Marche corrigée adoptée par le porteur le 25 décembre 2026** (« Oui, on la garde ») : bras, bottes, genou et creux. Pas encore publiée.

## Garde royal (23 décembre 2026)

Décision du porteur, 23 décembre 2026 : « Oui, on la garde », à la première présentation de la marche. Il avait choisi cette unité le même jour (« Le Garde royal »), puis demandé d'avancer sans Codex, à court de quota : « si tu peux faire sans lui fait, sinon mets de cote dans le document pour lui transmettre les instructions qu'il executera lorsqu'il le pourra ».

- **Peintures** : étude de Codex `design/essais/gardes_v0325/royal.png`, séparée en quatre vues. **Retouches de Claude Code**, faute de quota chez Codex : épée du sud-ouest retournée dans le sens de la marche et poing droit redessiné ; bouclier agrandi de dos (1,22 en nord-est, 1,11 en nord-ouest) et complété ; bracelet doré au poignet droit de dos ; épée du nord-ouest tournée de 26° et peinte en entier. Script et peintures d'origine dans `design/unites_3d/enemy.alliance.guard/references/`. Le porteur a adopté la marche avec ces retouches ; Codex les relira à son retour.
- **Squelette** : modèle de l'orc. Rien n'a été envoyé à Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 61,35, `foot` = (128,0 ; 195,1), `stride` = 18,215 px de jeu par cycle, `body` = 58, 51, 133, 155. Quatre planches, 5 Mo.
- **Nouveau dans la chaîne** : bouclier sanglé à l'avant-bras (`bras_bouclier`), arme et bouclier peints en entier et pris tels quels, tissu retiré derrière une jambe (`coupe`), bois et cuir sombres distingués du trait.
- **Bouclier** : son inclinaison varie de ±2,3° au plus pendant la marche, mesurée sur les images dans les quatre vues.
- **Réserve signalée au porteur** : le poing droit du sud-ouest est un peu plus simple que le trait de Codex.
- **Planches retirées avec son accord** : `walk.png`, `walk_up.png` et `walk_down.png` (6,4 Mo), conservées dans Git. Publiée en v0.339 à sa demande (« Oui, publie »).

## Garde noir (23 décembre 2026)

Décision du porteur, 23 décembre 2026 : « Oui, on la garde », à la première présentation de la marche. Il avait choisi cette unité le même jour (« Le Garde noir »). Faite sans Codex, toujours à court de quota.

- **Peintures** : étude de Codex `design/essais/gardes_v0325/noir.png`, séparée en quatre vues. **Retouches de Claude Code** : épée du sud-ouest retournée dans le sens de la marche, avec la main droite peinte par Codex en nord-ouest ; bouclier agrandi de dos (1,2 en nord-est ; 1,1 en largeur et 1,18 en hauteur en nord-ouest) et complété ; épée du nord-ouest tournée de 32° et peinte en entier ; cape violette complétée derrière les jambes. Script et peintures d'origine dans `design/unites_3d/enemy.horde.guard/references/`. Le porteur a adopté la marche avec ces retouches ; Codex les relira à son retour.
- **Squelette** : modèle de l'orc. Rien n'a été envoyé à Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 60,29, `foot` = (128,0 ; 195,1), `stride` = 17,9 px de jeu par cycle, `body` = 49, 49, 151, 157. Quatre planches, 5,5 Mo.
- **Nouveau dans la chaîne** : cape derrière les jambes, avec un balancement en retard (`cape`, `cape_balance`) ; unité sombre (`trait.clarte`) ; genouillère à plaque foncée (`ecusson`) ; outils communs `retouche.py` et `etude.py`.
- **Réserves signalées au porteur** : la cape paraît plus large que sur le dessin, car les jambes la découvrent en marchant ; la main droite du sud-ouest est plus brune que dans les autres vues.
- **Planches retirées avec son accord** : `walk.png`, `walk_up.png` et `walk_down.png` (5,4 Mo), conservées dans Git. Publication en v0.340 demandée le même jour (« Oui, publie »).

## Chef de guerre orc (24 décembre 2026), adopté par le porteur

Unité choisie par le porteur (« Le Chef de guerre orc »). **Adoptée le 24 décembre** après la correction du bras (« sinon ca va me parait bien »), avec une remarque : à ×1, elle saccade très légèrement (voir plus bas). Faite sans Codex, toujours à court de quota.

- **Peintures** : étude de Codex `design/essais/chefs_v0326/`, séparée en quatre vues. **Retouches de Claude Code** : bout de manche mal aligné retiré de dos, hache peinte en entier ; pointe en trop retirée de l'épaulière en sud-ouest ; bague de métal du manche remplacée par du bois en sud-est ; cape complétée derrière les jambes de face. Script et peintures d'origine dans `design/unites_3d/enemy.horde.warchief/references/`.
- **Squelette** : modèle de l'orc. Rien n'a été envoyé à Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 66,51, `foot` = (128,0 ; 197,2), `stride` = 24,843 px de jeu par cycle, `body` = 57, 62, 141, 149. Quatre planches, 6 Mo.
- **Nouveau dans la chaîne** : cape qui couvre le dos et passe devant les jambes de dos (`cape_devant`), cape de face peinte en entier sans prolongement (`trait.cape_seule`), tête nue (`trait.tete_nue`).
- **Retour du porteur, 24 décembre** : « on est bon sauf pour un truc, je trouve que l'animation du bras est trop rapide […] pas coordonné avec les mouvements physiques de son corps et de sa marche ». Vérifié : la hache et les bras tremblaient deux fois par pas à contretemps du buste. Corrigé (`deux_mains.rebond`) : plus forte secousse de l'arme ramenée de 3,6–4,4 px du rendu à 0,9–1,1, le niveau du buste ; il ne reste qu'un balancement par cycle, celui des épaules. La vidéo en gros plan montrée ce jour-là jouait en plus la marche cinq fois trop vite (0,6 s par cycle au lieu de 3,1 s) ; elle suit désormais l'allure du jeu.
- **Saccade à ×1** (porteur, 24 décembre) : « en x1 ca saccade TRES légèrement comme si on était sur du 10fps ». Mesuré : ce boss lent, à longue foulée, ne montre que 15 poses par seconde à ×1, contre 24 à 89 pour les sept autres marches. À la vitesse minimale ×1,5 (`Decision_vitesse_combat_2026-12-24.md`), il en montre 23.
- **Réserves** : bottes refaites en volume, plus simples que le dessin (genouillère à chevron presque toujours cachée par la jupe, métal plus lisse) ; de dos, le bout du manche ne ressort plus sous le bras droit.
- **Anciennes planches** : `walk.png`, `walk_up.png` et `walk_down.png` (9,3 Mo) retirées avec l'accord du porteur (« Oui, publie »), publiées dans la v0.341 le 24 décembre 2026.

## Capitaine orc (24 décembre 2026), adopté par le porteur

Adopté à la première présentation (« Oui, on la garde »). Fait sans Codex, à court de quota.

- **Peintures** : sud-est `design/essais/garnison/capitaine_orc_v001.png` ; trois petites vues de `design/essais/garnison/orientations/`, agrandies ×2,95 et accordées au sud-est par Claude Code, avec le bois et le bord cachés du bouclier de dos. Scripts et peintures d'origine dans `design/unites_3d/enemy.horde.garrison/references/`.
- **Squelette** : modèle de l'orc, sans Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 59,41, `foot` = (128,0 ; 196,2), `stride` = 17,639 px de jeu par cycle, `body` = 42, 48, 173, 159.
- **Élimination** : la chute dessinée du sud-est montrait l'ancien dessin ; le fondu commun la remplace dans les quatre directions. `death_se.png` retirée avec l'accord du porteur (« Oui, supprimer »).
- **Réserve** : les trois vues agrandies partent de petits dessins ; leur netteté a été relue par Codex le 26 décembre 2026, rien à reprendre.

## Éclaireur gobelin (24 décembre 2026), adopté par le porteur

Première unité qui court. Adopté à la première présentation (« Oui, on la garde »). Fait sans Codex.

- **Peintures** : quatre vues de `design/essais/eclaireurs_v0326/scout_gobelin.png` ; liseré de détourage retiré et écharpe prolongée sous le menton en sud-est, aucune partie visible repeinte.
- **Squelette** : modèle de l'orc, sans Tripo. Appui court et bond entre deux appuis (`appui`, `marche.course`).
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 62,28, `foot` = (128,0 ; 203,0), `stride` = 28,333 px de jeu par cycle, `body` = 55, 61, 143, 151.
- **Réserves signalées au porteur avant son accord** : coude droit levé en sud-est, comme sur la peinture, alors qu'il est baissé ailleurs (82° d'écart) ; écart moyen des pieds de 33,1 px en sud-est et 32,7 en sud-ouest, pour 32 admis par un seuil réglé sur des marches.
- **Anciennes planches** : `walk.png`, `walk_up.png` et `walk_down.png` (5,4 Mo) retirées avec l'accord du porteur (« Oui, supprimer »).

## Maréchal de l'Alliance (24 décembre 2026), adopté par le porteur

Jugé « bien mieux » par le porteur après la correction de l'épée, puis adopté le 26 décembre après la reprise ci-dessous (« Oui, l'adopter »). Fait sans Codex, à court de quota. Prévu dans la v0.344.

- **Peintures** : étude de Codex `design/essais/chefs_v0326/`, séparée en quatre vues. Cape des deux vues de face complétée derrière les jambes par Claude Code, relue par Codex le 26 décembre 2026. Script et peintures d'origine dans `design/unites_3d/enemy.alliance.marshal/references/`.
- **Squelette** : modèle de l'orc, sans Tripo.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 56,66, `foot` = (128,0 ; 210,0), `stride` = 17,908 px de jeu par cycle, `body` = 70, 56, 122, 164. Quatre planches, 5,3 Mo.
- **Retour du porteur** : saccade de l'épée en bout de balancement. La dernière pose de la marche commune était fausse au bras droit ; corrigée, puis Fantassin, Brise-remparts et Colosse rendus de nouveau avec la même correction (« sinon c'est bon », avec le marteau du nord-est à repeindre par Codex).
- **Reprise du 26 décembre 2026**, avant publication, adoptée par le porteur le même jour : genou et bottes au réglage des dix autres unités ; parties cachées complétées dans les quatre vues (plumet, col, flanc, ceinture et tassette au sud-ouest ; bord de cape, flanc, avant-bras et poing éloignés de dos). Fait par Claude Code à partir des peintures de Codex, relu par lui le 26 décembre 2026, rien à reprendre.
- **Réserve** : main droite en acier en sud-ouest, en cuir en nord-est, comme sur les peintures.
- **Anciennes planches** : `walk.png`, `walk_up.png` et `walk_down.png` (8,9 Mo) retirées avec l'accord du porteur le 26 décembre (« Oui, supprimer »).

## Éclaireur elfe (25 décembre 2026), adopté par le porteur

Adopté le 25 décembre (« Oui, l'adopter »), après une dizaine de retours, presque tous sur les jambes. Prévu dans la v0.344.

- **Peintures** : quatre vues de `design/essais/eclaireurs_v0326/scout_elfe.png`. Peintures d'origine dans `design/unites_3d/enemy.alliance.scout/references/`.
- **Squelette** : modèle de l'orc pour le tronc et les bras.
- **Jambes** : modèle Tripo créé par le porteur et Claude Code à partir de la seule peinture sud-est (accord du porteur, 25 décembre). Il fournit la botte (`jambes_maillage.npz`) ; le pantalon est refait d'un seul tenant. Méthode et réglages : étape 4 bis du guide.
- **Réglages** : 48 poses, cases de 256 × 256 px, `display_height` = 59,70, `foot` = (128,0 ; 208,8), `stride` = 43,455 px de jeu par cycle, `body` = 64, 65, 133, 154. Quatre planches, 4,8 Mo.
- **Reprise du 26 décembre 2026**, après l'adoption : garde de la dague éloignée dessinée dans les deux vues de dos ; une masse sombre y ressortait de la cape. Les deux planches de face ne changent pas.
- **Contrôles** : 137 sur 139. Les deux alertes restantes : teinte de la tunique, peinte plus sombre de dos ; main éloignée à demi cachée par la cape en nord-est, mesurée sur sa partie visible.
- **Réserve** : la dague levée est dans la main gauche en sud-est et dans la main droite en sud-ouest, comme sur les peintures ; elle change donc de main dans un virage.
- **Anciennes planches** : `walk.png`, `walk_up.png` et `walk_down.png` (6,6 Mo) retirées avec l'accord du porteur le 26 décembre (« Oui, supprimer »).

## Genoux, bottes, bras et cuisses des dix unités (25 décembre 2026), adoptés par le porteur

Adopté après huit présentations (« Oui, avec le Capitaine »), à sa demande (« Oui, corrige-les »). Prévu dans la v0.344. Fait sans Codex.

- **Unités** : Fantassin, Guerrier orc, Colosse, Garde royal, Garde noir, Brise-remparts, Chef de guerre, Capitaine orc, Éclaireur gobelin et Capitaine humain. Seules les planches de marche et les réglages changent ; règles, vitesses et équilibrage sont intacts.
- **Genoux et bottes** : genou levé qui n'est plus tranché, contour des bottes qui passe entier derrière le tissu, genou moins haut sur le Colosse et l'Éclaireur gobelin, anneau de cheville qui suit la botte.
- **Bras** : membres peints en entier sous le torse (Colosse, Éclaireur gobelin, Brise-remparts), pour qu'aucun morceau n'apparaisse coupé quand le bras balance. Codex a relu ces pièces complétées par Claude Code le 26 décembre 2026 (`611429f0`) : rien à reprendre.
- **Cuisses** : la cuisse descend de sous la jupe au lieu de sortir sur le côté. De dos : Colosse, Guerrier orc, Fantassin, Éclaireur gobelin, Capitaine humain. De face : Colosse, Guerrier orc, Fantassin, Éclaireur gobelin.
- **Causes, remèdes et réglages** : [guide d'animation](Guide_animation_unites.md), étape 6 et registre.

## Points ouverts

- **Autres unités** : le porteur a demandé le 22 décembre 2026 de consigner la méthode et de l'industrialiser pour les prochaines unités ; c'est l'objet du [guide](Guide_animation_unites.md). Leur ordre reste à décider par lui (O-033).

- **Abonnement Tripo.** Il a été pris par le porteur, puis résilié ; il reste actif jusqu'au 21 janvier 2027. Les modèles sont à exporter avant cette date. D'après les conditions de Tripo, les modèles créés pendant l'abonnement restent la propriété du porteur et ne servent pas à entraîner leurs modèles.
