# Prototype v0.334 — Le Guerrier orc marche avec son vrai dessin

**En combat**
- Le Guerrier orc retrouve son dessin d'origine en marchant : visage, défenses, sangles, tissus et hache viennent directement des peintures de l'unité, avec leurs traits marqués.
- Ses jambes sont refaites en volume : le talon se pose, le pied porte le corps à plat, puis pousse sur la pointe.
- Il est un peu plus grand à l'écran, comme son illustration (environ 34 px au lieu de 31), et ses images sont deux fois plus fines pour le zoom.
- Il garde sa hache dans la main droite et sa sangle sur la même épaule dans les quatre directions du chemin, y compris après un virage. Son pas continue sans changer de pied d'appui.
- Le survol suit son corps, et non plus le cadre de son image : dans un groupe serré, on vise plus facilement ses voisins.

**Aucune règle ni valeur de jeu ne change.**

Marche adoptée par le porteur le 22 décembre 2026, puis corrigée à sa demande : la hache ne change jamais de main, et le bras droit de la vue sud-ouest vient d'une peinture de Codex faite pour cette direction. Publication demandée par le porteur le même jour. Fiche : `design/Decision_animation_3D_2026-12-21.md`.

**Pour les prochaines unités** : la méthode est décrite de bout en bout dans `design/Guide_animation_unites.md`, et la chaîne de fabrication est dans `prototype/tools/animation_3d/`. Elle n'est pas incluse dans le jeu.

## Contrôles

- **Animation** : 100 contrôles sur les planches (appuis, genoux, raccord, teintes, main de l'arme) et 50 sur la structure du corps, sans défaut. Les 48 poses de la vue sud-ouest ont été regardées en gros plan.
- **Combat** : missions 41 et 62 filmées à 60 images/s, avec virages, dans les quatre directions.
- **Validateur d'animations** : 92 dossiers, aucun problème.
- **Régression complète** : 215 suites sur 215, 2 199 408 contrôles Godot, 17 tests Python.
- **Régression visuelle** : 251 captures. Celles où l'orc marche changent, et lui seul ; références renouvelées après examen, puis recontrôlées.
- **Paquet** : 1 240 contrôles de sources et 1 049 captures sans erreur. Face à la v0.333, 19 captures changent au-delà du numéro de version : 17 aux endroits où l'orc apparaît, 2 de quelques pixels de poussière animée. Une première vérification avait refusé le paquet : l'orc captait le survol de la tortue voisine ; corrigé, testé et entièrement revérifié.

## Limites

- Seule la marche du Guerrier orc est faite ainsi. Les autres unités gardent leurs animations dessinées.
- Trois des quatre vues sont peintes par Codex. La vue nord-ouest (de dos, vers la gauche) est composée avec les pièces de la vue nord-est.
- La chaîne de fabrication n'a été éprouvée que sur l'orc et ses variantes. Une autre morphologie demandera sans doute des réglages.
