# Écran de mission : pastilles, touches et maillon (v0.296)

**Statut.** Maquettes de Codex acceptées par le porteur pour le prototype : places en diagonale des touches et maillon décalé le 2 décembre 2026, pastilles (fiche, recrue, amélioration, spécialisation) et affinage des touches le 4 décembre. Branchement demandé par le porteur le 4 décembre 2026 : « Oui, enchaîne ».

Seconde moitié du lot 1 « Écran de mission » ; la première est la v0.295 ([fiche](Ecran_mission_v0295.md)).

- **Caractéristiques en pastilles** : la fiche d'un défenseur montre une pastille par valeur, avec son pictogramme : dégâts, temps entre deux tirs (« 2,5 s / tir »), portée (« 4,5 unités »), puis l'explosion (« 26 × 3 autres max. »), le rebond ou les dégâts sur la durée (« 4,8 à 1 s et 2 s »). En vue simple, le rôle au-dessus ; en vue chiffrée, l'effet détaillé dessous et l'or investi en dernière pastille. Chaque pastille a son infobulle.
- **Avant le recrutement** : les mêmes pastilles pour la recrue survolée, suivies du prix ; la pièce est barrée si l'or manque.
- **Avant une amélioration** : en vue simple, seulement ce qui change (« 12,96 → 19,44 »), avec un signe vert (+) pour un gain ou rouge (−) pour un recul, puis le prix et l'or restant. En vue chiffrée, toutes les valeurs, avec la limite de cibles et le rayon, puis l'effet détaillé.
- **Choix de spécialisation** : « Voir les chiffres » compare chaque branche en pastilles, sur une à trois lignes, au lieu de quatre lignes de texte.
- **Touches 1 à 6** : un cartouche qui touchait un défenseur, un autre losange ou la forteresse prend une place dégagée (en diagonale, puis six places de repli), relié à sa case par un trait qui ne traverse rien. Sur 9 600 cartouches relevés (200 missions, deux factions, quatre peuplements), 169 touchent encore un défenseur (612 avant), aucun un autre losange (290 avant), 36 la zone de la forteresse (342 avant).
- **Maillon décalé** : quand un défenseur cache presque tout le losange d'une case compatible, le maillon sort à côté de la case, relié par un trait. Il trouve une place dans 250 cas sur 252 ; dans les deux autres (mission 192), il reste au centre.

**Aucune règle ni valeur ne change.**

![Fiche et recrue, Alliance](essais/ecran_mission_v0296/Fiche_et_recrue.png)

