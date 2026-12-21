# Prototype v0.333 — Marche du Guerrier orc en 3D

**En combat**
- Le Guerrier orc marche désormais avec une animation modélisée en 3D, puis rendue en sprites avec les traits et le contour du jeu.
- Il a quatre vues sans miroir, selon le sens du chemin : il garde toujours sa hache dans la main droite.
- Le cycle compte 48 poses. Il suit la distance parcourue, donc la vitesse du jeu, les ralentissements et les pauses.
- Sa taille à l'écran ne change pas (environ 31 px).

**Aucune règle ni valeur de jeu ne change.**

C'est la première unité animée selon la décision du porteur du 21 décembre 2026 (animation en 3D rendue en sprites). Le modèle est construit d'après les vues de référence de Codex. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

## Contrôles

- **validateur d'animations** : 92 dossiers, aucun problème ;
- **régression complète** : 215 suites sur 215, 2 199 202 contrôles Godot, 17 tests Python ;
- **régression visuelle** : 29 captures changées sur 251, toutes côté Alliance, là où le Guerrier apparaît. Seule sa silhouette change. Les références ont été renouvelées après examen ;
- **captures en combat** (mission 41, Alliance) : quatre vues, virages, recouvrement par un défenseur placé devant, vidéo à 60 images/s ;
- **paquet** : 1 240 contrôles de sources sans erreur. Sur 1 049 captures comparées à la v0.332, 17 changent au-delà du numéro de version, aux endroits où le Guerrier apparaît.

## Limites

- Style, foulée et lisibilité au zoom ×2 : à juger en jeu par le porteur.
- À côté de l'ancienne marche, les couleurs sont plus vives, la silhouette plus fine et la hache moins lisible, surtout dans la vue sud-est où le corps la masque en partie.
- Retouches suggérées par Codex, pas encore faites : filet sombre sous le bandana et à la mâchoire, reflet sur le tranchant, hache un peu plus écartée du corps.
- Les autres unités gardent leurs animations dessinées jusqu'à leur remplacement contrôlé.
