# Prototype v0.272 — Golem, Braise, Scorpion, Taupe, Crabe et unités héroïques animés

Intégration de visuels de Codex validés par le porteur. **Aucune règle de combat ne change.**

## Ce qui change

- **Golem de magma** : marche, et éclatement qui libère deux Braises bien visibles. **Braise** : course et extinction.
- **Scorpion des dunes** : dessin, course et élimination.
- **Taupe des galeries** : dessin, marche, passage sous terre (elle s'enfonce, le monticule roule, elle ressort) et élimination.
- **Crabe pilleur** : dessin et démarche de côté, vue de face à l'entrée.
- **Paladin du Rempart** : dessin, garde animée et éclat de lumière lancé du marteau ; les dégâts et le ralentissement s'affichent à l'arrivée de l'éclat.
- **Seigneur de guerre** : dessin et garde animée. Sa frappe et son cri ne sont pas encore prêts : un bref élan marque ses coups en attendant.
- Il ne reste plus aucune silhouette provisoire teintée parmi les attaquants.

## Pas encore intégrés

L'élimination du Crabe, le laurier des chapitres héroïques et les Courants ascendants attendent l'avis du porteur.

Fiche : `design/Integration_visuels_v0272.md`.

## Contrôles

- Régression complète : 160 suites sur 160, 267 791 contrôles Godot, 17 tests Python. Nouveau test `test_visuals_v272.gd` (134 contrôles).
- **Combat identique à la v0.271** : 112 études de 30 parties comparées ligne à ligne, aucune différence.
- Captures de régression visuelle : 267 images de la v0.271 et de la v0.272 comparées entre elles, aucun écart au-delà des tolérances (défenseurs, menus, missions, effets). Elles ne montrent ni les attaquants redessinés ni les unités héroïques, regardés à part.
- Paquet Windows vérifié : 1 050 cas et 752 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Planches de contrôle et captures du jeu exporté regardées : missions 74, 114, 134 et 174, vague 4.
- Aucun essai en jeu par le porteur à ce stade.
