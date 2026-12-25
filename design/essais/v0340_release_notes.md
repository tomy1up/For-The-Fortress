# Prototype v0.340 — Le Garde noir marche avec son vrai dessin

**En combat, côté Alliance**
- Le Garde noir mort-vivant marche avec le dessin peint par Codex : capuche violette, crâne aux yeux jaunes, armure sombre, bouclier et épée viennent directement des peintures de l'unité.
- Sa cape déchirée passe derrière ses jambes et balance avec un léger retard sur le pas : c'est la première unité dont la cape bouge.
- Le bouclier reste au bras gauche et l'épée dans la main droite dans les quatre directions, avant comme après un virage. L'épée pointe toujours vers la marche.
- Son armure reste rigide ; ses jambières, avec leur genouillère à plaque foncée, et ses bottes sont refaites en volume.
- Chaque direction a sa propre peinture.
- Le survol suit son corps, et non plus le cadre de son image.

**Aucune règle ni valeur de jeu ne change.**

Unité choisie par le porteur le 23 décembre 2026, faite sans Codex, toujours à court de quota. Marche adoptée à la première présentation (« Oui, on la garde »), publication demandée le même jour. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

**Pour les prochaines unités** : `design/Guide_animation_unites.md` est complété avec les leçons du Garde noir (cape, unité sombre, trait sous une capuche, contrôles corrigés). Deux outils communs évitent de recopier des scripts : `retouche.py` et `etude.py`. Quatre autres unités ont déjà une étude de Codex à quatre orientations.

## Contrôles

- **Animation** : 42 contrôles d'anatomie et 103 contrôles de rendu réussis, sans alerte. Trois contrôles ont été corrigés au passage, car ils signalaient à tort une cape, une armure de deux gris et un recentrage ; vérifié qu'une vue dont le métal est éclairci de 25 est toujours détectée.
- **Combat** : missions 41 et 62, vague 7, filmées à 60 images/s côté Alliance, quatre passages avec virages, les quatre directions vues.
- **Unités déjà adoptées** : les six ont été refaites avec la chaîne modifiée, sans un pixel d'écart, sur trois poses par direction.
- **Survol** : le test automatique contrôle aussi le Garde noir ; six défauts volontaires sur six détectés.
- **Régression visuelle** : 255 captures. Douze changent, celles où le Garde noir apparaît (vague 10, côté Alliance) ; regardées, puis références mises à jour et recontrôlées.
- **Régression complète** : 215 suites sur 215, 2 200 610 contrôles Godot, 17 tests Python.
- **Paquet** : 1 246 contrôles de sources et 1 050 captures sans erreur. Face à la v0.339, sept captures changent au-delà du numéro de version : deux montrent le Garde noir, cinq diffèrent de quelques pixels d'effets animés. Le Garde a été contrôlé à part dans le jeu exporté : 34 captures sur 34 conformes à celles des sources.

## Limites

- Plusieurs parties du dessin sont de Claude Code, pas de Codex : ourlet de la cape derrière les jambes, bord droit et bois cachés du bouclier de dos, haut de la main droite en sud-ouest, lame du nord-ouest reprise d'une autre vue. Codex les relira à son retour. Les peintures d'origine sont conservées.
- La cape paraît plus large que sur le dessin, car les jambes la découvrent en marchant. La main droite du sud-ouest est plus brune que dans les autres vues.
- Sept unités seulement marchent ainsi : le Guerrier orc, le Fantassin humain, le Colosse troll, le Brise-remparts nain, le Capitaine humain, le Garde royal et le Garde noir. Les autres gardent leurs animations dessinées.
- Personnages élancés, armes doubles et courses penchées ne sont pas encore éprouvés.
