# Filtrage du Marchand mercenaire et du Pillard gobelin

Essai du 1er décembre 2026 au Ravin des Ardoises, sur copie v0.279. Validé pour le prototype le 1er décembre 2026 (0f885115). Les quatre réglages d’import sont livrés.

Le filtrage adoucit les contours du manteau du Marchand et des oreilles et du sac du Pillard. Les petits motifs du sac et les détails du visage s’adoucissent aussi. Le jeton, l’apparition du badge et les gestes restent synchronisés de la même façon dans les deux versions de l’essai.

![Comparatif en combat](essais/pillage_filtrage_v0279/Pillage_comparatif.png)

- [Marchand mercenaire](essais/pillage_filtrage_v0279/Pillage_1.gif).
- [Pillard gobelin](essais/pillage_filtrage_v0279/Pillage_2.gif).

## Moment d’apparition du badge

Dans le test, le badge du Marchand apparaît dès le déclenchement du tir, avant son geste de lâcher. Celui du Pillard apparaît 0,36 s après le déclenchement, à la précision des captures de 40 ms. Ce décalage se retrouve avant et après filtrage. Dans le code actuel, seul le Pillard (type 41) figure dans `LOOT_DISPLAY_TYPES`. Claude Code peut reprendre cette synchronisation pour le Marchand (type 36) si le comportement visuel doit être aligné.

## Vérification

Quatre PNG réimportés avec `mipmaps/generate=true` dans une copie d’essai, deux par unité. 160 captures appariées à E2, 40 par unité et version. L’effet est actif chez les deux unités. Les instants et compteurs d’effets visibles coïncident image par image. Deux suites totalisent 315 contrôles ciblés réussis. Vérification du ZIP jouable à faire par Claude Code lors d’une intégration.
