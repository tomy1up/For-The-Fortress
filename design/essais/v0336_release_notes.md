# Prototype v0.336 — Le Colosse troll marche avec son vrai dessin

**En combat, côté Alliance**
- Le Colosse troll marche avec le dessin peint par Codex : casque, défenses, écharpe, cuirasse et masse viennent directement des peintures de l'unité.
- Ses bottes d'acier sont refaites en volume : le talon se pose, le pied porte le corps à plat, puis pousse sur la pointe.
- Il garde sa masse dans la main droite dans les quatre directions du chemin, y compris après un virage. Chaque direction a sa propre peinture, sans image retournée.
- Le survol suit son corps, et non plus le cadre de son image.

**Aucune règle ni valeur de jeu ne change.**

Unité choisie par le porteur et marche adoptée par lui le 22 décembre 2026 (« Oui, on la garde »). Publication demandée le même jour. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

**Pour les prochaines unités** : `design/Guide_animation_unites.md` est complété avec les leçons du Colosse (trait de Codex gardé, bottes d'armure, contrôle de chaque pied peint). Huit autres unités ont déjà une étude de Codex à quatre orientations.

## Contrôles

- **Animation** : 103 contrôles sur les planches et 52 sur la structure du corps, sans défaut.
- **Combat** : mission 62, vague 6, filmée à 60 images/s côté Alliance, dans les quatre directions.
- **Survol** : le test automatique contrôle aussi le Colosse ; quatre défauts volontaires sur quatre détectés.
- **Unités déjà adoptées** : Guerrier orc et Fantassin humain refaits avec la chaîne complétée, sans un pixel d'écart.
- **Régression visuelle** : 251 captures sans écart. Aucune ne montrait le Colosse ; quatre ont été ajoutées (mission 62, vague 6, deux factions). Celles de l'Alliance signalent bien l'ancienne marche de la v0.335.
- **Régression complète** : 215 suites sur 215, 2 199 809 contrôles Godot, 17 tests Python.
- **Paquet** : 1 242 contrôles de sources et 1 049 captures sans erreur. Face à la v0.335, 6 captures changent au-delà du numéro de version : 2 où le Colosse apparaît, 4 de quelques pixels d'effets animés.

## Limites

- Le Colosse garde sa hauteur à l'écran (environ 34 px, masse comprise), mais sa silhouette est plus étroite d'environ 8 % que l'ancienne, comme sur la peinture.
- Trois unités seulement marchent ainsi : le Guerrier orc, le Fantassin humain et le Colosse troll. Les autres gardent leurs animations dessinées.
- Les bottes sont plus simples que sur la peinture : moins de reflets et de détails dans l'acier.
- Boucliers, capes, armes doubles et armes à deux mains ne sont pas encore éprouvés.
