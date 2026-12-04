# Prototype v0.295 — Écran de mission : portraits, pictogrammes, prix et places

- **Portraits cadrés** : visage et équipement de chaque défenseur (48) et de chaque attaquant (25), au lieu de la silhouette réduite. Défenseurs dans tous les petits cadres : recrutement, bilan, bonus, accueil, parcours, boutique et talents. Attaquants dans la prévision, l'inspection, l'annonce du boss et le parcours.
- **Compteurs du panneau de gauche** : une tour, une pile de pièces et trois silhouettes devant « Forteresse », « Or de combat » et « Ennemis restants ». Les valeurs s'alignent à droite sur le bord de la jauge ; après la vague, « Éliminés 7 / 10 ».
- **Prévision de vague** : un cœur devant les PV d'un ennemi, une tour devant la perte de la forteresse ; seule une perte fatale reste en corail. Pied : une pièce, « +104 or si tous éliminés ».
- **Inspection d'un attaquant** : cœur, tour et pièce en début de ligne : « 416 / 816 PV », « −20 PV à la forteresse », « +40 or si éliminé ». « Défaite si cet ennemi passe » s'ajoute sous la menace quand elle est fatale.
- **Recrues** : sous le nom, une pièce et le prix, puis un losange par exemplaire autorisé (plein s'il est déployé). Limite atteinte : losanges dorés, prix atténué. Or insuffisant : pièce barrée, prix rose pâle. Achats suspendus : tout atténué. La ligne d'aide se réduit à « Un défenseur par emplacement. ».
- **Correction** : avec cinq recrues proposées, « Éclaireur-observateur » élargissait son bouton ; le nom se coupe maintenant au trait d'union.

**Aucune règle ni valeur ne change.**

Première moitié du lot 1 des maquettes de Codex ; la v0.296 apportera les caractéristiques en pastilles, le dégagement des touches et le maillon décalé. Fiche : `design/Ecran_mission_v0295.md`.

## Contrôles

- Régression complète : 179 suites sur 179, 944 594 contrôles Godot, 17 tests Python. Nouveau test `test_mission_panels_v295.gd` (72 839 contrôles) : les 48 portraits de défenseurs et les 25 d'attaquants (fichier, centrage, filtre) ; les compteurs dans huit états et les deux factions, police réduite seulement quand la valeur toucherait le libellé ; la prévision des 200 missions dans les deux factions, en Normal et en Héroïque, vagues 1, 4, 7 et 10, avec des PV très longs qui repoussent la tour ; l'inspection de 19 attaquants avec trois niveaux de forteresse et des PV ennemis à 100 et 137 % ; les recrues de toutes les options de boutique, avec et sans héros, avec ou sans emplacement choisi, pendant la vague et fenêtre ouverte. 43 défauts introduits exprès, tous détectés. Huit anciens tests et la vérification du paquet suivent les nouveaux panneaux.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.294 et en v0.295 ; seuls l'affichage et les images changent.
- Paquet Windows vérifié : 1 050 cas et 1 059 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 978 changent, toutes aux places prévues : panneaux de l'écran de mission, carte du boss, petits portraits de la sélection, des bonus, de la boutique, du bilan et du parcours ; sur le plateau, seules deux captures diffèrent, par une pose d'animation.
- Comparaison visuelle sur le jeu exporté : 248 captures sur 251 changées, toutes dans les panneaux, les petits portraits des menus et la carte du boss ; références renouvelées, puis 251 captures sur 251 identiques aux nouvelles références.
- Écrans rendus à taille de jeu et regardés : préparation et combat (missions 26, 124 et 197 en Héroïque, vagues 1 et 10, boss inspecté, arrivée fatale, brèche, grands nombres), dans les deux factions ; planches avant/après dans `design/essais/ecran_mission_v0295/`. Dans les captures du paquet : sélection des factions, bonus, comparaison de la boutique, bilan des défenseurs et parcours. Le détail d'un talent qui montre des défenseurs n'a pas de capture et n'a pas été regardé.
- Aucun essai en jeu par le porteur à ce stade.
