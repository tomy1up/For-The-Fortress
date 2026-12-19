# Statuts cumulés dans la fiche des attaquants (v0.329)

**Statut.** Maquette de Codex `a2018d08` (`Visuels_Statuts_Cumules_Inspection_v0320.md`), acceptée pour le prototype par le porteur le 11 décembre 2026 et branchée à sa demande le 19 décembre 2026.

**Aucune règle ni valeur de jeu ne change.** La fiche lit l'ennemi survolé sans le modifier. Couleurs et tailles viennent des maquettes de Codex : ce sont des réglages et habillages de prototype à confirmer.

## Ce que montre la fiche

![Golem, Bouquetin, Gueule-de-Vase et champion : v0.328 en haut, v0.329 en bas](essais/statuts_cumules_v0329/Avant_apres.png)

Jusqu'ici, une seule famille de statuts gardait ses cadres : les autres étaient réduites à du texte, ou absentes. La fiche montre maintenant toutes les familles présentes, dans cet ordre :
1. le bouclier et les traits du champion, ou la relève ;
2. la protection de la Gardienne ;
3. la capacité propre : Gueule-de-Vase ou attaquant d'un biome ;
4. la malédiction.

Chaque cadre garde le pictogramme, la palette et l'infobulle de sa famille. Les effets temporaires (ralenti, marqué, pillage, volatile) restent sur leur propre rangée, dessous.

- **Golem sous le Cor d'alarme** : les Braises et leur vignette restent visibles à côté du bouclier.
- **Bouquetin sous le Cor d'alarme** : le cadre de la charge reste, avec son seuil sur la jauge de vie.
- **Gueule-de-Vase protégée** : la protection et la régénération s'affichent ensemble.
- **Champion protégé** : le lien avec la Gardienne s'ajoute à ses traits.

Une fiche à une seule famille ne change pas. Un bouclier seul sur un ennemi ordinaire garde la ligne de son origine.

## Mise en place

- Les cadres d'une famille passent ensemble à la rangée suivante quand ils ne tiennent plus : écart de 5 px, pas de 28 px, cadres de 22 px centrés dans une rangée de 24 px. La fiche grandit avec ses rangées.
- Cas non prévu par la maquette : une famille plus large que la fiche se replie cadre par cadre, pour ne jamais déborder.

## Code

- **`inspection_marks.gd`** : `status` rend `groups` (famille et nombre de cadres) quand plusieurs familles s'appliquent ; `Sheet.place_groups` les pose.
- **Tests** : nouveau `test_combined_inspection_v329.gd`. Il reprend les situations de la maquette, puis parcourt les combinaisons de type, de bouclier, de traits, de protection et de malédiction. Deux attentes de `test_inspection_marks_v309.gd` et `test_biome_inspection_v310.gd`, qui décrivaient l'ancien repli en texte, sont adaptées.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.

## Contrôles

- **régression complète** : 212 suites sur 212, 2 188 014 contrôles Godot, 17 tests Python. Quatre contrôles ont ensuite été ajoutés au nouveau `test_combined_inspection_v329.gd`, relancé seul : 1 066 contrôles sans échec ;
- **défauts introduits exprès** : 18 sur le nouveau code, tous détectés après cet ajout, et le témoin sans défaut reste propre ;
- **atelier de Codex** rejoué avec le jeu branché : 10 images (quatre combinaisons et un témoin, dans les deux factions), identiques au pixel près à sa maquette, hors numéro de version affiché ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.328, 487 sont identiques, 559 ne diffèrent que par le numéro de version et 3 par une image d'animation. Aucune ne montre de statuts cumulés : ce sont l'atelier et les tests qui les couvrent ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.