![Aperçu d'amélioration, Horde](essais/ecran_mission_v0296/Amelioration_horde.png)

![Spécialisation, deux factions](essais/ecran_mission_v0296/Specialisation.png)

![Touches, mission 145](essais/ecran_mission_v0296/Touches.png)

![Maillon décalé, mission 2](essais/ecran_mission_v0296/Maillon.png)

## Maquettes reprises

| Élément | Lot de Codex | Fiche (branche `art/codex`) |
|---|---|---|
| Fiche d'un défenseur | b4d1cce0 | `Visuels_Fiche_Defenseur.md` |
| Aperçu avant recrutement | 4a646728 | `Visuels_Apercu_Recrutement.md` |
| Aperçu d'amélioration et spécialisation | deef922f | `Visuels_Apercu_Amelioration.md` |
| Touches : places en diagonale | 6bb2f266 | `Visuels_Numeros_Clavier.md` |
| Touches : affinage | cd733e2a | `Visuels_Degagement_Reperes_Clavier.md` |
| Maillon décalé | 1a81d074 | `Visuels_Liens_Synergies.md` |

Aucune image nouvelle : les pastilles utilisent les icônes 16 px du lot 5A branchées en v0.295 (dégâts, cadence, portée, explosion, rebond, malédiction, brûlure, cibles, rayon, or).

Réglages des maquettes : pastille de 24 px de haut (6 px, icône de 16, 5 px, texte en corps 14, 8 px) ; signe de 16 px, à 6 px du texte et 4 px du bord ; 8 px entre deux pastilles de la fiche et de la recrue, 7 px dans l'aperçu d'amélioration et la spécialisation, 4 px entre deux lignes. Touches : cinq places (sous la pointe basse, à droite, à gauche, puis en bas à droite et en bas à gauche), six places de repli, zone de protection de la forteresse de 85 × 87 px. Maillon : vingt places essayées dans l'ordre de la maquette, réserve de 18 × 12 px ; il sort quand son centre est caché et qu'aucun côté du losange ne garde 12 points visibles d'affilée sur 30.

## Écarts avec les maquettes

- **Maillon** : mêmes totaux que le relevé de Codex pour les repères (13 248), les contours fragiles (252) et les places trouvées (250). Les deux cas sans place sont en mission 192 (Alliance, archer ou mage en case 3, maillon de la case 6) et non en mission 69, et 76 cases n'ont aucun point de contour visible, contre 97 dans le relevé de Codex : les deux relevés n'estiment pas tout à fait de la même façon ce qui est caché. Le trait est vérifié libre sur 2 px au bord du maillon (avec 6 px, 220 places seulement).
- **Touches** : totaux identiques au relevé de Codex (169 défenseurs, aucun losange, 36 forteresse ; 439 cartouches déplacés). Il faut pour cela vérifier le trait de toutes les places essayées, pas seulement celui des places de repli.

## Limites

- **Touches** : 169 cartouches touchent encore un défenseur et 36 la zone de la forteresse, faute d'une des onze places dégagée avec un trait libre. Ils restent dessinés au-dessus des unités.
- **Pastilles** : icônes de 16 px et texte en corps 14, lisibles sur les captures à taille de jeu ; pas encore essayées en jeu par le porteur. Le texte détaillé de la vue chiffrée d'une amélioration garde sa forme (« Malédiction : 7,2 dégâts à +1 s puis +2 s »).
- **Maillon** : les décors ne comptent pas dans le placement (comme dans la maquette).

## Code

- `portraits.gd` : classe `StatChips` (pastilles posées en lignes, infobulle par pastille, signe de gain ou de recul, pièce barrée).
- `main.gd` : `_stat_chips`, `_effect_chips`, `_compare_chip`, `_comparison_chips`, `_show_details` (place du texte et des pastilles) ; une `StatChips` par branche dans la fenêtre de spécialisation. `_compact_upgrade` et `_comparison_text`, devenues inutiles, sont retirées.
- `valley_view.gd` : `keycap_places` (première place dégagée, puis affinage), `keycap_place`, `keycap_contacts`, `_keycap_line_clear`, `marker_obstacles` ; `open_link_spots`, `link_line`, `link_hidden`, `longest_visible_run` et `_draw_open_synergy_slot` pour le maillon.
- Aucun nouveau fichier à exporter.

## Contrôles

- Régression complète : 180 suites sur 180, 992 048 contrôles Godot, 17 tests Python. Nouveau test `test_mission_screen_v296.gd` (52 416 contrôles) : mise en page des pastilles (largeurs, retour à la ligne, signes, infobulles) ; les 48 défenseurs jouables (24 par faction, unités de boutique et unités héroïques comprises) dans la fiche aux niveaux 1 à 4 et dans les deux vues, avant le recrutement (or suffisant ou non), avant une amélioration aux niveaux 2 et 3 (signe de chaque écart) et dans la comparaison des deux spécialisations (les unités héroïques s'arrêtent au niveau 3) ; Malédiction tenace ; relevé des touches (9 600 cartouches : 169 contacts avec un défenseur, aucun avec un autre losange, 36 avec la forteresse ; 439 cartouches déplacés, dont 163 sur une place de repli) et du maillon (13 248 repères, 252 contours fragiles, 250 places), identiques à ceux de Codex, avec les propriétés de chaque place. Huit anciennes suites adaptées : elles lisent les valeurs dans les pastilles, la nouvelle règle des touches et le nouvel appel du maillon.
- **Défauts introduits exprès** : 60, dont 58 détectés. Les deux autres ne changent rien sur les 200 cartes : maillon essayé hors de la case même quand son centre est visible (sur ces cartes, une case au centre visible garde toujours un côté lisible), maillon autorisé sur un autre losange (cette condition ne décide jamais de la place).
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.295 et en v0.296.
- Paquet Windows vérifié : 1 050 cas et 1 059 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 115 changent : 112 dans le panneau de la fiche (fiche, aperçu de recrue ou d'amélioration), 2 dans la fenêtre de spécialisation, et une seule sur le plateau (59 px dans le compte à rebours), par l'apparition en fondu d'un ennemi, sans lien avec ce lot. Aucune capture du paquet ne montre les touches ni un maillon décalé : ils sont vérifiés par le test et les écrans de contrôle.
- Comparaison visuelle sur le jeu exporté : 235 captures sur 251 changées, toutes dans le panneau de la fiche (vérifié tuile par tuile) ; références renouvelées, puis 251 captures sur 251 identiques aux nouvelles références.
- Écrans rendus à taille de jeu et regardés, dans les deux factions : fiche (niveaux 1 et 4, vue simple et chiffrée), recrue (achat possible, or insuffisant), aperçu d'amélioration (vue simple et chiffrée), spécialisation avec les chiffres ; touches avec six défenseurs (missions 2 et 145) ; maillons décalés (mission 2) et cas sans place (mission 192). Planches avant/après dans `design/essais/ecran_mission_v0296/`.
- Aucun essai en jeu par le porteur à ce stade.
