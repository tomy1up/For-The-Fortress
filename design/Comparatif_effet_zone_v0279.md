# Effet de zone de l'unité de base dans le comparatif (v0.279)

**Statut.** Décision du porteur du 30 novembre 2026 : « Oui, montre-le ». **Les formulations sont un habillage de prototype à confirmer.**

## Ce qui change

- **Dix-huit comparatifs** (4 de l'Alliance, 14 de la Horde) montrent désormais l'explosion ou le rebond de l'unité de base, que la boutique cachait quand l'unité comparée n'en avait pas : trois lignes de plus.
- « Aucun » et « — » en face d'une unité sans effet de zone.
- **Alchimiste et Gobelin des braises** : leur explosion n'a lieu qu'à la mort de la cible et touche tous les ennemis du rayon. Écrire « Aucun » aurait été faux : le comparatif indique « 80 (à la mort de la cible) » et « Tous dans le rayon ».
- Les vingt-deux autres comparatifs ne changent pas.

| Unité de base | Lignes montrées | Unités de boutique concernées (colonne de droite) |
| --- | --- | --- |
| Mage humain | 10,8 sur chaque voisin, 2 maximum, rayon 1 | Pyromancien, Mage de givre, Prêtre guerrier : « Aucun » ; Alchimiste : « 80 (à la mort de la cible) », « Tous dans le rayon », 1,4 |
| Lanceur de haches troll | rebond 8, 1 maximum, distance 1 | Veilleur, Lanceur de javeline, Lance-éclats, Lance-épieu, Lanceur double, Lanceur de masse, Sarbacane, Totem, Ancien, Pillard, Baliste de guerre, Chef de guerre vétéran : « Aucun » |
| Sapeur gobelin | 9,6 sur chaque voisin, 3 maximum, rayon 1 | Poseur de mines : « Aucun » ; Gobelin des braises : « 80 (à la mort de la cible) », « Tous dans le rayon », 1,4 |

- Le tableau compte huit lignes au plus (Pyromancien : quatre communes, trois d'effet de zone, une de brûlure).
- **Aucune règle, aucune valeur ne change** : les rapports gardent leur résultat.

## Contrôles

- Régression complète : 166 suites sur 166, 278 051 contrôles Godot, 17 tests Python. Nouveau test `test_shop_area_v279.gd` (1 020 contrôles) : les quarante comparatifs, dans les deux factions (nombre de lignes, valeurs du combat, aucun débordement, note et bouton sous la dernière ligne).
- Aucun fichier de règles n'est modifié : seul `shop_screen.gd` change dans les scripts.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Les quatre comparatifs que la vérification relit sont inchangés.
- Comparaison visuelle sur le jeu exporté : 159 captures, toutes identiques aux références.
- Les dix-huit comparatifs concernés ont été regardés, plus le Bombardier comme témoin.
- Aucun avis du porteur en jeu à ce stade.

## Limites

- Valeurs du niveau 1, sans talents, bonus, synergies ni amélioration héroïque.
- Les effets de soutien (marque, aura, ralentissement, butin) et les multiplicateurs de cible restent décrits par le texte de la carte, pas par le tableau.
