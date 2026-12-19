# Prototype v0.329 — Statuts cumulés dans la fiche des attaquants

Quand un attaquant a plusieurs statuts, sa fiche les montre tous, chacun avec son pictogramme et sa couleur : bouclier et traits, protection de la Gardienne, capacité propre, malédiction.

- **Golem et Bouquetin sous le Cor d'alarme** : les Braises et la charge gardent leur cadre à côté du bouclier.
- **Gueule-de-Vase protégée** : la protection et la régénération s'affichent ensemble.
- **Champion protégé** : le lien avec la Gardienne s'ajoute à ses traits.

**Aucune règle ni valeur de jeu ne change.** Une fiche avec une seule sorte de statut reste comme avant.

Maquette de Codex `a2018d08`, acceptée pour le prototype par le porteur le 11 décembre 2026 et branchée à sa demande le 19 décembre 2026. Fiche : `design/Statuts_cumules_v0329.md`.

## Contrôles

- **régression complète** : 212 suites sur 212, 2 188 014 contrôles Godot, 17 tests Python. Quatre contrôles ont ensuite été ajoutés au nouveau `test_combined_inspection_v329.gd`, relancé seul : 1 066 contrôles sans échec ;
- **défauts introduits exprès** : 18 sur le nouveau code, tous détectés après cet ajout, et le témoin sans défaut reste propre ;
- **atelier de Codex** rejoué avec le jeu branché : 10 images (quatre combinaisons et un témoin, dans les deux factions), identiques au pixel près à sa maquette, hors numéro de version affiché ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.328, 487 sont identiques, 559 ne diffèrent que par le numéro de version et 3 par une image d'animation. Aucune ne montre de statuts cumulés : ce sont l'atelier et les tests qui les couvrent ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Couleurs et tailles viennent des maquettes ; elles restent des réglages et habillages de prototype à confirmer.
