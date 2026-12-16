# Comparatif de la boutique : rayon et rebonds, dégâts par voisin, total de la durée (v0.326)

**Statut.** Trois maquettes de Codex (branche `art/codex`) sont branchées dans cette version. Le porteur les a acceptées provisoirement pour le prototype le 13 décembre 2026, puis a demandé leur branchement le 16 décembre 2026 :
- « Rayon et rebonds » `93839c34` (`Visuels_Rayon_Comparatif_v0323.md`) ;
- « Dégâts par ennemi secondaire » `4bbac051` (`Visuels_Voisins_Comparatif_v0323.md`) ;
- « Dégâts sur la durée » du comparatif `6e81cacb` (`Visuels_Duree_Comparatif_v0323.md`).

Codex les a dessinées l'une sur l'autre, au-dessus du comparatif de la v0.325. Son atelier « duree-comparatif-323 » les cumule toutes. Deux maquettes de la boutique attendent encore l'avis du porteur : « Trajet de la cible » et « Aperçu de l'amélioration héroïque ».

**Aucune règle ni valeur de jeu ne change.** Le comparatif lit le catalogue et le modèle de combat sans les modifier. Libellés, couleurs et tailles sont ceux de l'atelier de Codex : ce sont des réglages et habillages de prototype à confirmer.

## Rayon et rebonds (93839c34)

![Rayon, rebond et explosion à la mort, v0.325 et v0.326](essais/boutique_v0326/Rayon_et_voisins.png)

- La ligne du rayon devient « Rayon de l’explosion (cases) », ou « Distance par rebond (cases) » pour la famille du rebond. La valeur en cases et son écart restent.
- Chaque colonne reçoit un repère de 100 × 30 px en x = 384 et 684, qui ignore la souris :
  - **explosion** (immédiate ou à la mort de la cible) : une ellipse centrée sur la cible, de 22 × 8 px de demi-axes par case, avec un trait du centre au bord. Le repère lit `radius`, ou `volatile_radius` pour l'explosion à la mort ;
  - **rebond** : deux points reliés par une flèche, à 50 px par case. La distance vaut pour chaque saut, depuis le dernier ennemi atteint.
- L'échelle est la même dans les deux colonnes. Couleurs : contour `78e1dd`, fond `285451`, points `fff1bf`.
- Sans effet secondaire, le tiret reste seul. La comparaison au renfort choisi n'affiche pas de repère.

## Dégâts par voisin (4bbac051)

- Les dégâts sur un seul voisin (`secondary_damage`, ou `volatile_damage` pour l'explosion à la mort) reçoivent la barre corail des dégâts directs : 105 × 7 px en x = 384 et 684, centrée sur la ligne, sur l'échelle commune de 0 à 80 déjà en place depuis la v0.325.
- L'explosion à la mort de l'Alchimiste et du Gobelin des braises atteint les 80 du haut de l'échelle.
- Le nombre de cibles garde sa ligne et ses silhouettes. Sans effet, « Aucun » reste sans barre. La comparaison entre renforts n'ajoute pas de ligne secondaire.

## Total de la durée (6e81cacb)

![Brûlure et malédiction, v0.325 et v0.326](essais/boutique_v0326/Duree.png)

- À côté du nom de l'effet, le comparatif donne le total maximal d'un tir isolé au niveau 1, sans bonus : « 9,6 max. » en x + 120, et une jauge de 105 × 7 px en x + 184, y + 8.
- Le total additionne les deux échéances à 1 et 2 s, hors impact initial. Il est lu dans le combat : `curse_total` applique la brûlure ou la malédiction à un modèle d'essai et multiplie les échéances programmées par leurs dégâts. Le détail « 1 s → 2 s » reste sous le total, puisque la cible peut mourir ou l'effet être renouvelé avant la seconde échéance.
- La jauge suit l'échelle de 80. Elle prend la couleur du nom, orange `ffc188` pour la brûlure ou violet `d6bcfa` pour la malédiction, sur la piste `403849`.

## Code

- **`shop_comparison.gd`** :
  - `_spreads` et la classe `Spread` pour les repères de rayon et de rebond ;
  - `_bystanders` pour les barres de dégâts par voisin ;
  - `curse_total`, avec le total et la jauge ajoutés à `_timeline` ;
  - le libellé « (cases) » sur la ligne du rayon, y compris sous le déclenchement à la mort.
- **Test** : `test_shop_comparison_v325.gd` gagne les contrôles des trois maquettes. Le total attendu est recalculé à part (deux échéances), puis comparé à celui du combat.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Le total de la durée suppose un tir isolé. Les talents, les synergies et un nouveau tir avant la fin de l'effet le changent en partie.

## Contrôles

- **régression complète** : 210 suites sur 210, 2 183 116 contrôles Godot, 17 tests Python. `test_shop_comparison_v325.gd` passe à 16 420 contrôles ;
- **défauts introduits exprès** : 22 sur le nouveau code, tous détectés, et le témoin sans défaut reste propre ;
- **atelier de Codex** « duree-comparatif-323 », rejoué avec le jeu branché en vérification seule : 44 images identiques au pixel près à sa maquette rejouée sur la v0.324. Sur la référence, ses assertions passent : 7 totaux de durée, 68 repères, 68 barres de voisins, 760 couples de renforts ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.325 :
  - 485 sont identiques et 557 ne diffèrent que par le numéro de version ;
  - 2 changent dans les comparatifs de la Horde (rebond du Traqueur troll, explosion du Grenadier gobelin) ;
  - 5 changent par une image d'animation (prévisions, compte à rebours, souveraine blessée) ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.
