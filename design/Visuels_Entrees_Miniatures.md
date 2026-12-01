# Entrées numérotées dans les miniatures de campagne

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (23a9e06b), à brancher.

![Comparatif des entrées à taille de jeu](essais/miniatures_entrees_v0275/Miniatures_entrees_avant_apres.png)

[Écran complet du Carrefour des Eaux](essais/miniatures_entrees_v0275/Mission_58_ecran_complet.png)

## Dessin essayé

Les numéros des entrées indiquent à quel point de départ correspondent les prévisions de vague. Le repère jaune indique l’entrée 1, le cyan l’entrée 2 et le mauve l’entrée 3. Les cartes à une seule entrée gardent leur point habituel.

Dans `CampaignScreen.TerrainPreview`, utiliser l’ordre des routes de `geometry()`. Pour chaque départ, décaler le centre du repère de 3 px dans le sens opposé au premier segment projeté. Dessiner un disque anticrénelé de rayon 6 px (#132621), puis un disque de rayon 5,25 px (#E5C779, #83C4C6 ou #C8A6E3 d’après les couleurs de la prévision). Centrer le numéro foncé dans le disque en corps 10 avec la largeur du caractère et les métriques verticales de la police.

## Contrôles

Les 200 cartes ont été parcourues pour vérifier la position des repères. Les 114 cartes à plusieurs entrées comptent 277 repères. La distance minimale entre leurs centres est de 16,93 px, celle entre un centre et le bord d’un losange est de 6,89 px, et celle entre un centre et le bord de la zone utile est de 8,44 px. Un emplacement proche de l’entrée 1 de la mission 103 est montré sur le comparatif.

Vingt captures couvrent les missions 1, 21, 58, 103 et 197 dans les deux factions. Les paires de captures de la mission 1 concordent pixel par pixel avec la rivière et le pont approuvés. Pour les autres, les différences restent dans la miniature. La légende et les tronçons inondés approuvés sont aussi présents dans la capture de la mission 58. Les suites de l’aperçu, de la prévision et de la navigation de campagne passent avec 3 234 contrôles réussis.
