# Profondeur du plateau

Décision du porteur le 1er décembre 2026. Les éléments du monde partagent la perspective du plateau. Un élément proche peut occulter un élément éloigné. La profondeur est donnée par l’appui projeté au sol. L’altitude visuelle du sprite reste indépendante de cet ordre.

## Chevrons de l’éruption

Dans la première maquette, la passe de dessin des effets après les unités recouvrait la Braise située devant le socle sur la mission 80. La correction essayée en copie v0.284 insère les chevrons à l’appui du socle dans la liste triée des éléments de la scène, avant le défenseur en cas d’égalité. Les chevrons paraissent toujours pendant la dernière seconde de l’avertissement. Ils sont visibles tant que rien de plus proche ne les masque.

![Avant-après à taille de jeu et agrandi](essais/braises_eruptions_v0284/Alerte_profondeur_avant_apres.png)

180 nouvelles captures comparées aux 180 de la première proposition, sur 71, 77 et 80 dans les deux factions. Les états du combat, les positions enregistrées et les événements concordent. Sur la mission 80 Horde, à 11,94 s, les deux Braises sont devant le socle. Le contrôle pixel confirme que le trait orange libère la silhouette de la Braise tandis que l’autre chevron reste visible. Les trois suites Éruptions, effets de combat et visuels v0.274 totalisent 28 782 contrôles réussis sur la copie. Le code de production et l’export restent à intégrer et à vérifier.

## Relevé du rendu actuel et branchement

| Élément | Rendu observé dans la v0.284 | Ordre à appliquer |
| --- | --- | --- |
| Unités, défenseurs et aperçu d’achat | Tri commun par position verticale projetée. Le décalage d’affichage de naissance des Braises est ajouté à cette position. | Utiliser l’appui au sol avant la levée de naissance, de vol ou de saut. Garder la hauteur du sprite dans le dessin. |
| Forteresse et pièces de décor en volume | Passes fixes avant les unités. | Faire entrer les objets ancrés dans le même tri. Pour les ouvrages étendus, vérifier l’appui des parties qui peuvent être contournées. |
| Chevrons, cendres, remous individuels, éclats et silhouettes d’élimination | Les effets sont distribués dans des passes avant ou après les unités. Les chevrons de la maquette corrigée suivent le socle. | Trier un effet au sol à son point de contact et un effet attaché à l’unité à l’appui de celle-ci. Contrôler le croisement dans les deux sens en combat. |
| Chaussée, portée sur la route et voiles au sol | Calques à plat du terrain. | Garder le terrain sous les objets posés dessus. |
| Bandeaux et panneaux | Interface de l’écran. | Garder leur ordre d’interface. |

Pour vérifier un changement, choisir un recouvrement observable à taille native. Contrôler le premier plan dans les deux sens et un passage avec animation verticale. Quand un élément a plusieurs appuis éloignés, éprouver les extrémités de la pièce avec un déplacement devant et derrière. Les corrections de code en dehors de la maquette relèvent de Claude Code.

## Forteresse et décors en volume

Maquette sur copie v0.284. La forteresse rejoint la file de dessin des unités à l’appui du bâtiment, donné dans cet essai par `fortress_center(anchor)`. Bâtiment, dégâts, roi et drapeau suivent la même profondeur. La dalle de la cour est dessinée au sol et le libellé en dehors de ce tri. Chaque pièce déclarée dans `DecorArt.props` est triée par la verticale de son ancre projetée.

![Avant-après d’une traversée devant et derrière les volumes](essais/profondeur_statique_v0284/Forteresse_et_phare.png)

[Forteresse en mission 100 à taille de jeu](essais/profondeur_statique_v0284/Mission_100_native.png) · [Forteresse pendant la Brume marine en mission 162](essais/profondeur_statique_v0284/Forteresse_et_brume.png).

