# Lots 1 à 3 de la revue de lisibilité (v0.291)

**Statut.** Demandés par le porteur le 1er décembre 2026 : « Lots 1, 2 et 3 », d'après `Audit_lisibilite_v0290.md` (règle « Lisibilité dans tout le jeu », MAJ-145). Les lots 4 (visuels existants) et 5 (nouvelles icônes) attendent sa décision.

**Erreurs corrigées (lot 1)**

- **PV perdus** : le bilan et le rapport comptent les PV vraiment perdus au combat. Avant, un soin de fin de vague les réduisait, parfois jusqu'à un nombre négatif. Les PV rendus sont indiqués au survol de la ligne.
- **Quatre ou cinq recrues** : la consigne ne passe plus sous les boutons.
- **Détail d'un bonus** et **bilan essentiel à plusieurs entrées** : les textes ne se touchent plus.
- **« % »** ne passe plus seul à la ligne dans les bonus.

**Textes retirés (lot 2)**

- **Une seule place par information en mission** : la vague dans l'en-tête et sur le bouton, le temps sur le bouton, l'effectif dans la prévision, l'effectif par entrée dans les pastilles et sur le plateau.
- **Panneau de gauche** : la forteresse, l'or, les ennemis restants et les boutons. Les arrivées, y compris par entrée, sont dans « Chiffres du combat ».
- **Aides** (consigne de trois lignes, « Survolez un ennemi… », « Survolez les groupes… ») : à la première vague d'une partie seulement.
- **Annonces de vague** : une ligne, le titre seul, plus le nom du boss pour la dernière. Le bandeau, plus bas, ne recouvre plus les étiquettes d'entrée.
- **Textes de développement** retirés de tous les écrans : « Prototype… », « Réglage d'essai », « Barème d'essai », « à confirmer », « échantillon », « simulées », « Nouvel essai », « Mode infini à venir »…
- **Boutique** : le prix et le choix se lisent sur les boutons. **Miniature** : plus de légende, sauf les zones inondées.

**Numéros E1 à E6 (lot 3)**

- Retirés des fiches, des aperçus, du détail des bonus et du bilan, remplacés par le nom et le niveau.
- **Touches 1 à 6 gardées** : leur numéro s'affiche 2,5 s au bas de chaque case après une touche, et jamais pour qui joue à la souris.

**Aucune règle ni valeur ne change.**

![Écran de mission, avant et après](essais/lisibilite_v0291/Mission_avant_apres.png)

![Erreurs corrigées](essais/lisibilite_v0291/Erreurs_corrigees.png)

## Mesure

Nombre de mots affichés, mission 134 (trois entrées), même méthode que la revue :

| Moment | v0.290 | v0.291 |
| --- | --- | --- |
| Combat, première vague | 138 | 100 |
| Combat, vagues suivantes | 138 | 83 |
| Entre deux vagues | 208 | 172 |

Entre deux vagues, la baisse est plus faible qu'annoncé (un sixième au lieu d'un tiers) : la prévision des groupes garde son contenu, comme proposé.

L'annonce de vague recouvrait 74 étiquettes d'entrée sur les 114 cartes à plusieurs entrées ; elle n'en recouvre plus aucune.

## À confirmer par le porteur

- **Habillage des numéros** (pastille sombre de 8 px de rayon au bas du losange, 2,5 s) : réglage de prototype à confirmer. Remplacé en v0.293 par le cartouche de Codex, accepté par le porteur (`Reperes_plateau_v0293.md`).
- **Bloc « Mode infini »** de la campagne en Normal : retiré en entier, puisqu'il n'annonçait qu'un mode à venir. En Héroïque, le bloc des rappels reste.
- **« Aucun talent permanent actif »** : la ligne disparaît quand il n'y a aucun talent.

## Gardé

- Le rapport exporté garde E1 à E6 et « simulées » : c'est un document de débogage, où le numéro de l'emplacement sert.
- « ×10 · debug » reste nommé ainsi tant que cette vitesse de débogage existe.
- La mention « réglage de prototype à confirmer » reste dans la documentation ; seul le jeu ne l'affiche plus.

## Défaut connu de cette version

Sur les fiches des chapitres 13 et 17, la ligne de l'affixe descend d'une ligne sur les récompenses. Corrigé en v0.292 (`Images_interface_v0292.md`).

## Écart avec la revue

La revue citait deux cartes de boutique « réglage de prototype à confirmer ». Ce sont deux unités retirées de la vente (Fantassin squelette, Tirailleur gnome) : le joueur ne les voyait plus. La mention est retirée quand même.

## Code

- `damage_taken` dans le relevé d'une vague (`valley_model.gd`), lu par `RunReport.wave_losses` ; les anciens rapports, sans ce champ, se rejouent toujours (`report_replay.gd`).
- `numbers_label`, `_combat_tally_text`, `_combat_numbers_text`, `_set_notice_text`, `_guidance_text`, `_tie_percent` (`main.gd`).
- `show_slot_numbers`, `_draw_slot_numbers` (`valley_view.gd`).

## Contrôles

- Régression complète : 175 suites sur 175, 633 536 contrôles Godot, 17 tests Python. Nouveau test `test_readability_v291.gd` (249 020 contrôles) : pertes exactes vague par vague et au bilan, rapports anciens et nouveaux rejouables, aucun texte qui en touche un autre ou passe sous un bouton (accueil, campagne et boutique non mesurés), aucun texte de développement ni numéro d'emplacement à l'écran ou en infobulle, une seule place pour la vague, le temps et l'effectif, numéros après une touche 1 à 6 seulement, annonces hors des étiquettes d'entrée des 200 cartes. 32 défauts introduits exprès, tous détectés. 26 anciens tests suivent les nouveaux textes.
- **Combat inchangé** : 134 parties (1 290 vagues, Normal et Héroïque, deux factions) rejouées avec les mêmes graines dans la v0.290 et la v0.291 donnent exactement le même journal, le même or, les mêmes PV et le même rapport, hors le nouveau champ `damage_taken`.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Le plateau est identique à la v0.290 sur les 360 captures de combat ; les panneaux changent sur 996 captures sur 1 049. Huit captures du paquet regardées.
- Comparaison visuelle sur le jeu exporté : 249 captures changées sur 251 (les panneaux), renouvelées après contrôle du plateau, puis 251 sur 251 au recontrôle.
- 88 écrans et états rendus, une quarantaine regardés (mission, bonus, bilans, accueil, campagne, boutique, ennemis, détail héroïque), deux factions.
- Aucun essai en jeu par le porteur à ce stade.
