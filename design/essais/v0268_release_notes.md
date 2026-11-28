# Prototype v0.268 — Amélioration héroïque des unités de boutique

Décisions du porteur du 28 novembre 2026 : les PO de l'Héroïque (celles du Normal × 1,5) servent désormais à renforcer les unités de boutique déjà achetées. Réglages de prototype à confirmer en jeu.

## Ce qui change

- Quand l'Héroïque est ouvert, chaque unité de boutique déjà achetée peut recevoir une **amélioration héroïque**, au prix de son achat (180 à 1 300 PO).
- Une unité améliorée gagne **+30 % à tous ses dégâts** dans les missions héroïques (et plus tard mythiques), quand elle est l'option de la mission. Rien ne change en Normal.
- Dans la boutique, le bouton d'une unité acquise devient « Amélioration héroïque · N PO », puis « Améliorée · Héroïque ».
- Les PO de première victoire en Héroïque restent celles du Normal × 1,5 (réglage désormais validé).

Fiche : `design/Amelioration_heroique_v0268.md`.

## Contrôles

- Régression complète : 157 suites sur 157, 266 916 contrôles Godot, 17 tests Python. Nouvelle suite `test_heroic_upgrades.gd` (48 contrôles, deux factions) : profil, combat, rapport et rejeu, boutique.
- Les profils existants restent valides sans migration ; les rapports des versions précédentes se rejouent sans changement ; le Normal est inchangé.
- Paquet Windows vérifié : 1 050 cas et 702 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Captures de la boutique inspectées, depuis les sources (Alliance) puis le jeu exporté (Horde) : unité améliorée et amélioration proposée.
