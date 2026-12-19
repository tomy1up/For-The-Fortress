# Prototype v0.328 — Amélioration héroïque dans la boutique

- **Avant l'achat** : au survol de « Améliorer », la carte montre les dégâts avant et après (« 9 → 11,7 »), y compris ceux par voisin, par rebond, de brûlure ou de malédiction.
- **Dans le comparatif** : une pastille « +30 % » marque chaque unité améliorée. Au survol, une infobulle donne ses dégâts avant et après.
- Les deux aperçus fonctionnent aussi au clavier.

**Aucune règle ni valeur de jeu ne change.** L'amélioration donne toujours +30 % de dégâts en Héroïque et en Mythique.

Maquettes de Codex acceptées provisoirement pour le prototype par le porteur le 14 décembre 2026 et branchées à sa demande le 19 décembre 2026 : `77960339`, `95b85672`, `fb90b233`. Fiche : `design/Boutique_heroique_v0328.md`.

## Contrôles

- **régression complète** : 211 suites sur 211, 2 186 952 contrôles Godot, 17 tests Python. Le nouveau `test_shop_heroic_v328.gd` compte 2 189 contrôles ;
- **défauts introduits exprès** : 24 sur le nouveau code, tous détectés, et le témoin sans défaut reste propre ;
- **ateliers de Codex** rejoués avec le jeu branché : 184 images (80 pour « avantboost », 52 pour « bonusduo », 52 pour « gainhero »), identiques au pixel près à ses maquettes rejouées sur la v0.324 ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.327, 487 sont identiques, 559 ne diffèrent que par le numéro de version et 3 par une image d'animation. Aucune ne montre l'amélioration héroïque : ce sont les ateliers et les tests qui la couvrent ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Libellés, couleurs et tailles sont ceux des maquettes ; ils restent des réglages et habillages de prototype à confirmer.
