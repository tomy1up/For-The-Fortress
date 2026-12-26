# Prototype v0.345 — Le Maréchal, l'Éclaireur elfe et le Sanglier bougent avec leur vrai dessin, et dix marches sont corrigées

**En combat, côté Horde : deux nouvelles animations**
- Le Maréchal de l'Alliance, le boss, marche avec le dessin peint par Codex. Il garde son épée dans la même main dans les quatre directions, et sa grande cape suit le pas.
- L'Éclaireur elfe court avec une dague dans chaque main. Ses jambes ont été refaites : genoux arrondis, bottes en volume, bassin centré sous le buste.
- Chaque direction a sa propre peinture. Le survol suit leur corps, et non plus le cadre de leur image.

**Dans les deux factions : le Sanglier sauvage trotte**
- Il a une vue peinte par direction et regarde où il va. C'était une image fixe, tournée vers le bas même en montée.
- Sa taille à l'écran ne change pas. C'est le premier animal animé de cette façon.

**Dans les deux factions : dix marches déjà refaites sont corrigées**
- Le genou levé n'est plus coupé, et les bottes gardent leur contour à la jonction du tissu.
- Les cuisses descendent de sous la jupe au lieu de sortir sur le côté.
- Les bras à demi cachés sont peints en entier : aucun morceau coupé n'apparaît quand ils balancent.
- La hallebarde du Capitaine humain tremble nettement moins à chaque pas.
- Le marteau du Brise-remparts nain garde la même orientation par rapport à son corps dans les quatre directions. Codex l'a repeint vu de dos vers la droite (nord-est) et vu de face vers la droite (sud-est).
- Unités : Fantassin, Guerrier orc, Colosse, Garde royal, Garde noir, Brise-remparts, Chef de guerre, Capitaine orc, Éclaireur gobelin et Capitaine humain. Toutes ne sont pas concernées par chaque correction.

**Aucune règle ni valeur de jeu ne change.**

Animations et corrections de Claude Code sur les peintures de Codex, qui a relu les pièces cachées complétées des douze attaquants de faction ; celles des deux vues de gauche du Sanglier restent à relire. Adopté par le porteur les 25 et 26 décembre 2026 : Capitaine humain (« Oui, on la garde »), jambes et bras des dix unités (« Oui, avec le Capitaine »), Éclaireur elfe, Maréchal et marteau du Brise-remparts (« Oui, l'adopter »), Sanglier sauvage (« Oui, on le garde »). Fiches : `design/Decision_animation_3D_2026-12-21.md` et `design/Guide_animation_unites.md`.

## Contrôles

- **Régression complète**, sur le contenu réuni avec la v0.344 : 217 suites sur 217, 2 202 525 contrôles Godot, 22 tests Python.
- **Animations** : Brise-remparts, 110 contrôles sur 110. Maréchal, Éclaireur elfe et Sanglier regardés pose par pose, puis filmés en combat.
- **Vague dense** : mission 95 de la Horde, avec les Sangliers ajoutés par la v0.344 ; mission 62 dans les deux camps.
- **Régression visuelle** : 259 écrans comparés sur la version finale. Trois changent, comme prévu : les PV du boss de la mission 165 (v0.344) et deux vues du nain avec son nouveau marteau.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 254 sources conformes au projet. Face à la v0.344, 54 captures sur 1 049 changent : les unités de cette version, et la première arrivée à la forteresse, de nouveau montrée au bon instant.

## Limites

- Le Maréchal a la main droite en acier en sud-ouest et en cuir en nord-est, comme sur les peintures.
- L'Éclaireur elfe lève la dague de la main gauche en sud-est et de la main droite en sud-ouest, comme sur les peintures : elle change de main dans un virage. Signalé au porteur.
- Le Guerrier orc garde un petit saut de la main au raccord de la boucle, dans ses vues de dos.
- Treize unités seulement bougent ainsi : les douze attaquants des deux factions et le Sanglier. Les autres gardent leurs animations dessinées.
