# Prototype v0.338 — Le Capitaine humain marche avec son vrai dessin

**En combat, côté Horde**
- Le Capitaine de garnison humain marche avec le dessin peint par Codex : casque, barbe, épaulières, cape bleue, pan à chevrons et hallebarde viennent directement des peintures de l'unité.
- C'est la première unité qui tient son arme à deux mains : le manche reste droit entre les mains pendant toute la marche, y compris après un virage. La main droite reste près du talon et la main gauche près du fer dans les quatre directions.
- Son armure reste rigide ; ses bottes d'acier à bandes d'or sont refaites en volume, avec une vraie pose du talon et une poussée sur la pointe.
- Chaque direction a sa propre peinture, sans image retournée.
- Le survol suit son corps, et non plus le cadre de son image.

**Aucune règle ni valeur de jeu ne change.**

Unité choisie par le porteur le 23 décembre 2026. Avant l'animation, il a relevé que la hallebarde était tordue : Codex l'a redressée dans les quatre vues et a repeint le sud-ouest. Marche adoptée à la première présentation (« Oui, on la garde »), publication demandée le même jour. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

**Pour les prochaines unités** : `design/Guide_animation_unites.md` est complété avec les leçons du Capitaine (arme à deux mains, bords des pièces, parties cachées par une main, couleurs d'une vue repeinte à part). Six autres unités ont déjà une étude de Codex à quatre orientations.

## Contrôles

- **Animation** : 93 contrôles réussis sur 95. Les deux autres signalent un acier et un bleu plus sombres de dos : c'est l'ombre de la peinture, gardée telle quelle.
- **Manche** : dans les deux vues de face, l'écart entre les mains varie de 0,2 px au plus sur les 48 poses, et l'angle avec le manche de 0,16° au plus.
- **Combat** : missions 95 et 99, vague 5, filmées à 60 images/s côté Horde, quatre passages avec virages.
- **Survol** : le test automatique contrôle aussi le Capitaine ; six défauts volontaires sur six détectés.
- **Unités déjà adoptées** : Guerrier orc, Fantassin humain, Colosse troll et Brise-remparts nain refaits avec la chaîne complétée, sans un pixel d'écart sur deux poses par direction.
- **Régression visuelle** : 255 captures. Six changent, celles où le Capitaine apparaît (mission 94, côté Horde) ; regardées, puis références mises à jour.
- **Régression complète** : 215 suites sur 215, 2 200 210 contrôles Godot, 17 tests Python.
- **Paquet** : 1 244 contrôles de sources et 1 049 captures sans erreur. Face à la v0.337, cinq captures changent au-delà du numéro de version, de quelques pixels d'effets animés. Le Capitaine a été contrôlé à part dans le jeu exporté (mission 94, côté Horde) : sept captures sur sept identiques à celles des sources.

## Limites

- Quelques finitions du dessin sont de Claude Code, pas de Codex : plastron sous le manche, contours manquants, couleurs du sud-ouest accordées aux autres vues. Les peintures d'origine sont conservées.
- Dans les deux vues de dos, une main ou les deux sont cachées par le corps : la rigidité y est contrôlée à l'œil, pas mesurée.
- Les bottes sont un peu plus larges que sur la peinture, surtout de dos.
- La cape est peinte avec le buste : elle suit le corps, mais ne flotte pas.
- Cinq unités seulement marchent ainsi : le Guerrier orc, le Fantassin humain, le Colosse troll, le Brise-remparts nain et le Capitaine humain. Les autres gardent leurs animations dessinées.
- Boucliers, capes flottantes et armes doubles ne sont pas encore éprouvés.
