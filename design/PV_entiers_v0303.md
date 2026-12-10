# PV entiers à l'affichage (v0.303)

**Statut.** Règle décidée par le porteur le 5 décembre 2026, avec la maquette corrigée de Codex acceptée pour le prototype (`323ee7cb`, fiche `Visuels_PV_Entiers.md` sur la branche `art/codex`). Branchement demandé le 6 décembre 2026 : « cette demande n'impacte que les PV affichés […] si la valeur est 56.9, on garde cette valeur mais on affiche 57, les calculs ne changent pas, seule la restitution ». Les Rencontres appliquent la règle depuis la v0.299 ; la v0.303 l'étend aux autres écrans.

**Règle.** Tout nombre de PV montré au joueur s'arrondit à l'entier le plus proche (56,9 → 57 ; 56,5 → 57 ; 56,49 → 56).
- **PV restants et maximum d'un ennemi ou du boss** : au moins 1 tant qu'il a des PV strictement positifs (0,2 → 1), 0 sinon.
- **PV retirés par un défenseur** : 0 si la contribution s'arrondit à zéro (0,2 → 0). Un total s'arrondit à partir de sa valeur brute, jamais en additionnant des parts déjà arrondies : 0,4 + 0,4 + 0,4 PV retirés s'affichent 1 au total et 0 dans chaque part.

**Seule la restitution change.** Les PV des ennemis, les contributions, les jauges, les calculs, la sauvegarde et le rapport de rejeu (JSON) gardent leur précision. Les secondes, les pourcentages et les caractéristiques de dégâts (« 12,5 dégâts », « 1,2 s / tir ») gardent leur format. Aucune règle ni valeur de jeu ne change.

![Prévision de vague, avant et après](essais/pv_entiers_v0303/Prevision.png)

