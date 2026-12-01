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
