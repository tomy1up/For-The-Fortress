# Cor d’alarme · Citadelle

Proposition du 24 novembre 2026 sur la v0.248 pour les missions 81 à 100. Un pictogramme de cor en laiton s’anime dans le bandeau. À l’impulsion, chaque ennemi protégé reçoit un bref éclat doré et un bouclier translucide à facettes. Le contour s’allège quand les corps se rapprochent. Une barre dorée juste au-dessus des PV garde la quantité de protection visible. À la rupture du bouclier, quelques éclats se dissipent.

- [GIF du Siège à taille de jeu et en agrandi](essais/alarme_v0248/Cor_alarme_en_combat.gif)
- [Comparatif avec le repère provisoire](essais/alarme_v0248/Cor_alarme_comparatif.jpg)

## Planches et branchement proposé

`prototype/assets/animations/effect.alarm/` contient cinq planches transparentes, cadre 104 × 96, ancre (52 ; 66), hauteur affichée 96 px à l’échelle 1.

| État | Planche | Utilisation essayée |
| --- | --- | --- |
| `warning` | 24 images en progression | Cor dans le bandeau pendant les 3 s d’annonce. Échelle 0,44, décalage (−1 ; +1) depuis l’icône existante. |
| `spawn` | 33 images sur 0,55 s | Trois ondes autour du cor à l’impulsion. Dernière pose tenue jusqu’à la fin du bandeau. |
| `level_up` | 20 images sur 0,40 s | Éclat d’activation attaché à l’ennemi, avec la position de l’événement en repli. |
| `idle` | 24 images, 18 IPS | Bouclier tant que la réserve reste positive, indépendant des 2 s d’affichage du bandeau. |
| `death` | 16 images sur 0,27 s | Rupture dès que l’absorption épuise la réserve, y compris après un dégât de zone. |

À taille de jeu, la barre de protection mesure jusqu’à 24 × 2 px. Dans l’essai, elle est placée 4 px au-dessus des PV. Le contour s’atténue progressivement quand le voisin projeté le plus proche se trouve entre 46 et 15 px. Il passe de 0,94 à 0,42 d’opacité et d’une échelle relative de 1 à 0,80 pour rester lisible à côté des autres unités. L’éclat suit le même principe. Le code d’essai trace les événements d’application et de rupture avec l’identifiant de l’unité pour pouvoir la suivre au rendu. Les données du combat et les valeurs de bouclier sont celles du moteur. Jouer les planches en temps de combat et conserver le repère provisoire en repli.

## Contrôles

159 captures v0.248 sur les missions 81, 84, 92 et 94, Alliance et Horde. Deux impulsions contrôlées, à 15 et 30 s. En mission 92 Horde, sept ennemis ont simultanément leur réserve à 15,14 s, dont deux à 15,6 px d’écart. Deux boucliers sont encore présents après disparition du bandeau à 17,2 s. Des ruptures ont été observées sous des tirs des défenseurs sur les quatre missions. Validateur à zéro problème sur 70 dossiers. Bibliothèque d’animations, affixes de biome et bandeaux passent, soit 6 669 contrôles ciblés. Branchement essayé dans une copie isolée. Le porteur valide le premier jet et demande d’affiner ensuite la lisibilité des boucliers. Intégration à effectuer par Claude Code.

## Boucliers dans les groupes en v0.274

Réglage validé par le porteur pour le prototype le 29 novembre 2026 (66592895). Quand les ennemis se rapprochent, l’enveloppe dorée s’efface progressivement au profit d’un petit écu qui signale la protection à côté d’une barre plus courte. Le reste de la silhouette est plus lisible. Deux ennemis dont les jauges coïncident exactement peuvent encore se masquer.

[Avant-après en combat à taille native et agrandi](essais/alarme_compact_v0274/Boucliers_en_groupe_avant_apres.png)

Pour reproduire l’essai, interpoler progressivement la transition sur la distance projetée du voisin le plus proche. Le repère compact est invisible à 34 px et entièrement visible à 21 px. À la fin de la transition, l’enveloppe conserve 22 % de son opacité déjà atténuée par le groupe. La barre dorée habituelle s’efface dans la même transition. Dessiner l’écu de 8 × 8 px et la réserve de 13 × 1 px sur un fond brun sombre après les silhouettes, avant les impacts. Par rapport au coin supérieur gauche des PV, l’écu commence en (1, −8) et la réserve en (10, −4). Garder au moins un pixel de réserve tant que le bouclier est positif. Les formats du Cor d’alarme, les éclats d’application et de rupture, et les valeurs de protection restent ceux de la v0.274.

126 captures sur une copie de la v0.274. Missions 92 en Horde, 94 en Alliance et 92 en Alliance Héroïque, avec tirage de vague fixé pour la comparaison. Au plus serré, les centres des silhouettes coïncident. Les positions, les réserves et les événements de rupture sont identiques dans chaque paire d’essais. Le validateur signale zéro problème sur 88 dossiers. Les suites des animations, des affixes et des rappels héroïques passent, soit 3 864 contrôles ciblés.

## La Garnison sous le cor en v0.284

Les décors adaptés aux nouveaux tracés sont actifs depuis la v0.242. Les 96 captures de combat en vague 10 sur les missions 94, 97 et 100, dans les deux factions, couvrent les annonces, le premier cor à 15 s et le retour du cor à 30 s. Les deux capitaines reçoivent bien la protection à chaque impulsion.

L’écu doré de l’affixe reste distinct du bouclier rouge porté par le Capitaine orc. L’armure bleue et or et la hallebarde du Capitaine humain restent visibles sous l’enveloppe. En mission 94, à 30,2 s, le boss et un capitaine se croisent avec environ 4 px entre les appuis projetés. Leurs silhouettes se recouvrent brièvement. La comparaison montre ce cas naturel et une vague finale plus espacée.

![Capitaines orc et humain, avant et pendant les boucliers](essais/garnison_cor_v0284/Capitaines_et_boucliers.png)

[Mission 94 à taille de jeu](essais/garnison_cor_v0284/Mission_94_taille_native.png).

Les suites Garnison, chapitre 10 et affixes totalisent 5 884 contrôles réussis sur la copie d’essai. L’export Windows reste à vérifier.
