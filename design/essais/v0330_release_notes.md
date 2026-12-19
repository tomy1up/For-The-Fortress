# Prototype v0.330 — Cartes et aperçus de la boutique

**Sur les cartes**
- Le rôle de chaque recrue a son pictogramme, et l'unité dont elle partage les talents a son portrait.
- Les dégâts par rebond, par voisin, de brûlure ou de malédiction sont rangés en colonnes qui ne bougent plus.
- Une recrue améliorée montre ses dégâts en Héroïque et en Mythique dans une pastille violette, à côté de ceux du Normal.
- Une recrue acquise montre en jauges ce qui manque pour l'améliorer : missions du Normal et PO.

**Avant de cliquer**
- « Choisir pour la mission » et « Sans renfort » montrent le changement à droite de la quatrième case. La coche reste au choix enregistré jusqu'au clic.
- Un seul aperçu s'affiche à la fois, celui de la dernière action. En quittant un bouton, celui qui reste survolé ou ciblé au clavier reprend la main.

**Aucune règle ni valeur de jeu ne change.**

Dix maquettes de Codex du 14 décembre 2026, accord du porteur confirmé le 19 décembre 2026. Fiche : `design/Boutique_cartes_v0330.md`.

## Contrôles

- **régression complète** : 213 suites sur 213, 2 198 457 contrôles Godot, 17 tests Python. Des contrôles ont ensuite été ajoutés au nouveau `test_shop_cards_v330.gd`, relancé seul : 7 919 contrôles sans échec ;
- **défauts introduits exprès** : 26 détectés sur 27 après cet ajout. Le dernier (aperçu gardé après « Sans renfort ») n'a aucun effet visible, car le bouton devient inactif au clic ; le témoin sans défaut reste propre ;
- **ateliers de Codex** rejoués avec sa grille finale des dégâts secondaires : 176 images, 156 identiques au pixel près. Pour les 56 images des conditions de l'amélioration, seule la zone du statut et des boutons est comparée. Les 20 autres diffèrent seulement sur la carte survolée, où le jeu montre les gains de la v0.328, absents de l'atelier. L'atelier propre à `a82cae22` n'a pas été rejoué : ses pastilles sont contrôlées dans l'atelier d'alignement, qui les remplace ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.329, 479 sont identiques, 557 ne diffèrent que par le numéro de version, 8 montrent la boutique et 5 une image d'animation ;
- **régression visuelle** sur l'export, bureau caché : 251 captures, dont 249 sans écart. Les 2 autres sont les pages de la boutique, changées exprès : leurs références ont été regardées puis mises à jour.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Couleurs et tailles viennent des maquettes ; elles restent des réglages et habillages de prototype à confirmer.
