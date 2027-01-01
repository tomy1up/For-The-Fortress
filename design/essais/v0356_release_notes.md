# Prototype v0.356 — Les recrues de la Fureur reviennent au niveau

**Horde : onze unités de boutique de la Fureur de guerre sont moins puissantes.** Avec l'une d'elles, l'armée gardait 11 à 27 points de PV de forteresse de plus que la meilleure armée sans boutique. L'écart est maintenant compris entre −7 et +1.

| Unité | Dégâts avant | Dégâts maintenant |
| --- | --- | --- |
| Traqueur troll | 10, rebond 4 | 7, rebond 2,8 |
| Lance-épieu orc | 15 | 8,2 |
| Hache en chaîne | 12, rebonds 7,5 | 9,3, rebonds 5,8 |
| Lanceur double troll | 6,2 | 4 |
| Sarbacane gobeline | 8,5 | 5 |
| Lance-éclats gobelin | 3,5 | 2,7 |
| Ancien des tribus | 16 | 9,4 |
| Pillard gobelin | 10,5 | 6,3 |
| Baliste de guerre | 36 | 25 |
| Chef de guerre vétéran | 11 | 8,1 |

- Leurs spécialisations de niveau 4 baissent dans la même proportion.
- **Totem de guerre** : sa marque augmente les dégâts des alliés de 20 % au lieu de 55 %. Ses propres dégâts ne changent pas.
- **Ne changent pas** : les prix, les portées, les cadences, les talents, les missions, les autres unités et l'Alliance.
- La carte du Lance-épieu ne dit plus qu'il est « efficace de près ».

La progression est conservée, et les anciens rapports de partie se rejouent avec les valeurs de leur époque.

Décisions du porteur du 1er janvier 2027 (« Oui, règle-les », « Oui, applique », publication « Oui, publie »). Ce sont des réglages de prototype à confirmer en jeu. Fiche : `design/Boutique_Fureur_apres_v0353.md`.

## Contrôles

- **Écarts mesurés sur des tirages neufs** : toutes les missions où chaque unité est disponible en Normal, une sur six en Héroïque, une sur cinq à six défenseurs.
- **Exactitude** : 520 parties de l'étude rejouées avec les valeurs du jeu, toutes identiques (40 par unité, 80 sans unité de boutique).
- **Défauts volontaires** : 22 sur 22 détectés, témoins sans défaut conformes.
- **Régression complète** : 219 suites sur 219, 2 277 349 contrôles Godot, 22 tests Python.
- **Régression visuelle** : 281 écrans comparés, aucun écart ; les 27 que ce réglage change avaient été renouvelés avant, après examen de ceux qui dépassaient le seuil de comparaison.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 300 sources conformes au projet. Face à la v0.355, 7 captures sur 1 049 changent : trois écrans de la boutique, et quatre pour une image d'animation.
- **Regardé dans le jeu** : fenêtre de comparaison des onze unités, cinq de leurs cartes de boutique, Totem de guerre et Lance-épieu en combat.

## Limites

- Ce sont des parties simulées. Aucune partie humaine n'a servi à régler ces valeurs.
- **Dans « Comparer les chiffres », ces unités paraissent plus faibles que le Lanceur de haches gratuit.** Leur intérêt est d'ajouter une troisième unité à l'arbre de la Fureur, car chaque type est limité à deux exemplaires. La boutique ne l'explique pas encore.
- **Traqueur** : faible dans les 50 premières missions (−24 points aux missions 1 à 25), un peu fort à partir de la 76 (+9).
- **Totem à six défenseurs** : trop faible (−19 points).
- Les unités de boutique de la Démolition et de la Voie des maléfices ne sont pas mesurées.
