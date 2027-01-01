# Rééquilibrage de la boutique (v0.276)

**Statut.** Décision du porteur du 30 novembre 2026 : « Option 2 » de `Mesure_boutique_v0275.md` (O-031). La décision porte sur le périmètre (Pyromancien et unités trop faibles, dégâts seulement, cible entre −10 et 0). **Les valeurs sont des réglages de prototype à confirmer en jeu.** Sentinelle, Mage de la foudre, Éclaireur et Marchand ont été repris en v0.277 (« Oui, seconde passe ») : `Reequilibrage_boutique_v0277.md`. L'Ancien des tribus et le Pillard gobelin sont baissés en v0.356, avec neuf autres unités de la Fureur : `Boutique_Fureur_apres_v0353.md`.

## Ce qui change

- **Pyromancien humain** : impact de 17 à 9, brûlure de 22 à 8 par échéance (deux échéances). La brûlure reste l'essentiel de ses dégâts (16 sur 25 au niveau 1).
- **Treize unités relevées**, neuf pour l'Alliance et quatre pour la Horde : les onze désignées par la mesure, plus l'Alchimiste et le Vétéran royal, confirmés trop faibles sur dix missions chacun (−55,3 [−61,9 ; −48,7] et −24,9 [−27,4 ; −22,2]).
- **Seuls les dégâts propres changent** (impact, éclats, brûlure), avec les spécialisations de niveau 4 dans les mêmes proportions. Aucune règle, aura, marque, portée, cadence, ni aucun prix ne change.
- Sept textes de carte devenus faux sont corrigés : Mage de givre (« ne vise qu'un ennemi à la fois » au lieu de « ses dégâts sont très faibles »), Éclaireur (« il blesse peu »), Prêtre guerrier et Ancien des tribus (« perd sa valeur sans voisins »), Marchand et Pillard (« frappe peu »), Alchimiste (« tire lentement »).
- Les rapports d'avant la v0.276 se rejouent avec les anciens dégâts (`rules_v276`, `Shop.VALUES_V275`).

## Méthode, fixée avant les mesures

- Même protocole que la mesure : Normal, première carte de bonus, talents réels de la mission, les dix compositions de trois unités contenant l'unité, trois arbres, 30 tirages. **Écart** = marge (PV restants de la meilleure composition) avec l'unité, moins la marge sans boutique, sur les mêmes missions et les mêmes tirages.
- **Calibrage** : un multiplicateur des dégâts par unité, sur six de ses missions, tirages 1 à 30, cible entre −10 et 0, cinq essais au plus, multiplicateur borné à 4. Les treize unités sont arrivées dans la cible en trois essais au plus ; aucune n'a atteint la borne.
- **Arrondi** au dixième au-dessous de 10, au demi-point à partir de 10.
- **Contrôle sur tirages neufs** (31 à 60), avec le vrai code de la v0.276 : toutes les missions mesurées de l'unité à trois défenseurs, puis les missions 55, 115, 175 et 195 à six. Aucun nouveau réglage après le contrôle : une unité hors niveau (tout l'intervalle au-delà de ±15) est signalée.

## Résultats

### Alliance

