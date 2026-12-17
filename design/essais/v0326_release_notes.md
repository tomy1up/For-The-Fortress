# Prototype v0.326 — Comparatif de la boutique : rayon et rebonds, dégâts par voisin, total de la durée

- **Rayon et rebonds** : une ellipse à l'échelle montre le rayon de chaque explosion, et une flèche la distance d'un rebond. Les lignes disent désormais « (cases) ».
- **Dégâts par voisin** : les dégâts sur un ennemi secondaire ont leur barre, sur l'échelle des dégâts directs.
- **Dégâts sur la durée** : la brûlure et la malédiction donnent leur total maximal après un tir isolé (« 9,6 max. ») et une jauge de leur couleur. Le détail à 1 et 2 s reste dessous.

**Aucune règle ni valeur de jeu ne change.**

Maquettes de Codex acceptées provisoirement pour le prototype par le porteur le 13 décembre 2026 et branchées à sa demande le 16 décembre 2026 : `93839c34`, `4bbac051`, `6e81cacb`. Fiche : `design/Boutique_rayon_duree_v0326.md`.

## Contrôles

- **régression complète** : 210 suites sur 210, 2 183 116 contrôles Godot, 17 tests Python. `test_shop_comparison_v325.gd` passe à 16 420 contrôles ;
- **défauts introduits exprès** : 22 sur le nouveau code, tous détectés, et le témoin sans défaut reste propre ;
- **atelier de Codex** « duree-comparatif-323 », rejoué avec le jeu branché en vérification seule : 44 images identiques au pixel près à sa maquette rejouée sur la v0.324. Sur la référence, ses assertions passent : 7 totaux de durée, 68 repères, 68 barres de voisins, 760 couples de renforts ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.325 :
  - 485 sont identiques et 557 ne diffèrent que par le numéro de version ;
  - 2 changent dans les comparatifs de la Horde (rebond du Traqueur troll, explosion du Grenadier gobelin) ;
  - 5 changent par une image d'animation (prévisions, compte à rebours, souveraine blessée) ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Libellés, couleurs et tailles sont ceux des maquettes ; ils restent des réglages et habillages de prototype à confirmer.
- Deux maquettes de la boutique attendent l'avis du porteur : « Trajet de la cible » et « Aperçu de l'amélioration héroïque ».