36 captures en scène contrôlée et 36 captures en combat ordinaire sur les missions 2, 100 et 162 dans les deux factions. Pour les scènes contrôlées, le rendu place un ennemi à 12 px de part et d’autre de l’appui du volume. Les comparaisons de la mission 100 et du phare de la 162 confirment par les pixels que le volume masque l’ennemi arrière dans les deux factions. Le rendu local au premier plan correspond à la passe fixe utilisée comme témoin. En combat ordinaire, les états enregistrés concordent. La forteresse est dessinée au-dessus du voile au sol en 162, comme les unités, ce qui laisse ses murs plus nets. Quelques poses d’attaque du défenseur diffèrent entre les captures.

Quatre suites ciblées totalisent 39 716 contrôles réussis sur la copie. Le paquet Windows reste à vérifier. Les pins et autres décors hérités, les gros ouvrages à plusieurs appuis et les effets ancrés sont à couvrir dans la suite du branchement.

## Cendres d’une éruption active

Dans la maquette v0.284, les cendres sont dessinées immédiatement après le défenseur désactivé, dans la même passe triée. Quand le Golem passe devant, sa silhouette masque le panache à l’endroit du recouvrement. Quand le Golem est derrière, le défenseur et les cendres restent au premier plan. La maquette conserve la durée, l’emplacement, les planches et le déclenchement de l’éruption.

![Golem devant et derrière les cendres](essais/profondeur_cendres_v0284/Cendres_et_golem.png)

40 captures en scène contrôlée de combat sur 77 et 80 dans les deux factions. Le Golem témoin est dessiné à 13 px de part et d’autre de l’appui du défenseur. À profondeur arrière, le résultat au point de recouvrement correspond à la passe fixe. À profondeur avant, la silhouette redevient visible. Les trois suites Éruptions, effets de combat et visuels v0.274 totalisent 28 782 contrôles réussis sur la copie. Le branchement et l’export Windows restent à faire.

## Arbres, rochers et ruines sur la copie v0.287

L’audit de Claude Code couvre les 200 missions sur la v0.286. La vérification visuelle complémentaire ci-dessous compare cette version et une copie du rendu v0.287 en cours de travail. [Audit complet](Audit_profondeur_v0286.md).

![Portée et losange derrière les décors, à taille de jeu et agrandis](essais/profondeur_vegetation_v0287/Portee_et_decor.png)

Dans les captures de la mission 3, le sommet du pin masque le bord du losange. Sur les missions 17 et 41, le tracé de la portée s’interrompt à l’endroit du rocher et de la ruine côté Alliance. L’unité de test côté Horde a une portée différente et le tracé ne rencontre pas ces pièces dans les deux cadrages témoins.

![Une unité passe derrière et devant le pin et la ruine](essais/profondeur_vegetation_v0287/Passage_devant_derriere.png)

Les huit captures mises en scène de la vague 1 placent une unité à 11 px de part et d’autre de l’appui du pin ou de la ruine, pour les deux factions. Les douze autres captures montrent les cartes en préparation avant et après le tri. Les trois suites ciblées totalisent 41 175 contrôles réussis. L’essai utilise le rendu de la copie de travail v0.287, identifié par l’empreinte Git `b6f1daa8b2ba551c2b95bd031516b3e503c6bb6d` de `valley_view.gd`. Le jeu exporté reste à vérifier.

## Projectiles en vol sur la copie v0.287

Les captures mettent en scène un carreau et une hache sur deux plans, à 9 px de part et d’autre de l’appui du défenseur. Le moteur dessine les projectiles habituels du jeu. Lorsque le projectile est derrière le défenseur, sa silhouette le masque puis le libère à la sortie. Devant le défenseur, le projectile reste visible.

![Carreau et hache derrière et devant leur obstacle](essais/profondeur_tirs_v0287/Carreau_et_hache.png)

88 captures de la vague 1 sur les missions 2 et 94, dans les deux factions, en comparant la v0.286 à la copie de travail v0.287. Les captures incluent un témoin sans tir et cinq échantillons de chaque trajet. Le projectile disparaît entièrement sur au moins une des images à l’arrière dans chacun des quatre cas. Au premier plan, le relevé de pixels dans le cadre du projectile est identique à la v0.286. Les trois suites ciblées totalisent 4 493 contrôles réussis. L’empreinte du rendu essayé est `b6f1daa8b2ba551c2b95bd031516b3e503c6bb6d`. L’export Windows reste à vérifier.

