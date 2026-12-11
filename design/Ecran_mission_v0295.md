# Écran de mission : portraits, pictogrammes, prix et places (v0.295)

**Statut.** Maquettes de Codex acceptées par le porteur pour le prototype : portraits des attaquants et des défenseurs et icônes du lot 5A le 2 décembre 2026, prix et places le 3 décembre, compteurs et PV des attaquants le 4 décembre. Branchement demandé par le porteur le 4 décembre 2026 : « Oui, commence ».

Le lot 1 « Écran de mission » est publié en deux versions, pour garder chaque version vérifiable :

- **v0.295** (cette fiche) : portraits, compteurs, PV, menace et butin des attaquants, prix et places des recrues.
- **v0.296** (à suivre) : caractéristiques en pastilles avant le recrutement, dans la fiche d'un défenseur et avant une amélioration ou une spécialisation ; dégagement des touches 1 à 6 ; maillon décalé des cases compatibles.

- **Portraits cadrés** : visage et équipement de chaque défenseur (48) et de chaque attaquant (25), au lieu de la silhouette réduite. Défenseurs dans tous les petits cadres : recrutement, bilan, bonus, accueil, parcours, boutique et talents. Attaquants dans la prévision, l'inspection, l'annonce du boss et le parcours.
- **Compteurs du panneau de gauche** : une tour, une pile de pièces et trois silhouettes devant « Forteresse », « Or de combat » et « Ennemis restants ». Les valeurs s'alignent à droite sur le bord de la jauge ; après la vague, « Éliminés 7 / 10 ».
- **Prévision de vague** : un cœur devant les PV d'un ennemi, une tour devant la perte de la forteresse ; seule une perte fatale reste en corail. Pied : une pièce, « +104 or si tous éliminés ».
- **Inspection d'un attaquant** : cœur, tour et pièce en début de ligne : « 416 / 816 PV », « −20 PV à la forteresse », « +40 or si éliminé ». « Défaite si cet ennemi passe » s'ajoute sous la menace quand elle est fatale.
- **Recrues** : sous le nom, une pièce et le prix, puis un losange par exemplaire autorisé (plein s'il est déployé). Limite atteinte : losanges dorés, prix atténué. Or insuffisant : pièce barrée, prix rose pâle. Achats suspendus : tout atténué. La ligne d'aide se réduit à « Un défenseur par emplacement. ».
- **Correction** : avec cinq recrues proposées, « Éclaireur-observateur » élargissait son bouton ; le nom se coupe maintenant au trait d'union.

**Aucune règle ni valeur ne change.**

![Préparation, Alliance](essais/ecran_mission_v0295/Preparation_alliance.png)

![Combat, Horde : boss inspecté, arrivée fatale, brèche](essais/ecran_mission_v0295/Combat_horde.png)

## Dessins repris

| Élément | Lot de Codex | Fiche (branche `art/codex`) |
|---|---|---|
| Icônes du lot 5A (39 fichiers) | 607c0505, 194e007c | `Visuels_Icones_5A.md` |
| Portraits des attaquants (25) | 39d9e16f, 31d5294a | `Visuels_Portraits_Ennemis.md` |
| Portraits des défenseurs (48) | 23da43cc, 4a1a498b | `Visuels_Portraits_Defenseurs.md` |
| Compteurs du panneau | 9723c3fa | `Visuels_Compteurs_Mission.md` |
| PV, menace et butin | 5b8f6c6e | `Visuels_PV_Ennemis.md` |
| Prix et places | 42758a86 | `Visuels_Prix_Recrutement.md` |

Images reprises de la branche de Codex sans retouche. Places, tailles et couleurs suivent les fiches et les maquettes : pictogrammes 24 px devant les compteurs, 16 px ailleurs ; valeurs alignées à x = 256 ; tour à 92 px du cœur ; pièce de prix à (marge − 1, 31), montant à (marge + 18, 43) ; losanges de 9,5 × 7,2 px au pas de 12 px.

## Écarts avec les maquettes

- **Portraits des défenseurs** : dans tous les petits cadres du jeu, pas seulement le recrutement et le bilan, pour qu'un défenseur ait la même image partout. La silhouette reste pour les deux types retirés (Fantassin squelette, Tirailleur gnome) des anciens rapports.
- **Tour de la prévision** : elle s'écarte au-delà de 92 px si des PV très longs la toucheraient. Aucune vague de la campagne n'en a besoin.
- **Boutons indisponibles pour une autre raison** (aucun emplacement choisi, fenêtre ouverte) : même rendu atténué que les achats suspendus, comme le veut l'ordre des causes du modèle.

## Limites

- **Bandeau du boss** : inchangé (« S'il atteint la forteresse, elle perd 20 PV · Défaite »), alors que l'inspection dit maintenant « −20 PV à la forteresse ». Hors des maquettes de ce lot. Repris en v0.321 d'après la maquette `d56b1ee3` (« Forteresse −20 PV si le boss passe », badge « Défaite ») : `design/Reperes_v0321.md`.
- **Losanges** : 9,5 px de large, lisibles mais petits à taille de jeu.
- **Détail d'un talent** : il utilise aussi les portraits cadrés, mais aucune capture ne le montre ; non regardé.

## Code

- `portraits.gd` : `defender_portrait`, `enemy_portrait` et `icon` chargent les fichiers de Codex ; `unit` et `enemy` donnent le portrait cadré, sinon la silhouette (`silhouette`). Un portrait cadré est centré dans son cadre. Nouvelle classe `Offer` (prix et places), qui remplace `Copies`.
- `main.gd` : `_counter_value`, `_fit_counter` et `_combat_tally_parts` (compteurs), `_place_forecast_threat` (prévision), `_enemy_health_value` (inspection), `_offer_state` (état d'une recrue d'après la cause de refus du modèle). `_fit_caption` coupe aussi au trait d'union. Les relevés de contrôle gardent la forme rédigée du compteur d'ennemis.
- 112 images et leurs fichiers d'import déclarés dans les trois listes d'export.

## Contrôles

- Régression complète : 179 suites sur 179, 944 594 contrôles Godot, 17 tests Python. Nouveau test `test_mission_panels_v295.gd` (72 839 contrôles) : les 48 portraits de défenseurs et les 25 d'attaquants (fichier, centrage, filtre) ; les compteurs dans huit états et les deux factions, police réduite seulement quand la valeur toucherait le libellé ; la prévision des 200 missions dans les deux factions, en Normal et en Héroïque, vagues 1, 4, 7 et 10, avec des PV très longs qui repoussent la tour ; l'inspection de 19 attaquants avec trois niveaux de forteresse et des PV ennemis à 100 et 137 % ; les recrues de toutes les options de boutique, avec et sans héros, avec ou sans emplacement choisi, pendant la vague et fenêtre ouverte. 43 défauts introduits exprès, tous détectés. Huit anciens tests et la vérification du paquet suivent les nouveaux panneaux.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.294 et en v0.295 ; seuls l'affichage et les images changent.
- Paquet Windows vérifié : 1 050 cas et 1 059 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 978 changent, toutes aux places prévues : panneaux de l'écran de mission, carte du boss, petits portraits de la sélection, des bonus, de la boutique, du bilan et du parcours ; sur le plateau, seules deux captures diffèrent, par une pose d'animation.
- Comparaison visuelle sur le jeu exporté : 248 captures sur 251 changées, toutes dans les panneaux, les petits portraits des menus et la carte du boss ; références renouvelées, puis 251 captures sur 251 identiques aux nouvelles références.
- Écrans rendus à taille de jeu et regardés : préparation et combat (missions 26, 124 et 197 en Héroïque, vagues 1 et 10, boss inspecté, arrivée fatale, brèche, grands nombres), dans les deux factions ; planches avant/après dans `design/essais/ecran_mission_v0295/`. Dans les captures du paquet : sélection des factions, bonus, comparaison de la boutique, bilan des défenseurs et parcours. Le détail d'un talent qui montre des défenseurs n'a pas de capture et n'a pas été regardé.
- Aucun essai en jeu par le porteur à ce stade.
