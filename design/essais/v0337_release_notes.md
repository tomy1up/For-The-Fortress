# Prototype v0.337 — Le Brise-remparts nain marche avec son vrai dessin

**En combat, côté Horde**
- Le Brise-remparts nain marche avec le dessin peint par Codex : casque, barbe tressée, épaulières, jupe d'armure et marteau viennent directement des peintures de l'unité.
- Son armure reste rigide pendant la marche ; ses bottes d'acier et de cuir sont refaites en volume, avec une vraie pose du talon et une poussée sur la pointe.
- Il garde son marteau dans la main droite dans les quatre directions du chemin, y compris après un virage. Chaque direction a sa propre peinture, sans image retournée.
- Le survol suit son corps, et non plus le cadre de son image.

**Aucune règle ni valeur de jeu ne change.**

Unité choisie par le porteur le 22 décembre 2026. À la première présentation, il a relevé trois défauts, corrigés : textures manquantes entre la barbe et le bras, buste de face en sud-ouest, jambes désaxées. Marche adoptée le 23 décembre (« Oui, on la garde »), publication demandée le même jour. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

**Pour les prochaines unités** : `design/Guide_animation_unites.md` est complété avec les leçons du nain (armure, jonctions, parties cachées, orientation du bassin, axe des jambes). Sept autres unités ont déjà une étude de Codex à quatre orientations.

## Contrôles

- **Animation** : 97 contrôles sur les planches et la structure du corps, sans défaut, dont un nouveau sur l'axe des jambes sous le buste.
- **Combat** : mission 62, vague 6, filmée à 60 images/s côté Horde, dans les quatre directions.
- **Survol** : le test automatique contrôle aussi le Brise-remparts ; quatre défauts volontaires sur quatre détectés.
- **Unités déjà adoptées** : Guerrier orc, Fantassin humain et Colosse troll refaits avec la chaîne complétée, sans un pixel d'écart sur quatre poses par direction.
- **Régression visuelle** : 255 captures. Deux changent, celles où le nain apparaît (mission 62, vague 6, côté Horde) ; regardées, puis références mises à jour.
- **Régression complète** : 215 suites sur 215, 2 200 053 contrôles Godot, 17 tests Python.
- **Paquet** : 1 243 contrôles de sources et 1 049 captures sans erreur. Face à la v0.336, 6 captures changent au-delà du numéro de version : 2 où le Brise-remparts apparaît, 4 de quelques pixels d'effets animés.

## Limites

- Deux parties du dessin sont des retouches de Claude Code, pas de Codex : le bassin tourné de la vue sud-ouest et le flanc que le bras cachait. La peinture d'origine est conservée.
- La tête du marteau garde le même angle à l'écran dans les deux vues de face, et dans les deux vues de dos, comme sur les peintures.
- Le nain garde sa hauteur à l'écran (environ 34 px, marteau compris), mais sa silhouette est plus étroite que l'ancienne : environ 10 % de face, 10 à 20 % de dos.
- Quatre unités seulement marchent ainsi : le Guerrier orc, le Fantassin humain, le Colosse troll et le Brise-remparts nain. Les autres gardent leurs animations dessinées.
- Boucliers, capes, armes doubles et armes à deux mains ne sont pas encore éprouvés.