## Éliminations sur la copie v0.287

Deux scènes d’essai comparent la chute d’un guerrier sur 2 avec celle d’un capitaine sur 94. Le moteur déclenche lui-même l’élimination. La scène place ensuite l’appui de l’effet à 14 px devant ou derrière le défenseur immobile. Dans la copie v0.287, le défenseur masque les parties de la chute situées derrière lui. Au premier plan, la chute et son éclat restent visibles.

![Chutes derrière et devant un défenseur](essais/profondeur_chutes_v0287/Chutes_devant_derriere.png)

112 captures entre les deux versions, les deux missions et les deux factions. Sept instants par situation, d’avant l’élimination jusqu’à l’extinction. La comparaison de pixels autour du défenseur confirme le recouvrement à l’arrière et retrouve le même rendu local au premier plan sur les deux scènes de la planche. Les événements et états enregistrés concordent. Les trois suites Éliminations, Signal et Garnison donnent 283 contrôles réussis. Empreinte du rendu essayé `b6f1daa8b2ba551c2b95bd031516b3e503c6bb6d`. L’export Windows reste à vérifier.

## Impacts et cercles de zone sur la copie v0.287

Deux scènes d’essai placent un impact derrière puis devant un défenseur immobile. En v0.287, le défenseur masque l’éclat d’un carreau ou celui du Sapeur quand le point d’impact est derrière. L’éclat redevient visible si le point est devant. Le cercle de zone du Sapeur reste à plat sur le sol et passe sous le défenseur dans les deux cas.

![Impacts et cercles de zone derrière et devant un défenseur](essais/profondeur_impacts_v0287/Impacts_devant_derriere.png)

88 captures de la vague 1 sur les missions 2 et 94, dans les deux factions, en comparant la v0.286 et la copie de travail v0.287. Les captures incluent un témoin sans impact et cinq échantillons de chaque effet. Le point d’impact est posé 11 px derrière ou 8 px devant l’appui du défenseur. Au premier plan, le relevé de pixels du carreau concorde avec le témoin v0.286. L’écart d’affichage de l’explosion au premier plan vient du cercle de zone qui passe sous les silhouettes. Les trois suites ciblées totalisent 28 638 contrôles réussis. Empreinte du rendu essayé `b6f1daa8b2ba551c2b95bd031516b3e503c6bb6d`. L’export Windows reste à vérifier.

## Nappes au sol et transfert d’âme sur la copie v0.287

Les Vapeurs toxiques de la mission 51 colorent le sol autour du défenseur. Les volutes du Drain d’âmes de la mission 191 restent au sol autour des silhouettes. Le transfert violet est dessiné à sa propre profondeur. En v0.286, le transfert traverse le visage du Sapeur même quand il est derrière. En v0.287, le Sapeur proche le masque. Quand le transfert passe devant, il reste visible et l’éclat se dessine à l’arrivée.

![Vapeurs au sol et transfert violet devant ou derrière le Sapeur](essais/profondeur_nappes_v0287/Vapeurs_et_ames.png)

[Mission 191 à taille de jeu pendant le Drain d’âmes](essais/profondeur_nappes_v0287/Drain_au_sol_taille_native.png).

128 captures en vague 1 sur deux missions dans les deux factions. Les états des affixes et les événements observés concordent. Les nappes sont prises aux instants habituels du combat. Pour éprouver le recouvrement, le transfert violet est mis en scène à deux profondeurs autour d’un défenseur, avec un point d’arrivée de test. L’affichage local au premier plan concorde au pixel sur les quatre instants de vol et d’arrivée comparés dans chaque faction. Trois suites ciblées totalisent 29 773 contrôles réussis. Empreinte du rendu essayé `b6f1daa8b2ba551c2b95bd031516b3e503c6bb6d`. L’export Windows reste à vérifier.

