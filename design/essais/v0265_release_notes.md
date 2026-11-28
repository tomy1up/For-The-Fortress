# Prototype v0.265 — Cor d'alarme, champions et Bouquetin dessinés

Intégration de visuels de Codex validés par le porteur le 28 novembre 2026. Aucune règle de jeu ne change.

## Ce qui change

- **Cor d'alarme** (Citadelle, missions 81 à 100, et rappels de l'Héroïque) :
  - un cor animé dans le bandeau pendant l'annonce, puis des ondes à l'impulsion ;
  - un éclat doré sur chaque ennemi protégé, puis un bouclier à facettes tant que la réserve tient, et des éclats à sa rupture ;
  - dans les groupes serrés, les boucliers s'atténuent pour laisser voir les unités.
- **Champions mutants** (Héroïque) : chaque trait a son pictogramme à gauche des PV, et l'aura au sol devient un anneau segmenté aux couleurs des traits.
- **Bouquetin des crêtes** (Ardoises, missions 31 à 40) : sa propre silhouette, une marche animée qui suit la pente de la route, une posture tête basse pendant sa charge, et une bouffée de poussière à son élimination.
- Les Courants ascendants et les poses du Golem et de la Braise attendent encore l'avis du porteur.

Fiche : `design/Integration_visuels_v0265.md`.

## Contrôles

- Régression complète : 155 suites sur 155, 266 639 contrôles Godot, 17 tests Python. Nouveaux contrôles dans `test_biome_affixes.gd` (cor : identifiant de l'ennemi, rupture, planches, bandeau, atténuation), `test_champions.gd` (pictogrammes et aura), `test_animation_library.gd` (marche, charge et élimination du Bouquetin) et `test_biome_attackers.gd` (silhouette sans teinte).
- Paquet Windows vérifié : 1 050 cas et 701 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Captures en combat inspectées, depuis les sources puis le jeu exporté : Cor d'alarme (missions 92 et 84), champions de la mission 191 en Héroïque, Bouquetin de la mission 31 dans les deux factions (marche et charge). L'élimination du Bouquetin n'a pas été saisie en capture ; elle est couverte par les tests.
