# Prototype v0.342 — Le Capitaine orc et l'Éclaireur gobelin bougent avec leur vrai dessin

**En combat, côté Alliance**
- Le Capitaine orc marche avec le dessin peint par Codex. Son bouclier reste au même bras dans les quatre directions ; de dos, il passe derrière ses jambes.
- L'Éclaireur gobelin court vraiment : ses deux pieds quittent le sol entre deux appuis. Il tient une dague dans chaque main, avant comme après un virage. C'est la première unité qui court avec cette méthode.
- Chaque direction a sa propre peinture.
- Le survol suit leur corps, et non plus le cadre de leur image.
- Quand le Capitaine orc est éliminé, il disparaît en fondu dans toutes les directions, comme les autres unités. Son ancienne chute dessinée montrait l'ancien dessin.

**Aucune règle ni valeur de jeu ne change.**

Unités faites sans Codex, à court de quota, et adoptées par le porteur le 24 décembre 2026 à la première présentation (« Oui, on la garde »). Fiche : `design/Decision_animation_3D_2026-12-21.md`.

## Contrôles

- **Animation** : contrôles de rendu réussis pour le Capitaine orc (114 sur 114) ; 108 sur 111 pour l'Éclaireur gobelin, les trois autres sont décrits dans les limites.
- **Combat** : les deux unités filmées et regardées dans les quatre directions, avec virages, vagues denses et recouvrements, depuis les sources.
- **Défauts volontaires** : 9 sur 9 détectés (survol des deux unités, élimination du Capitaine orc).
- **Régression visuelle** : 16 captures sur 255 changent, toutes à cause de ces deux unités ; regardées, références renouvelées, puis 255 sur 255 sans écart depuis les sources et dans le jeu exporté.
- **Régression complète** : 215 suites sur 215, 2 201 228 contrôles Godot, 17 tests Python.
- **Paquet** : 1 050 cas réussis sur 1 050, 1 247 sources conformes au projet. Face à la v0.341, sept captures sur 1 049 changent ailleurs que sur le numéro de version : trois montrent le nouveau gobelin, quatre diffèrent de quelques pixels d'effets animés.
- **Pas refait** : le rendu des huit unités déjà publiées avec la chaîne modifiée. Leurs planches en jeu ne changent pas.

## Limites

- Trois des quatre vues du Capitaine orc viennent de petits dessins agrandis par Claude Code, qui a aussi dessiné les parties cachées du bouclier de dos. Codex les relira à son retour. Les peintures d'origine sont conservées.
- L'Éclaireur gobelin a le coude droit plus haut en sud-est que dans les autres directions, comme sur sa peinture. Ses pieds s'écartent d'environ 1 px de plus que la limite admise, réglée pour des marches (case de rendu). Ces trois écarts ont été signalés au porteur avant son accord.
- Dix unités seulement bougent ainsi : le Guerrier orc, le Fantassin humain, le Colosse troll, le Brise-remparts nain, le Capitaine humain, le Garde royal, le Garde noir, le Chef de guerre orc, le Capitaine orc et l'Éclaireur gobelin. Les autres gardent leurs animations dessinées.
