# Prototype v0.335 — Le Fantassin humain marche avec son vrai dessin

**En combat, côté Horde**
- Le Fantassin humain marche avec le dessin peint par Codex : casque, tunique bleue, cuir et épée viennent directement des peintures de l'unité.
- Ses jambes sont refaites en volume, comme celles du Guerrier orc : le talon se pose, le pied porte le corps à plat, puis pousse sur la pointe.
- Il garde son épée dans la main droite dans les quatre directions du chemin, y compris après un virage. Chaque direction a sa propre peinture, sans image retournée.
- Le survol suit son corps, et non plus le cadre de son image : dans un groupe serré, on vise plus facilement ses voisins.

**Aucune règle ni valeur de jeu ne change.**

Unité choisie par le porteur et marche adoptée par lui le 22 décembre 2026 (« Oui, on la garde »). Publication demandée le même jour. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

**Pour les prochaines unités** : `design/Guide_animation_unites.md` est complété avec les leçons du Fantassin. Neuf autres unités ont déjà une étude de Codex à quatre orientations.

## Contrôles

- **Animation** : 96 contrôles sur les planches (appuis, genoux, raccord, teintes, main de l'arme) et 45 sur la structure du corps, sans défaut. Les 48 poses des quatre vues ont été regardées.
- **Combat** : missions 41 et 62 filmées à 60 images/s côté Horde, dans les quatre directions.
- **Survol** : le test automatique, qui ne connaissait que l'orc, contrôle maintenant aussi le Fantassin, y compris dans un groupe serré.
- **Validateur d'animations** : 92 dossiers, aucun problème.
- **Régression visuelle** : 251 captures, 28 changées, toutes côté Horde. Le Fantassin est seul à y changer, avec le numéro de version ; références renouvelées après examen, puis recontrôlées sans écart.
- **Régression complète** : 215 suites sur 215, 2 199 609 contrôles Godot, 17 tests Python.
- **Paquet** : 1 241 contrôles de sources et 1 049 captures sans erreur. Face à la v0.334, 22 captures changent au-delà du numéro de version : 19 aux endroits où le Fantassin apparaît, 3 de quelques pixels d'effets animés.

## Limites

- Seules les marches du Guerrier orc et du Fantassin humain sont faites ainsi. Les autres unités gardent leurs animations dessinées.
- La méthode n'est éprouvée que sur ces deux silhouettes. Boucliers, capes, armes doubles et armes à deux mains demanderont sans doute des réglages.
