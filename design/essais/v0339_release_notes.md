# Prototype v0.339 — Le Garde royal marche avec son vrai dessin

**En combat, côté Horde**
- Le Garde royal marche avec le dessin peint par Codex : casque, plumet bleu, armure, bouclier à l'étoile et épée viennent directement des peintures de l'unité.
- C'est la première unité à bouclier : il reste sanglé au bras gauche pendant toute la marche, y compris après un virage, et garde sa taille vu de dos.
- L'épée reste dans la main droite et pointe toujours vers la marche.
- Son armure reste rigide ; ses bottes d'acier sont refaites en volume, avec une vraie pose du talon et une poussée sur la pointe.
- Chaque direction a sa propre peinture. Seule l'épée du sud-ouest, objet symétrique, est reprise d'une autre vue et retournée.
- Le survol suit son corps, et non plus le cadre de son image.

**Aucune règle ni valeur de jeu ne change.**

Unité choisie par le porteur le 23 décembre 2026. Codex étant à court de quota, le porteur a demandé d'avancer sans lui. Marche adoptée à la première présentation (« Oui, on la garde »), publication demandée le même jour. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

**Pour les prochaines unités** : `design/Guide_animation_unites.md` est complété avec les leçons du Garde royal (bouclier, matières presque noires, retouches possibles sans Codex). Cinq autres unités ont déjà une étude de Codex à quatre orientations.

## Contrôles

- **Animation** : 42 contrôles d'anatomie et 103 contrôles de rendu réussis, sans alerte.
- **Bouclier** : son inclinaison varie de ±2,3° au plus sur les 48 poses, mesurée sur les images dans les quatre vues.
- **Combat** : missions 41 et 62, vague 7, filmées à 60 images/s côté Horde, quatre passages avec virages, les quatre directions vues.
- **Survol** : le test automatique contrôle aussi le Garde royal ; six défauts volontaires sur six détectés.
- **Unités déjà adoptées** : refaites avec la chaîne modifiée, sans un pixel d'écart. Guerrier orc, Fantassin humain et Colosse troll sur deux poses par direction, Brise-remparts nain et Capitaine humain sur quatre.
- **Régression visuelle** : 255 captures. Onze changent, celles où le Garde royal apparaît (vague 10, côté Horde) ; regardées, puis références mises à jour.
- **Régression complète** : 215 suites sur 215, 2 200 410 contrôles Godot, 17 tests Python.
- **Paquet** : 1 245 contrôles de sources et 1 049 captures sans erreur. Face à la v0.338, sept captures changent au-delà du numéro de version : trois montrent le Garde royal, quatre diffèrent de quelques pixels d'effets animés. Le Garde a été contrôlé à part dans le jeu exporté, dans les dix missions concernées : 32 captures sur 32 conformes à celles des sources.

## Limites

- Plusieurs parties du dessin sont de Claude Code, pas de Codex : poing droit et bas du bras en sud-ouest, tissu découvert par l'ancienne épée, bracelets du poignet droit de dos, partie cachée du bouclier. Codex les relira à son retour. Les peintures d'origine sont conservées.
- Le poing droit du sud-ouest est un peu plus simple que le trait de Codex.
- Six unités seulement marchent ainsi : le Guerrier orc, le Fantassin humain, le Colosse troll, le Brise-remparts nain, le Capitaine humain et le Garde royal. Les autres gardent leurs animations dessinées.
- Capes flottantes, armes doubles et courses penchées ne sont pas encore éprouvées.
