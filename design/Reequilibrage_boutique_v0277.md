# Seconde passe de la boutique (v0.277)

**Statut.** Décision du porteur du 30 novembre 2026 : « Oui, seconde passe », en réponse au contrôle de la v0.276 (`Reequilibrage_boutique_v0276.md`, O-031). La décision porte sur quatre unités de l'Alliance et sur la méthode. **Les valeurs sont des réglages de prototype à confirmer en jeu.**

## Ce qui change

- **Sentinelle elfe, Mage de la foudre humain, Éclaireur-observateur, Marchand mercenaire** : dégâts propres seulement (et leurs spécialisations, dans les mêmes proportions). Règles, marque, butin, portées, cadences et prix ne changent pas.
- **Aucune autre unité ne change.** Le Brûleur, le Vétéran royal et le Mage de givre, faibles à six défenseurs, ne sont pas touchés.
- Les rapports de la v0.276 se rejouent avec ses dégâts (`rules_v277`, `Shop.VALUES_V276`) ; ceux d'avant, avec les leurs (`rules_v276`).

## Méthode, fixée avant les mesures

- **Toutes les missions mesurées** de chaque unité servent au réglage (six en v0.276) : 19 pour la Sentinelle, 13 pour le Mage de la foudre, 8 pour l'Éclaireur, 6 pour le Marchand.
- **Les essais portent sur des valeurs livrables** (déjà arrondies). Cible entre −10 et 0, en visant −5. Réglage sur les tirages 31 à 60, puis vérification sur les tirages 1 à 30.
- **Contrôle sur 30 tirages neufs** (61 à 90), vrai code de la v0.277, à trois défenseurs puis à six. Aucun réglage ensuite.
- Lecture : « dans la cible » si l'écart moyen à trois est entre −10 et 0 ; « hors niveau » si tout l'intervalle à 95 % est au-delà de ±15.

Le Marchand a été ajusté une fois à la vérification : 10,5 donnait −9,5 sur 60 tirages, 11 donne −6,7.

- Sentinelle elfe : 10, écart −6,7 [−8,6 ; −4,7] sur 60 tirages.
- Mage de la foudre humain : 17 / 9,2, écart −6,3 [−8,7 ; −3,7] sur 60 tirages.
- Éclaireur-observateur : 6,2, écart −5,8 [−8,0 ; −3,6] sur 60 tirages.
- Marchand mercenaire : 11, écart −6,7 [−10,5 ; −2,8] sur 60 tirages.

## Résultats

Écart avec l'armée sans boutique, en points de PV restants. v0.276 : tirages 31 à 60. v0.277 : tirages 61 à 90, intervalle à 95 %.

| Unité | v0.275 | v0.276 | v0.277 | À trois, v0.276 | À trois, v0.277 (contrôle) | À six, v0.276 | À six, v0.277 (contrôle) | Lecture |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Sentinelle elfe | 6,5 | 11 | 10 | +8,6 | **−8,8 [−10,8 ; −6,5]** | +10,4 | −4,3 [−6,7 ; −1,9] | dans la cible |
| Mage de la foudre humain | 13 / 7 | 16 / 8,7 | 17 / 9,2 | −13,4 | **−8,9 [−12,9 ; −4,6]** | −16,4 | −14,9 [−20,6 ; −10,0] | dans la cible |
| Éclaireur-observateur | 3 | 7,8 | 6,2 | +8,6 | **−8,1 [−11,3 ; −4,8]** | +20,9 | −4,1 [−8,8 ; +0,1] | dans la cible |
| Marchand mercenaire | 8 | 11,5 | 11 | +6,4 | **−7,7 [−12,1 ; −2,6]** | +0,1 | −17,1 [−21,1 ; −12,3] | dans la cible |

| Unité | Écart par mission (à trois, contrôle) | À six |
| --- | --- | --- |
| Sentinelle elfe | 15 : +14, 25 : +11, 35 : −12, 45 : +13, 55 : −54, 65 : −46, 75 : −8, 85 : −60, 95 : +21, 105 : −35, 115 : +12, 125 : −19, 135 : −32, 145 : −6, 155 : +38, 165 : −10, 175 : +34, 185 : +2, 195 : −29 | 55 : −47, 115 : +15, 175 : +27, 195 : −12 |
| Mage de la foudre humain | 75 : +12, 85 : −46, 95 : +16, 105 : −39, 115 : −37, 125 : +4, 135 : +4, 145 : −19, 155 : +4, 165 : +26, 175 : +5, 185 : −38, 195 : −6 | 115 : −24, 175 : −12, 195 : −9 |
| Éclaireur-observateur | 125 : −38, 135 : −24, 145 : +26, 155 : −23, 165 : −18, 175 : +5, 185 : +0, 195 : +7 | 175 : −16, 195 : +8 |
| Marchand mercenaire | 145 : +8, 155 : +0, 165 : −12, 175 : −1, 185 : +12, 195 : −54 | 175 : −15, 195 : −19 |

