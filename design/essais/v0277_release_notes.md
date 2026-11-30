# Prototype v0.277 — Boutique, seconde passe

## Ce qui change

- **Quatre unités de l'Alliance** changent de dégâts : Sentinelle, Éclaireur et Marchand baissent, le Mage de la foudre monte. Rien d'autre ne change.
- Les rapports de la v0.276 et d'avant gardent leur résultat.

## Valeurs (réglages de prototype à confirmer)

L'écart est la différence de PV de forteresse restants (en points) avec l'armée sans boutique : contrôle de la v0.276 → contrôle de la v0.277, sur 30 tirages neufs chacun. La cible est entre −10 et 0 à trois défenseurs. Mage de la foudre : impact / éclats.

| Unité | v0.276 | v0.277 | Écart à trois | Écart à six |
| --- | --- | --- | --- | --- |
| Sentinelle elfe | 11 | 10 | +8,6 → −8,8 | +10,4 → −4,3 |
| Mage de la foudre humain | 16 / 8,7 | 17 / 9,2 | −13,4 → −8,9 | −16,4 → −14,9 |
| Éclaireur-observateur | 7,8 | 6,2 | +8,6 → −8,1 | +20,9 → −4,1 |
| Marchand mercenaire | 11,5 | 11 | +6,4 → −7,7 | +0,1 → −17,1 |

## Ce que donne le contrôle

- **À trois défenseurs, les quatre unités sont dans la cible** (entre −10 et 0) sur 30 tirages neufs : de −7,7 à −8,9. Aucune ne dépasse plus l'armée de base.
- **À six défenseurs**, la Sentinelle (−4,3) et l'Éclaireur (−4,1) sont revenus dans la cible. Le Mage de la foudre (−14,9, trois missions) et le Marchand (−17,1, deux missions) restent faibles ; le Marchand a reculé (+0,1 en v0.276).
- Le Brûleur, le Vétéran royal et le Mage de givre, non touchés, restent faibles à six.
- L'écart varie beaucoup d'une carte à l'autre : il décrit une moyenne, pas une mission.

Fiche : `design/Reequilibrage_boutique_v0277.md`.

## Contrôles

- Régression complète : 164 suites sur 164, 275 956 contrôles Godot, 17 tests Python. Nouveau test `test_shop_values_v277.gd` (864 contrôles).
- **Hors de ces quatre unités, rien ne change** : 104 parties complètes identiques à la v0.276 (28 missions ; boutique : les quatre unités avec les dégâts de la v0.276, toutes les autres avec les anciennes et les nouvelles règles).
- Rapports : ceux de la v0.275, de la v0.276 et de la v0.277 se rejouent chacun avec leurs dégâts, et pas avec ceux des deux autres, pour chacune des quatre unités.
- Le vrai code de la v0.277 redonne les résultats du réglage sur quatre parties relues (une par unité).
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 163 captures, 154 identiques ; 9 écarts attendus (chiffres de dégâts du panneau), cinq regardés, références renouvelées puis recontrôlées 9 sur 9.
- Aucun essai en jeu par le porteur à ce stade.
