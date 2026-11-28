# Prototype v0.266 — Héroïque : chapitres 1 à 10 fiabilisés

Demande du porteur du 28 novembre 2026 : fiabiliser le calibrage des chapitres 1 à 10 de l'Héroïque, comme celui des chapitres 11 à 20. Réglages de prototype à confirmer en jeu.

## Ce qui change

- Les PV de l'Héroïque aux chapitres 1 à 10 sont affinés sur six tirages au lieu de trois. 26 réglages sur 200 changent, en général de quelques points.
- Résultat : 184 réglages sur 200 dans la cible en moyenne sur neuf tirages, marge moyenne 52 % (Alliance) et 56 % (Horde). Aucune mission n'est perdue sur les neuf tirages.
- Le plancher (PV du Normal + 5 %) est respecté partout. Le Normal et les chapitres 11 à 20 ne changent pas.

Fiche : `design/Calibrage_Heroique_ch1_10_v0266.md`.

## Contrôles

- Régression complète : 155 suites sur 155, 266 839 contrôles Godot, 17 tests Python. `test_heroic_calibration.gd` (2 407 contrôles) vérifie que les 400 coefficients calibrés valent au moins le plancher.
- Les rapports des versions précédentes se rejouent sans changement ; le Normal et les chapitres 11 à 20 sont inchangés.
- Paquet Windows vérifié : 1 050 cas et 701 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Capture de l'onglet Héroïque depuis le jeu exporté : PV affichés conformes au catalogue (mission 25).
