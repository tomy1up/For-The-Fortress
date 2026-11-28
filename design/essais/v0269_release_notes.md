# Prototype v0.269 — Héroïque : laurier des chapitres et unité héroïque

Décisions du porteur du 28 novembre 2026. Réglages de prototype à confirmer en jeu.

## Ce qui change

- **Laurier** : chaque chapitre héroïque terminé (10 missions sur 10) reçoit un laurier doré, dans la liste des chapitres et dans l'encart. L'écran compte les chapitres héroïques terminés (« Chapitres héroïques : N/20 »).
- **Unité héroïque** : quand les 200 missions héroïques d'une faction sont réussies, son unité héroïque se débloque.
  - **Alliance : Paladin du Rempart.** 150 or, 40 dégâts toutes les 2 s, portée 2,5, chaque coup ralentit, aura +20 % de dégâts aux défenseurs proches.
  - **Horde : Seigneur de guerre.** 150 or, 40 dégâts toutes les 2 s, portée 3, cri de guerre +20 % de dégâts et de cadence aux défenseurs proches.
  - Un seul exemplaire par mission, en plus des trois types et de l'option de boutique, niveau 3 au plus, en Héroïque et en Mythique seulement.
- **Rayon des auras : 4,2 cases**, comme le Prêtre guerrier, au lieu des 3,6 annoncés (confirmé par le porteur après la publication ; voir la fiche).
- Les dessins des deux unités et du laurier sont demandés à Codex. En attendant, les unités reprennent les silhouettes du Prêtre guerrier et du Chef de guerre vétéran.

Fiche : `design/Recompenses_heroiques_v0269.md`.

## Contrôles

- Régression complète : 158 suites sur 158, 267 482 contrôles Godot, 17 tests Python. Nouvelle suite `test_heroic_units.gd` (46 contrôles). Une première régression a révélé deux défauts, corrigés : l'aperçu d'une unité héroïque au niveau 4 cherchait une spécialisation inexistante, et un test vérifiait la position d'un bouton d'achat caché.
- Les rapports des versions précédentes se rejouent sans changement ; le Normal est inchangé.
- Paquet Windows vérifié : 1 050 cas et 702 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Captures inspectées, depuis les sources puis le jeu exporté : lauriers et compte des chapitres héroïques, annonce de l'unité au chapitre 20, Paladin du Rempart et Seigneur de guerre en mission (un seul exemplaire).
