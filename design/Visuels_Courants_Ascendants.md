# Courants ascendants · Îles flottantes

Proposition du 28 novembre 2026 sur la v0.263. Les filets de vent annoncent l’impulsion sur les routes. Un remous jaillit au point de départ, soulève l’ennemi et l’accompagne au-dessus du chemin. Au retour au sol, l’écart entre la silhouette et son ombre se referme, puis un dernier remous s’efface. Les virages suivent la distance le long de la route. Les deux factions utilisent les mêmes planches d’effet.

- [GIF du Ponton des Nuées à taille de jeu et en agrandi](essais/courants_v0263/Courants_ascendants_en_combat.gif)
- [Comparatif et rappel en Héroïque sur la côte](essais/courants_v0263/Courants_ascendants_comparatif.jpg)

## Planches et branchement proposé

`prototype/assets/animations/effect.updraft/` contient quatre planches transparentes, cadre 112 × 88, ancre (56 ; 62), hauteur affichée 88 px à l’échelle 1.

| État | Planche | Utilisation essayée |
| --- | --- | --- |
| `warning` | 28 images en progression | Trois remous à 19, 47 et 76 % de chaque route pendant l’annonce. Dédupliquer les positions à moins de 53 px. |
| `spawn` | 18 images sur 0,30 s | Remous ascendant au point de départ. |
| `hurt` | 16 images sur 0,34 s | Filets de vent sous les pieds, orientés selon la tangente locale de la route. |
| `death` | 14 images sur 0,24 s | Remous au point d’arrivée de l’impulsion, lancé à 0,30 s. |

Pour l’essai, renseigner l’identifiant de l’ennemi, sa distance avant l’impulsion et celle gagnée dans l’événement `updraft`. Calculer l’appui visuel entre la distance de départ et la position courante du modèle avec un raccord progressif de 0,34 s en temps de combat. L’ombre reste sur la route. La silhouette et ses jauges sont relevées par une parabole jusqu’à 20 px pour un bond d’une case, avec 47 % de cette hauteur pour l’Aigle des cimes. La phase de marche est tenue au décollage et rejoint celle du trajet entre 0,24 et 0,34 s. Les ennemis sous terre conservent leur rendu actuel. Conserver les conditions de ciblage et le bond immédiat côté simulation. Le rendu provisoire peut servir de repli si les planches manquent.

## Contrôles

153 captures sur une copie v0.263. Missions 141, 148, 151 et 160 en Normal dans les deux factions, puis mission 166 Horde en Héroïque. Sur le Ponton des Nuées, sept ennemis bondissent à l’impulsion. Deux cycles contrôlés dans chaque essai. Le rappel en Héroïque se déclenche à 9 s et 24 s sur la mission 166, avec cinq ennemis à la première impulsion. Vérifié dans les journaux que le bond du moteur reste d’au plus une case et que le dessin rejoint la distance du modèle après le bond. Validateur à zéro problème sur 71 dossiers. 235 contrôles de bibliothèque d’animations et 1 193 d’affixes réussis. Le branchement a été essayé en copie isolée et est prêt à intégrer par Claude Code après la validation du 29 novembre.

## Contrôle des remous regroupés en v0.273

Réglage validé pour le prototype le 29 novembre. Quand des ennemis voisins bondissent ensemble, ils partagent un remous de départ ou de retour au sol. Chaque silhouette garde son propre bond, son ombre, sa jauge et son filet de vent. Le rendu du bond reste lié au temps de combat.

[Avant-après en combat, mission 141](essais/courants_v0273/Courants_regroupes_en_combat.gif) · [Rappel en Héroïque, mission 166](essais/courants_v0273/Courants_rappel_heroique.png)

Pour le branchement, regrouper séparément les remous de départ et d’arrivée à moins de 25 px et 45 ms d’écart. Prendre la position projetée moyenne du groupe. Augmenter la taille de 10 % par ennemi supplémentaire jusqu’à trois. Les filets individuels et la durée du bond de 0,34 s conservent les réglages ci-dessus. La même planche sert aux deux factions.

168 captures sur la copie v0.273. Sur la mission 141, deux ennemis ont été rapprochés pour observer le cas encombré en Alliance. Sept ennemis bondissent et le regroupement réduit de sept à six les remous de départ. Le pic de levée est de 20 px. Le rappel naturel sur la mission 166 en Héroïque, côté Horde, montre cinq ennemis à la première impulsion. Les distances de combat et les instants de déclenchement sont identiques dans les comparaisons de la mission 141. Le validateur signale zéro problème sur 89 dossiers. Les trois suites ciblées totalisent 3 865 contrôles réussis.

## Lecture aux vitesses du jeu en v0.274

[GIF comparatif à vitesse ×1 et ×2](essais/courants_v0274/Courants_vitesses_1_et_2.gif) · [Rappel Héroïque à vitesse ×2](essais/courants_v0274/Courants_rappel_heroique_x2.png)

L’essai active les deux vitesses du jeu sur une copie de la v0.274 à 60 images par seconde. Sur les sept ennemis de la mission 141, la levée est visible pendant 20 images à ×1 et 10 à ×2. L’ombre reste au sol et les appuis visuels reviennent sur la position du modèle à la fin du bond, après 0,34 s de combat. Le rappel de la mission 166 en Horde Héroïque affiche aussi son impulsion à ×2 sur cinq ennemis, pendant dix images.

165 captures réparties entre ces trois lectures. Les suites des affixes et des rappels héroïques passent (3 598 contrôles). Le porteur a validé l’habillage et le regroupement pour le prototype le 29 novembre. Le branchement par Claude Code reste à faire.

## Pictogramme des Courants ascendants en v0.274

Un remous au sol prolongé d’une flèche vers le haut identifie l’affixe. Il est doré à l’annonce et vert pâle à l’impulsion. Sur le littoral, sa silhouette verticale se distingue des nappes horizontales de la Brume marine. Pictogramme et libellé validés par le porteur pour le prototype le 29 novembre 2026 (d9cf087e).

[Avant-après à taille native et relais avec la Brume](essais/bandeau_courants_v0274/Courants_bandeau_avant_apres.png) · [Îles flottantes en combat](essais/bandeau_courants_v0274/Courants_en_combat.png) · [Rappel sur le littoral](essais/bandeau_courants_v0274/Courants_rappel_en_combat.png)

Centrer le PNG de 24 × 24 px sur l’ancre du pictogramme du bandeau (20, 17). Avec l’identifiant `updraft`, utiliser `courants_warning_24.png` pour `warning` et `courants_active_24.png` pour `active`. L’annonce héroïque utilise « bond 1 case » dans l’essai, car « bond d’une case » est tronqué quand le préfixe « Rappel » est présent. La valeur et le pluriel viennent du nombre de cases de l’affixe. Seule l’annonce du rappel est raccourcie.

92 captures en copie v0.274. Missions 141 Alliance et 156 Horde, puis rappels des missions 175 Alliance et 166 Horde. Sur la 175, les Courants sont actifs à 9,1 s, puis la Brume s’affiche en annonce à 11,5 s et en activité à 14,5 s. Les états, temps restants, étiquettes d’entrée et valeurs d’or concordent dans les comparaisons. Les différences dans le bandeau se limitent au pictogramme et au texte raccourci. Les suites des bandeaux, des affixes et des rappels héroïques passent (8 873 contrôles).