| Unité | Dégâts avant | Dégâts v0.276 | Écart avant | Écart contrôlé à trois | À six, avant | À six, contrôlé | Lecture |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Sentinelle elfe | 6,5 | 11 | −48,3 | **+8,6** [+4,9 ; +12,5] | −34,1 | +10,4 [+5,4 ; +15,8] | au-dessus de la cible |
| Bombardier nain | 26 impact, 18 éclats | 37 impact, 25,5 éclats | −33,4 | **−8,9** [−12,7 ; −4,8] | −24,3 | −9,4 [−12,6 ; −5,8] | dans la cible |
| Pyromancien humain | 17 impact, 22 brûlure | 9 impact, 8 brûlure | +32,9 | **−6,0** [−10,5 ; −1,0] | +24,3 | −13,5 [−17,4 ; −9,6] | dans la cible |
| Mage de la foudre humain | 13 impact, 7 éclats | 16 impact, 8,7 éclats | −34,9 | **−13,4** [−17,1 ; −9,3] | −24,8 | −16,4 [−20,5 ; −12,5] | au-dessous de la cible |
| Mage de givre | 12 | 19,5 | −48,6 | **−2,1** [−5,3 ; +1,5] | −30,8 | −20,8 [−25,2 ; −16,5] | dans la cible ; à six : trop faible |
| Éclaireur-observateur | 3 | 7,8 | −33,9 | **+8,6** [+4,9 ; +12,4] | −39,5 | +20,9 [+13,5 ; +28,8] | au-dessus de la cible ; à six : nettement au-dessus |
| Prêtre guerrier | 9 | 26 | −53,8 | **−2,4** [−4,9 ; +0,3] | −35,9 | −15,2 [−19,9 ; −10,6] | dans la cible |
| Marchand mercenaire | 8 | 11,5 | −46,0 | **+6,4** [+0,9 ; +12,6] | −50,3 | +0,1 [−5,0 ; +5,9] | au-dessus de la cible |
| Alchimiste | 6 | 17,5 | −55,3 | **−0,9** [−4,1 ; +2,8] | −29,4 | +6,1 [+0,3 ; +12,3] | dans la cible |
| Vétéran royal | 12 | 13,5 | −24,9 | **−8,3** [−11,8 ; −4,7] | −38,1 | −22,5 [−28,8 ; −16,1] | dans la cible ; à six : trop faible |

### Horde

| Unité | Dégâts avant | Dégâts v0.276 | Écart avant | Écart contrôlé à trois | À six, avant | À six, contrôlé | Lecture |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Veilleur des cendres | 6 | 7,9 | −27,8 | **−8,8** [−12,4 ; −5,3] | −20,1 | +4,2 [−1,2 ; +8,8] | dans la cible |
| Brûleur de cendres | 5 impact, 7,2 brûlure | 7,6 impact, 11 brûlure | −27,4 | **−7,8** [−10,8 ; −5,0] | −44,3 | −24,9 [−31,2 ; −18,7] | dans la cible ; à six : trop faible |
| Ancien des tribus | 9 | 16 | −26,4 | **−0,1** [−3,4 ; +3,1] | −35,0 | −8,9 [−14,9 ; −2,9] | dans la cible |
| Pillard gobelin | 7 | 10,5 | −30,4 | **−5,2** [−10,2 ; −0,8] | −36,8 | +7,6 [+3,3 ; +12,2] | dans la cible |

« Écart avant » : v0.275, tirages 1 à 30. « Contrôlé » : v0.276, tirages 31 à 60 (intervalle à 95 %).

## Lecture