![Inspection d'un ennemi, avant et après](essais/pv_entiers_v0303/Inspection.png)

![Panneau du boss et inspection du boss, avant et après](essais/pv_entiers_v0303/Boss.png)

![Onglet des défenseurs du bilan, avant et après](essais/pv_entiers_v0303/Bilan_defenseurs.png)

## Écrans concernés

| Écran | Avant | Après |
|---|---|---|
| Prévision de vague | « 40,4 PV » sur la ligne du groupe et « 40,4 PV par ennemi » dans l'infobulle | « 40 PV », « 40 PV par ennemi » ; la tour de menace se place d'après le texte arrondi |
| Inspection d'un ennemi | « 16,55 / 40,4 PV » si les PV ennemis sont modifiés ; arrondi au-dessus (« 17 / 40 ») en campagne à 100 % | « 17 / 40 PV » à toute difficulté, au plus proche ; la jauge lit les valeurs brutes |
| Panneau du boss en combat | même format que l'inspection | même format que l'inspection, jauge brute |
| Bilan, onglet des défenseurs | « PV retirés » et « Dont boss » à deux décimales, détail au survol aussi | entiers ; total arrondi depuis la valeur brute |
| Bilan, médaillon du boss | déjà en entiers depuis la v0.298 | même fonction que les autres écrans |
| Issue du boss (infobulle de la vague 10, rapport lisible) | « PV retirés : 605,50 / 605,50 » | « PV retirés : 606 / 606 » ; les secondes gardent leurs deux décimales |
| Rapport lisible (`rapport.md`) | colonnes de PV à deux décimales | colonnes de PV entières ; `rapport.json` inchangé |
| Rencontres | entiers depuis la v0.299 | inchangées |
| Forteresse | déjà entière | inchangée |

Code : `run_report.gd` (`whole_hp` pour les PV restants et maximum, `whole_amount` pour les PV retirés), utilisé par `main.gd` (prévision, inspection, panneau du boss, bilan) et par le rapport lisible.

## Écart avec la maquette

- **Inspection en campagne à 100 %.** Le jeu arrondissait jusqu'ici au-dessus (16,4 → 17). Il suit désormais la règle du plus proche (16,4 → 16), comme la maquette et les autres écrans.
- **Aucun autre écart.** Le tableau des défenseurs de `rapport.md` suit la ligne « Bilan et rapport lisible » de la fiche de Codex ; le rapport de rejeu `rapport.json` garde les valeurs exactes.

## Contrôles

- Régression complète : 187 suites sur 187, 1 513 666 contrôles Godot, 17 tests Python. Nouveau test `test_hp_v303.gd` (4 521 contrôles). Il écrit tels quels 17 arrondis de PV et 12 de contributions (56,9 → 57 ; 56,5 → 57 ; 56,49 → 56 ; 0,2 → 1 pour un ennemi vivant, 0 pour une contribution ; 0 → 0), pour qu'un arrondi modifié par erreur soit vu.
  - **Prévision** : 10 missions, deux factions, Normal et Héroïque, vagues 1, 4, 7 et 10. Il vérifie la ligne et l'infobulle de chaque groupe, la place de la tour de menace d'après le texte arrondi, les PV prévus restés exacts et la partie inchangée.
  - **Inspection** : 19 profils d'ennemis à 100, 101 et 137 % de PV, chacun à cinq niveaux de PV, dont 0,2 et 16,4. Il vérifie le texte, le même format pour le panneau du boss, les jauges aux valeurs exactes et l'ennemi inchangé.
  - **Bilan** : cinq défenseurs aux contributions à décimales. Il vérifie le total arrondi depuis la valeur exacte (0,4 + 0,4 = 0,8 → 1), la part du boss, le détail au survol, les contributions gardées exactes et le médaillon du boss.
  - **Issue du boss** : quatre textes écrits tels quels, avec les secondes toujours à deux décimales.
  - **Rapport lisible** : une partie réelle par faction à 137 % de PV. Il vérifie les colonnes de PV entières, les contributions à décimales gardées dans le rapport de rejeu, et que celui-ci n'est pas modifié.
- **Tests adaptés à la règle du plus proche** : `test_mission_panels_v295.gd` (plus aucune décimale dans l'inspection), `test_campaign_sample.gd` (40,4 → 40), `test_boss_status.gd` (123,125 → 123, au lieu de l'ancien arrondi au-dessus 124), `test_enemy_inspection.gd` et `verify_windows_export.py` (inspection des missions 2 et 3 : 40 et 41 PV). Une première régression a montré les échecs attendus de `test_boss_status.gd` et de `test_enemy_inspection.gd`, qui supposaient l'arrondi au-dessus ; adaptés, ils passent, et la seconde régression est entièrement verte.
- **Défauts introduits exprès** : 33, tous détectés. Exemples : arrondi tronqué ou au-dessus, ennemi vivant à 0, contribution d'au moins 1, secondes arrondies, une colonne du rapport à décimales, jauge arrondie, affichage qui modifierait l'ennemi ou une contribution, total fait de parts arrondies. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.302 et en v0.303.
- **Paquet Windows vérifié** : 1 050 cas, tous terminés sans erreur, et 1 206 contrôles de sources, sur un bureau caché, sans fenêtre sur l'écran du porteur. Aucun nouveau fichier n'est à déclarer. Sur 1 049 captures, 498 changent :
  - 179 seulement par le numéro de version affiché ;
  - 305 par les PV d'un groupe dans la prévision des menus de mission et des préparations (79,2 → 79) ;
  - 7 inspections (missions 2 et 3 et tortue gardienne dans les deux factions, boss) ;
  - le panneau du boss et les 2 bilans des défenseurs (5073,69 → 5074) ;
  - 4 par une variation d'animation sans lien avec ce lot (2 à 32 px, comme dans les versions précédentes).
- **Comparaison visuelle sur le jeu exporté** : 249 captures sur 251 identiques aux références. Les 2 autres, le panneau du boss de la mission 31 dans les deux factions, ne changent que par ses PV (839,12 → 839 ; 877,44 → 877). Regardées puis renouvelées, elles repassent.
- **Captures du paquet regardées** : prévision (missions 3 et 73), inspection (missions 2 et 3, tortue gardienne), panneau du boss et inspection du boss (197 → 196, au plus proche), bilan des défenseurs. Les jauges ne bougent pas. Planches avant/après dans `design/essais/pv_entiers_v0303/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
- La somme des parts arrondies d'un défenseur peut différer de 1 de son total affiché, qui vient de la valeur brute (règle de la fiche de Codex).
