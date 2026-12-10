# Prototype v0.303 — PV entiers à l'affichage

- **PV entiers** : tout nombre de PV montré au joueur s'arrondit à l'entier le plus proche (56,9 → 57). Un ennemi ou un boss vivant montre au moins 1 PV ; un défenseur dont la contribution s'arrondit à zéro montre 0. Écrans : prévision de vague (ligne et infobulle), inspection d'un ennemi et panneau du boss à toute difficulté, onglet des défenseurs du bilan (total, part du boss, détail au survol), issue du boss et tableau des défenseurs du rapport lisible. Le total d'un défenseur s'arrondit depuis sa valeur exacte.
- **Seul l'affichage change** : les PV des ennemis, les contributions, les jauges, les calculs et le rapport de rejeu (`rapport.json`) gardent leur précision. Les secondes, les pourcentages et les caractéristiques de dégâts gardent leur format.

**Aucune règle ni valeur de jeu ne change.**

Règle décidée par le porteur le 5 décembre 2026 (maquette corrigée de Codex, `323ee7cb`), déjà appliquée aux Rencontres depuis la v0.299 ; branchement sur les autres écrans demandé le 6 décembre. Fiche : `design/PV_entiers_v0303.md`.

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