Deux lectures distinctes : la **cible annoncée au porteur** (écart entre −10 et 0) et la **règle de signalement** fixée avant les mesures (« hors niveau » si tout l'intervalle à 95 % est au-delà de ±15).

- **À trois défenseurs, aucune unité n'est hors niveau**, mais **la cible annoncée n'est pas tenue pour quatre unités sur quatorze**. Trois dépassent l'armée de base : Sentinelle (+8,6 [+4,9 ; +12,5]), Éclaireur (+8,6 [+4,9 ; +12,4]) et Marchand (+6,4 [+0,9 ; +12,6]). Une reste au-dessous : Mage de la foudre (−13,4 [−17,1 ; −9,3]). Les dix autres, Pyromancien compris, sont entre −10 et 0.
- **À six défenseurs, trois unités sont hors niveau, trop faibles** : Brûleur (−24,9), Vétéran royal (−22,5, une seule mission) et Mage de givre (−20,8). Elles l'étaient davantage avant (−44,3, −38,1 et −30,8). L'**Éclaireur** y est nettement au-dessus (+20,9 [+13,5 ; +28,8], deux missions) : la règle ne le classe pas hors niveau parce que son intervalle descend sous +15, mais c'est l'unité qui risque le plus d'être trop forte.
- **Le Pyromancien n'écrase plus la boutique** : de +32,9 à −6,0 à trois défenseurs, de +24,3 à −13,5 à six ; 5 % de parties parfaites au lieu de 95 %.
- **Pourquoi le contrôle s'écarte du calibrage** : surtout à cause des missions, pas des tirages. Sur les six missions du calibrage, les valeurs contrôlées restent à six points au plus de celles du calibrage, sauf pour le Marchand. Sur les missions non vues, l'écart est de +12,6 pour la Sentinelle, +26,5 pour l'Éclaireur (deux missions : +28 et +25), −19,1 pour le Mage de la foudre, −15,9 pour le Vétéran, −11,9 pour le Mage de givre et −11,1 pour le Bombardier, notamment. Six missions ne suffisaient donc pas pour ces unités.
- **Marchand** : seule unité dont les mêmes missions changent franchement (−7,9 au calibrage, +6,4 au contrôle). L'arrondi (8 × 1,4072 = 11,26, livré à 11,5) a pu jouer : l'essai à 1,5121 donnait déjà +3,6. Ce n'est pas démontré.
- **L'écart dépend beaucoup de la carte** : pour la Sentinelle, de −43 (mission 55) à +47 (mission 155). La moyenne décrit mal une mission donnée.
- **Rien n'a été retouché après le contrôle**, conformément à la règle écrite. Une seconde passe, calibrée sur toutes les missions de chaque unité, relève d'une décision du porteur.
- **À regarder en premier en jeu** : l'Éclaireur à six défenseurs, la Sentinelle, et le Prêtre guerrier, dont les 26 dégâts toutes les 2 s (13 par seconde) dépassent ceux du Mage humain sur une cible isolée (10,8 par seconde), en plus de son aura.

## Contrôles

- Régression complète : 163 suites sur 163, 275 090 contrôles Godot, 17 tests Python. Nouveau test `test_shop_values_v276.gd` (1 419 contrôles).
- **Hors de ces quatorze unités, rien ne change** : 94 parties complètes identiques à la v0.275 (28 missions, plus la boutique : toutes les unités avec les anciens dégâts, les unités inchangées avec les nouvelles règles).
- Rapports : ceux d'avant la v0.276 se rejouent à l'identique avec les anciens dégâts, ceux de la v0.276 avec les nouveaux, pour chacune des quatorze unités.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 183 captures, 154 identiques ; 29 écarts attendus (chiffres de dégâts du panneau, un ennemi éliminé un peu plus tôt ou plus tard), regardés sur échantillon, références renouvelées puis recontrôlées 29 sur 29. Dix pages de boutique regardées : textes et chiffres tiennent dans les cartes.
- Défauts préexistants vus, non touchés : la brûlure n'est affichée nulle part dans l'écran de boutique (elle l'est dans le panneau de mission) ; le libellé « Page 2 / 10 · 20 unités » tient sur deux lignes au ras du bas de l'écran.
- Aucun essai en jeu par le porteur à ce stade.

## Limites

- Joueur simulé : achats et améliorations fixes, première carte de bonus. Un joueur place mieux les unités de soutien (marque, aura, ralentissement).
- Normal seulement, une mission par chapitre (dix missions de fin de campagne pour l'Alchimiste et le Vétéran). L'Héroïque n'est pas mesuré avec la boutique.
- L'écart est une moyenne sur les missions : une unité au niveau en moyenne peut rester forte ou faible sur une carte donnée.
- La difficulté réglée des missions ne bouge pas : elle l'est sur l'armée sans boutique. Un joueur qui s'appuyait sur le Pyromancien trouvera ses missions plus difficiles.
- Le Lance-épieu et le Traqueur de la Horde (au-dessus à six défenseurs) ne sont pas touchés : l'option 3 n'a pas été retenue.
- Aucun avis du porteur en jeu à ce stade.

Scripts et données : `design/essais/equilibre_bonus/v276/` (`calibrage_faibles.py`, `analyse_controle.py`, `valeurs_v276.json`, `controle_v276.json`, journaux).
