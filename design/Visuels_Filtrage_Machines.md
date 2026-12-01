# Filtrage des animations du Bombardier et de la Catapulte

Essai du 1er décembre 2026 sur copie v0.279 au Seuil des Cendres. Validé pour le prototype le 1er décembre 2026 (f9806529). Les huit réglages d’import sont livrés.

La génération des mipmaps réduit le crénelage de la bouche du canon, des bords de la cuillère et des traverses. Les petits détails de l’armure et du châssis deviennent aussi plus doux. Les poses, les déplacements du bras et la sortie des projectiles utilisent les mêmes planches et les mêmes instants.

![Comparatif à taille de jeu](essais/machines_filtrage_v0279/Machines_comparatif.png)

- [Bombardier nain en mouvement](essais/machines_filtrage_v0279/Machine_1.gif).
- [Catapulte gobeline en mouvement](essais/machines_filtrage_v0279/Machine_2.gif).

## Réglage essayé

Générer les mipmaps à l’import des deux PNG de `defender.alliance.bombard` et des six PNG de `defender.horde.catapult`. L’essai couvre les huit textures réimportées sur les deux dossiers et une trajectoire en jeu par unité, à E2 sur le sol volcanique. Les réglages de ces deux unités sont livrés sur la branche artistique.

## Vérification

160 captures appariées, soit 40 par unité et version. Les instants et effectifs ennemis coïncident image par image. Les suites bibliothèque d’animations et présentation des projectiles totalisent 335 contrôles ciblés réussis sur la copie réimportée. Vérification du ZIP jouable à faire par Claude Code lors de l’intégration.
