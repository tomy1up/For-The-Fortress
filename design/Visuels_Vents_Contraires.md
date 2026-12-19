# Vents contraires · Rafales au sol

Habillage du chapitre 4 validé par le porteur le 22 novembre 2026 (lot 208a6aa). Des traînées gris bleuté rasent les ardoises de droite à gauche avec des grains de poussière. Les rafales s’atténuent aux bords du plateau et passent derrière les silhouettes. Un premier essai trop léger à taille native a été renforcé. La cadence reste réduite de 10 % pendant la mission.

![En combat à taille native sur la mission 36](essais/vents_contraires/Vents_contraires_mission_36.gif)

## Intégration

La planche `effect.headwinds/rafales.png` contient 60 images transparentes de 256 × 140 à 24 images/s. La boucle dure 2,50 s. La description emploie `idle` en mode `time`. Sur la copie d’essai, la planche est étirée sur le rectangle des quatre coins projetés du plateau et dessinée avant les éléments du décor et les unités, en combat. Sa phase suit `model.elapsed`. Le bandeau reste visible en préparation. Les traînées provisoires servent de repli. L’activation du visuel se fait dans `_draw_headwinds` par Claude Code.

## Contrôles

Vingt captures des missions 31 à 40 dans les deux factions sur une copie de la v0.240, à la troisième vague. L’extrait de la mission 36 déroule 60 images capturées sur 2,50 s de combat. La boucle de la planche contient 60 images distinctes et sa jonction est dans la plage des variations entre images adjacentes. La lecture à ×1 et ×2 suit le temps de combat. Une pause de l’arbre de scènes a figé le temps de combat et l’index de la planche à chaque vitesse dans l’atelier. Le validateur passe sur 63 dossiers. Les suites de chargement d’animation (204 contrôles), de Vents contraires (2 553) et du bandeau d’affixe (4 113) passent.

Le bandeau de Vents contraires surplombe la chaussée et des ennemis pendant la vague 3 sur les missions 36 et 39 dans la v0.240. Les étiquettes d’entrée restent lisibles. Le nouveau placement du bandeau a par ailleurs été vérifié sur les missions 174 et 180, dans les deux factions à l’avertissement et sous la Brume marine. Le chevauchement des étiquettes y est corrigé.

- [Rendu comparé sur trois cartes](essais/vents_contraires/Vents_contraires_comparatif.jpg)
- [Bandeau au-dessus du trajet sur 36 et 39](essais/vents_contraires/Bandeau_sur_la_route_36_39.jpg)
- [Vérification de la correction aux missions 174 et 180](essais/vents_contraires/Brume_marine_bandeau_v0240.jpg)

## Pictogramme des Vents contraires en v0.274

Un fanion bleu-gris tendu vers la gauche reprend le sens des rafales sur les Ardoises. Le bandeau conserve la bordure bleue et l’indication −10 % de cadence de l’affixe permanent. Pictogramme validé par le porteur pour le prototype le 30 novembre 2026 (735aa814).

[Avant-après à taille native](essais/bandeau_vents_v0274/Vents_bandeau_avant_apres.png) · [Combat dans les Ardoises](essais/bandeau_vents_v0274/Vents_en_combat.png) · [Rappel sur le littoral](essais/bandeau_vents_v0274/Vents_rappel_en_combat.png)

Ajouter le champ `id` de l’affixe à la réponse `headwinds` de `affix_banner_for`, comme pour les autres affixes. Quand le bandeau choisi porte cet identifiant, centrer `vents_permanent_24.png` sur l’ancre du pictogramme (20, 17). La sélection des bandeaux et les effets de combat suivent la v0.274.

84 captures en copie v0.274. Missions 36 Alliance et 39 Horde, puis rappels héroïques en 116 Alliance et 177 Horde. Dans le désert, les Vents reprennent l’affichage après la Tempête. Sur le littoral, ils reviennent entre deux passages de la Brume marine. Les différences dans le bandeau se limitent au pictogramme. Les étiquettes d’entrée et les états concordent entre les essais. Les tests des bandeaux, des Vents contraires et des rappels héroïques passent (10 378 contrôles).