## Lecture

- **À trois défenseurs, les quatre unités sont dans la cible** sur des tirages neufs : Sentinelle −8,8 [−10,8 ; −6,5], Éclaireur −8,1 [−11,3 ; −4,8], Marchand −7,7 [−12,1 ; −2,6], Mage de la foudre −8,9 [−12,9 ; −4,6]. Aucune ne dépasse plus l'armée de base. Elles sont dans le bas de la cible : le réglage visait −5 et donnait −5,8 à −6,7 ; le contrôle est de un à trois points plus bas, ce qui reste dans l'incertitude des tirages. D'après les intervalles, chacune peut être en réalité un peu au-dessous de −10.
- **À six défenseurs** : la Sentinelle (−4,3, au lieu de +10,4) et l'Éclaireur (−4,1, au lieu de +20,9) sont revenus dans la cible. L'Éclaireur n'est plus le risque signalé en v0.276.
- **Le Mage de la foudre (−14,9) et le Marchand (−17,1) restent faibles à six**, sur trois et deux missions. Le **Marchand a reculé** : il était à +0,1 en v0.276. Aucun des deux n'est hors niveau au sens de la règle (intervalles [−20,6 ; −10,0] et [−21,1 ; −12,3]).
- **Le Brûleur (−24,9), le Vétéran royal (−22,5, une mission) et le Mage de givre (−20,8)**, non touchés, gardent les écarts à six de la v0.276.
- **L'écart dépend toujours beaucoup de la carte** : la Sentinelle va de −60 (mission 85) à +38 (mission 155), le Mage de la foudre de −46 (85) à +26 (165), l'Éclaireur de −38 (125) à +26 (145), le Marchand de −54 (195) à +12 (185). La moyenne ne dit pas ce que vaut une unité sur une carte donnée.
- **Rien n'a été retouché après le contrôle**, conformément à la règle écrite.
- **À regarder en premier en jeu** : le Marchand à six défenseurs, et le Prêtre guerrier (inchangé depuis la v0.276), qui frappe à 13 par seconde une cible isolée, plus que le Mage humain (10,8), en plus de son aura.

## Contrôles

- Régression complète : 164 suites sur 164, 275 956 contrôles Godot, 17 tests Python. Nouveau test `test_shop_values_v277.gd` (864 contrôles).
- **Hors de ces quatre unités, rien ne change** : 104 parties complètes identiques à la v0.276 (28 missions ; boutique : les quatre unités avec les dégâts de la v0.276, toutes les autres avec les anciennes et les nouvelles règles).
- Rapports : ceux de la v0.275, de la v0.276 et de la v0.277 se rejouent chacun avec leurs dégâts, et pas avec ceux des deux autres, pour chacune des quatre unités.
- Le vrai code de la v0.277 redonne les résultats du réglage sur quatre parties relues (une par unité).
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 163 captures, 154 identiques ; 9 écarts attendus (chiffres de dégâts du panneau), cinq regardés, références renouvelées puis recontrôlées 9 sur 9.
- Aucun essai en jeu par le porteur à ce stade.

## Limites

- Joueur simulé : achats et améliorations fixes, première carte de bonus. Un joueur place mieux les unités de soutien.
- Normal seulement, une mission par chapitre. L'Héroïque n'est pas mesuré avec la boutique.
- L'écart est une moyenne : il varie beaucoup d'une carte à l'autre (tableau par mission).
- À six défenseurs, seulement quatre missions (deux pour l'Éclaireur et le Marchand, trois pour le Mage de la foudre).
- Aucun avis du porteur en jeu à ce stade.

Scripts et données : `design/essais/equilibre_bonus/v277/` (`seconde_passe.py`, `analyse_seconde_passe.py`, `controle_v277.json`, journaux).