## Amas de l’Éboulement sur la copie v0.287

L’amas est dessiné à la profondeur de l’entrée bloquée. Les rochers masquent les parties de l’ennemi qu’ils recouvrent quand il se trouve derrière. Quand l’ennemi passe devant, sa silhouette reste visible. Sur la planche, l’amas s’est effacé à 16,95 s et la voie se rouvre côté combat à 17 s.

![Éboulement et passage d’unités sur les missions 134 et 140](essais/profondeur_amas_v0287/Amas_et_unites.png)

80 captures de vague 1 sur deux cartes de la mine, dans les deux factions, en comparant la v0.286 et la copie de travail v0.287. Les dix instants couvrent l’annonce, l’assemblage, l’amas stable et la réouverture. Pour éprouver les recouvrements, les deux prises à 13,04 et 13,20 s placent l’appui d’un ennemi derrière puis devant l’amas. Les états du combat et la route touchée concordent. Les trois suites ciblées totalisent 31 118 contrôles réussis. L’export Windows reste à vérifier.

## Givre et ombres sous les silhouettes sur la copie v0.287

Deux unités sont rapprochées pour contrôler le recouvrement des pieds. Le moteur ralentit celle du premier plan pendant deux secondes. Le givre reste sous les deux silhouettes. L’écart par rapport à la v0.286 est discret dans ces scènes, au plus 11 pixels de plus de 18 niveaux par canal dans le cadre contrôlé.

![Givre au pied de deux ennemis rapprochés](essais/profondeur_marques_sol_v0287/Givre_et_ombres.png)

Lors d’un bond naturel des Courants ascendants en 141, la silhouette s’élève de 20 px au pic. L’ombre suit la route sous l’unité, puis se rapproche visuellement à l’atterrissage.

![Ombre avant, pendant et après un bond des Courants](essais/profondeur_marques_sol_v0287/Ombre_pendant_le_bond.png)

40 captures de ralentissement mis en scène sur les missions 2 et 54 dans les deux factions. Dix captures supplémentaires en combat sur 141, avant, pendant et après le bond dans les deux factions. Les suites du ralentissement, des affixes et des repères de combat totalisent 24 638 contrôles réussis. L’export Windows reste à vérifier.

## Pastille de niveau près de la forteresse

Maquette du 1er décembre 2026 sur la v0.287. En mission 122, la forteresse et sa hampe recouvrent encore une partie de la pastille près du défenseur. La proposition la pose à hauteur du socle sur son flanc droit, dans un espace dégagé. L’ordre de profondeur suit toujours l’appui du défenseur.

![Pastille 4B dans les deux factions, avant et après](essais/pastilles_niveau_v0287/Pastille_mission_122.png)

[Mission 122 en plein écran](essais/pastilles_niveau_v0287/Mission_122_taille_native.png)

Après les trois positions actuelles de `level_badge_spot`, essayer (+35, 0) px lorsque la position retenue recoupe encore la silhouette de la forteresse. Vérifier la marge de 12 px autour de ce centre avant de le retenir. La mesure d’occlusion au rayon de 12 px porte sur la silhouette simplifiée. Le rendu en mission 122 vérifie aussi la séparation réelle avec la hampe et la bannière. Garder la position choisie d’un niveau à l’autre.

Sur les 1 200 emplacements des 200 missions, la maquette déplace uniquement celui de la mission 122. Vingt-quatre captures dans les deux factions couvrent les niveaux 2 et 4B de la 122 et deux positions de contrôle aux missions 123 et 136. Le rendu de la pastille décalée est identique au pixel près à un rendu témoin sans recouvrement, dans sa zone de 27 × 27 px. Les positions et pixels des deux témoins concordent. La suite actuelle du tri passe ses 17 126 contrôles avec la maquette désactivée. Le porteur a accepté la maquette pour le prototype le 1er décembre 2026 (6ef37219). Le branchement reste à faire.
