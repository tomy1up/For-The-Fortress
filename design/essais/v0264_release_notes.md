# Prototype v0.264 — Héroïque : un troisième choix héroïque à partir du chapitre 11

Renfort des bonus choisi par le porteur le 28 novembre 2026 : ce sont les bonus qui doivent porter le joueur. Réglages de prototype à confirmer en jeu.

## Ce qui change

- En **Héroïque, à partir du chapitre 11**, un choix entre deux bonus héroïques suit aussi le choix ordinaire de la **vague 2**. Il y a donc des choix héroïques aux vagues 2, 4 et 8, et une partie compte **jusqu'à sept bonus**.
- Les chapitres 1 à 10 ne changent pas.
- Les **PV des chapitres 11 à 20 sont recalibrés** avec ce renfort, mission par mission, sans jamais descendre sous le plancher (PV du Normal + 5 %). Les PV de ces chapitres montent à 111 % (Alliance) et 115 % (Horde) de ceux du Normal en moyenne, contre 106 % en v0.263. En moyenne sur neuf tirages, 169 réglages sur 200 sont dans la cible, la marge moyenne du joueur avisé passe à 54 % (Alliance) et 55 % (Horde) au lieu de 35 et 32 %, et aucune mission n'est perdue sur les neuf tirages.
- Le récapitulatif des bonus affiche sept cartes sur deux rangées de quatre. Le bilan de fin de partie liste tous les bonus (deux colonnes au-delà de quatre) ; auparavant, il n'en montrait que quatre.
- Les parties enregistrées avant cette version se rejouent avec leurs deux choix héroïques. Le Normal ne change pas.

Fiche : `design/Renfort_Heroique_v0264.md`.

## Contrôles

- Régression complète : 155 suites sur 155, 266 605 contrôles Godot, 17 tests Python. `test_heroic_bonuses.gd` (1 366 contrôles) couvre le choix héroïque de la vague 2 à partir du chapitre 11, les parties à sept bonus, l'affichage et le rejeu des rapports de la v0.263 ; `test_heroic_calibration.gd` (2 207 contrôles) les nouveaux coefficients.
- Les rapports des versions précédentes se rejouent avec leurs règles ; le Normal est inchangé.
- Paquet Windows vérifié : 1 050 cas et 672 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Captures inspectées, depuis les sources puis le jeu exporté : choix héroïque après la vague 2, récapitulatif à sept cartes sur deux rangées de quatre (une première capture montrait un nom long sur deux lignes, corrigé par une police plus petite dans les cartes étroites), PV héroïques de la mission 162 de la Horde (350 %, conformes au catalogue).
