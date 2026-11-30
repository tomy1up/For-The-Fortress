# Mesure de toute la boutique (v0.275)

**Statut.** Mesure demandée par le porteur le 30 novembre 2026 (« Oui, mesure », O-031). **Option 2 retenue par le porteur le même jour** (« Option 2 »), appliquée en v0.276 : `Reequilibrage_boutique_v0276.md`.

## Méthode, fixée avant les mesures

- Normal, première carte de bonus proposée (référence de MAJ-79), talents réels de la mission, règles v0.275, 30 tirages (graines 1 à 30), une mission par chapitre (5, 15, …, 195), les deux factions.
- Pour chaque unité déjà débloquée : les 10 compositions de trois unités qui en contiennent au moins une, avec les trois arbres de talents. **Marge** = PV de forteresse restants de la meilleure composition (0 si aucune ne gagne).
- **Écart** = marge avec l'unité − marge sans boutique, sur les mêmes missions et les mêmes tirages. Intervalle à 95 % par rééchantillonnage des 30 tirages.
- **Trop forte** : tout l'intervalle au-dessus de +15 points. **Trop faible** : tout l'intervalle au-dessous de −15. Sinon **au niveau**. Une unité n'est jugée que si au moins cinq de ses missions sont mesurées ; les autres lignes sont marquées « indicatif ».
- **Contrôle à six défenseurs** (missions 55, 115, 175 et 195) : il dit si le classement tient, il ne change pas les verdicts.
- Ordre de grandeur : dans le recalage de la v0.273 (Horde, Héroïque, 35 missions), 1 % de PV ennemis valait 2,9 points de marge. Un écart de 15 points correspond donc à peu près à 5 % de puissance, un écart de 35 points à 12 %.

## Résultats

Armée sans boutique : 67,1 % de PV restants pour l'Alliance, 66,7 % pour la Horde (à six défenseurs : 74,0 % et 67,3 %).

### Alliance : 1 trop forte, 9 au niveau, 7 trop faibles (17 unités jugées)

| Unité | PO | Débloquée à | Marge avec | Sans | Écart à trois défenseurs | Écart à six | Lecture |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Pyromancien humain | 600 | 60 missions | 99,6 % | 66,7 % | **+32,9** [+25,9 ; +39,9] | +24,3 [+17,6 ; +31,4] | trop forte |
| Piquier humain | 540 | 50 missions | 76,0 % | 66,3 % | **+9,7** [+6,9 ; +12,6] | +12,2 [+8,5 ; +16,4] | au niveau |
| Piégeur nain | 1140 | 150 missions | 75,0 % | 67,2 % | **+7,8** [+5,6 ; +10,0] | +6,4 [+3,7 ; +9,2] | au niveau |
| Fronde elfe | 840 | 100 missions | 73,0 % | 68,0 % | **+5,0** [+2,3 ; +8,1] | +9,4 [+6,4 ; +12,6] | au niveau |
| Archer double | 720 | 80 missions | 69,1 % | 67,9 % | **+1,3** [−0,8 ; +3,2] | −1,4 [−4,4 ; +1,3] | au niveau |
| Arbalète lourde | 780 | 90 missions | 62,8 % | 68,4 % | **−5,6** [−7,6 ; −3,5] | −10,5 [−14,5 ; −6,9] | au niveau |
| Tireur d’élite elfe | 360 | 20 missions | 60,3 % | 66,5 % | **−6,2** [−8,4 ; −4,0] | −8,6 [−11,5 ; −5,8] | au niveau |
| Rôdeur elfe | 180 | 0 missions | 57,4 % | 67,1 % | **−9,7** [−11,7 ; −7,7] | −5,2 [−7,5 ; −2,8] | au niveau |
| Mousquetaire nain | 240 | 0 missions | 55,8 % | 67,1 % | **−11,3** [−13,3 ; −9,3] | −11,3 [−13,7 ; −9,0] | au niveau |
| Balliste royale | 1200 | 160 missions | 55,1 % | 69,3 % | **−14,2** [−17,3 ; −10,9] | −17,4 [−22,3 ; −12,6] | (indicatif) au niveau |
| Arquebusière naine | 420 | 30 missions | 49,7 % | 65,9 % | **−16,2** [−18,2 ; −14,2] | −11,0 [−13,8 ; −8,4] | au niveau |
| Vétéran royal | 1300 | 180 missions | 40,6 % | 68,7 % | **−28,2** [−33,3 ; −23,0] | −38,1 [−45,8 ; −30,3] | (indicatif) trop faible |
| Bombardier nain | 480 | 40 missions | 32,8 % | 66,2 % | **−33,4** [−36,8 ; −29,9] | −24,3 [−29,2 ; −19,7] | trop faible |
| Éclaireur-observateur | 960 | 120 missions | 34,1 % | 68,0 % | **−33,9** [−38,0 ; −29,5] | −39,5 [−45,2 ; −33,9] | trop faible |
| Mage de la foudre humain | 660 | 70 missions | 32,3 % | 67,2 % | **−34,9** [−38,2 ; −31,6] | −24,8 [−29,9 ; −19,9] | trop faible |
| Marchand mercenaire | 1080 | 140 missions | 21,6 % | 67,6 % | **−46,0** [−50,4 ; −41,6] | −50,3 [−56,1 ; −44,8] | trop faible |
| Sentinelle elfe | 300 | 10 missions | 18,2 % | 66,6 % | **−48,3** [−53,0 ; −43,9] | −34,1 [−37,3 ; −30,8] | trop faible |
| Mage de givre | 900 | 110 missions | 20,1 % | 68,7 % | **−48,6** [−53,1 ; −44,0] | −30,8 [−36,6 ; −25,5] | trop faible |
| Prêtre guerrier | 1020 | 130 missions | 12,8 % | 66,6 % | **−53,8** [−59,1 ; −48,7] | −35,9 [−42,3 ; −29,7] | trop faible |
| Alchimiste | 1250 | 170 missions | 7,0 % | 68,4 % | **−61,4** [−67,6 ; −55,0] | −29,4 [−35,9 ; −23,2] | (indicatif) trop faible |

### Horde : aucune trop forte, 13 au niveau, 4 trop faibles (17 unités jugées)

| Unité | PO | Débloquée à | Marge avec | Sans | Écart à trois défenseurs | Écart à six | Lecture |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Traqueur troll | 180 | 0 missions | 84,2 % | 66,7 % | **+17,5** [+13,6 ; +21,5] | +23,4 [+18,6 ; +28,4] | au niveau |
| Lance-épieu orc | 540 | 50 missions | 85,2 % | 68,0 % | **+17,2** [+13,2 ; +21,6] | +28,4 [+22,7 ; +33,9] | au niveau |
| Poseur de mines | 1140 | 150 missions | 86,9 % | 71,6 % | **+15,3** [+11,5 ; +19,2] | +14,3 [+9,8 ; +19,0] | au niveau |
| Sarbacane gobeline | 840 | 100 missions | 79,3 % | 66,9 % | **+12,4** [+9,5 ; +15,5] | +19,2 [+14,2 ; +24,1] | au niveau |
| Lanceur double troll | 720 | 80 missions | 80,3 % | 69,1 % | **+11,3** [+9,0 ; +13,5] | +13,0 [+9,7 ; +16,5] | au niveau |
| Grenadier gobelin | 240 | 0 missions | 74,8 % | 66,7 % | **+8,1** [+5,8 ; +10,5] | +12,0 [+8,5 ; +15,5] | au niveau |
| Chaman des marais | 900 | 110 missions | 74,4 % | 67,0 % | **+7,3** [+4,4 ; +10,3] | +0,2 [−3,2 ; +3,3] | au niveau |
| Catapulte gobeline | 480 | 40 missions | 71,5 % | 67,3 % | **+4,1** [+1,9 ; +6,7] | −9,9 [−13,8 ; −6,1] | au niveau |
| Lanceur de javeline troll | 360 | 20 missions | 70,3 % | 66,4 % | **+4,0** [+2,0 ; +6,0] | −1,3 [−4,8 ; +2,2] | au niveau |
| Hache en chaîne | 660 | 70 missions | 71,9 % | 68,7 % | **+3,2** [+2,0 ; +4,5] | −0,7 [−4,1 ; +2,8] | au niveau |
| Lance-éclats gobelin | 420 | 30 missions | 69,1 % | 66,8 % | **+2,2** [+0,4 ; +4,2] | +6,1 [+2,6 ; +9,9] | au niveau |
| Gobelin des braises | 1250 | 170 missions | 69,2 % | 67,5 % | **+1,7** [−1,3 ; +4,7] | −1,0 [−4,7 ; +2,3] | (indicatif) au niveau |
| Chef de guerre vétéran | 1300 | 180 missions | 63,8 % | 65,5 % | **−1,7** [−6,4 ; +3,3] | −10,2 [−18,5 ; −2,1] | (indicatif) au niveau |
| Lanceur de masse orc | 780 | 90 missions | 63,8 % | 68,5 % | **−4,7** [−6,7 ; −2,7] | −20,2 [−25,1 ; −15,4] | au niveau |
| Totem de guerre | 960 | 120 missions | 61,9 % | 67,0 % | **−5,1** [−8,9 ; −1,4] | +0,3 [−5,1 ; +4,8] | au niveau |
| Baliste de guerre | 1200 | 160 missions | 60,7 % | 70,2 % | **−9,5** [−13,5 ; −5,8] | −13,9 [−19,2 ; −9,1] | (indicatif) au niveau |
| Ancien des tribus | 1020 | 130 missions | 42,4 % | 68,8 % | **−26,4** [−29,8 ; −22,9] | −35,0 [−41,4 ; −28,8] | trop faible |
| Brûleur de cendres | 600 | 60 missions | 41,2 % | 68,5 % | **−27,4** [−31,4 ; −23,1] | −44,3 [−50,5 ; −37,9] | trop faible |
| Veilleur des cendres | 300 | 10 missions | 38,6 % | 66,5 % | **−27,8** [−31,2 ; −24,1] | −20,1 [−26,0 ; −14,0] | trop faible |
| Pillard gobelin | 1080 | 140 missions | 38,9 % | 69,3 % | **−30,4** [−35,9 ; −25,5] | −36,8 [−43,1 ; −30,8] | trop faible |

## Lecture

- **Le Pyromancien écrase la boutique de l'Alliance** : 95 % des parties finissent sans un PV perdu et aucun tirage n'est sans gagnant.
- **La boutique de l'Alliance affaiblit, celle de la Horde complète** : écart moyen des unités jugées de −17,1 points pour l'Alliance et de −1,1 pour la Horde. À rôle égal, l'unité de la Horde fait mieux que celle de l'Alliance dans 17 paires sur 18 ; les plus grands écarts : Alchimiste et Gobelin des braises (63 points, indicatif), Mage de givre et Chaman des marais (56), Mage de la foudre et Hache en chaîne (38), Bombardier et Catapulte (38). La seule paire inverse est Pyromancien et Brûleur (60).
- **Le prix n'annonce pas la force** : corrélation prix-écart de −0,17 (Alliance) et −0,21 (Horde), sur 17 unités chacune.
- **Le contrôle à six confirme le classement** : corrélation de rang de 0,88 (Alliance) et 0,96 (Horde). Les unités de soutien de l'Alliance souffrent moins à six (Prêtre guerrier −63 à trois, −36 à six sur les mêmes missions ; Mage de givre −57, −31 ; Alchimiste −57, −29), mais restent loin du niveau. Le Marchand, l'Éclaireur, l'Ancien des tribus et le Pillard restent entre −35 et −50.
- **Cas limites** : le Traqueur (+17,5), le Lance-épieu (+17,2) et le Poseur de mines (+15,3) touchent le seuil haut ; à six défenseurs, le Lance-épieu (+28,4) et le Traqueur (+23,4) le dépassent nettement. L'Arquebusière (−16,2) touche le seuil bas ; le Lanceur de masse (−4,7) passe dessous à six défenseurs (−20,2).
- **L'ancienne parité n'était pas fausse, mais trop large** : les rapports de la v0.197 (0,89 à 1,05, sans talents, une seule unité remplacée) vont dans le même sens que cette mesure (corrélation 0,68 pour l'Alliance, 0,60 pour la Horde). Un écart de 10 % de puissance, qui paraissait petit, vaut une trentaine de points de marge.

## La cause du Pyromancien

La v0.198 a réglé l'unité (17 de dégâts, brûlure 22) à une époque où le modèle n'appliquait pas sa brûlure : seule la famille du chaman en avait une. La v0.221 l'applique, sur décision du porteur (MAJ-58), **sans que la valeur ait été revue**. La mesure faite alors (18 parties) était trop petite pour voir la différence. Chaque tir inflige depuis 17 + 2 × 22 = 61 points au niveau 1, contre 17 au moment du réglage.

Vérification sur les mêmes missions (65 à 195) et les mêmes tirages, seules les valeurs du Pyromancien changeant (spécialisations dans les mêmes proportions) :

| Impact | Brûlure par échéance | Total par tir | Marge | Écart [intervalle à 95 %] | Parties parfaites | Lecture |
| --- | --- | --- | --- | --- | --- | --- |
| 17 | 22 (jeu actuel) | 61 | 99,6 % | **+32,9** [+26,1 ; +40,1] | 95 % | trop forte |
| 17 | 0 (état d'avant la v0.221) | 17 | 27,5 % | **−39,2** [−43,1 ; −35,4] | 3 % | trop faible |
| 17 | 4 | 25 | 59,9 % | **−6,8** [−10,5 ; −2,5] | 9 % | au niveau |
| 9 | 8 | 25 | 59,3 % | **−7,4** [−12,0 ; −2,0] | 9 % | au niveau |
| 17 | 8 | 33 | 85,9 % | **+19,2** [+13,8 ; +25,2] | 40 % | au niveau (limite) |
| 9 | 12 | 33 | 85,3 % | **+18,6** [+13,2 ; +24,5] | 40 % | au niveau (limite) |

- La cause est confirmée selon la règle fixée d'avance : sans brûlure, l'unité n'est plus trop forte (elle devient trop faible).
- Dans ces essais, seul le total par tir compte : 17/4 et 9/8 sont indiscernables, 17/8 et 9/12 aussi.
- La règle fixée d'avance (écart le plus proche de 0) désigne 17/4. Son avance sur 9/8 (0,6 point) est du bruit. **9/8 garde mieux l'identité de l'unité** (« brûlure prolongée, impact faible ») : la brûlure y fait 16 des 25 points. Le choix entre les deux est une question d'identité, donc une décision du porteur.

## Options de rééquilibrage (au choix du porteur)

1. **Pyromancien seul.** Impact ramené de 17 à 9 et brûlure de 22 à 8 (ou 17/4), contrôle sur 30 tirages neufs, publication. C'est la correction d'une valeur réglée par erreur.
2. **Pyromancien et unités trop faibles (recommandée).** En plus de l'option 1, relever les onze unités jugées trop faibles : Bombardier, Éclaireur-observateur, Mage de la foudre, Marchand, Sentinelle, Mage de givre et Prêtre guerrier pour l'Alliance ; Ancien des tribus, Brûleur, Veilleur et Pillard pour la Horde. L'Alchimiste et le Vétéran royal, indicatifs, seraient d'abord mesurés sur plus de missions. Levier : les dégâts propres seulement (impact, éclats, brûlure), sans toucher aux règles, aux auras, aux marques, aux prix ni aux portées. Cible : un écart entre −10 et 0, donc une unité qui vaut à peu près l'unité de base sans la dépasser (principe énoncé dans le GDD : ouvrir des styles de jeu sans versions plus fortes). Calibrage, contrôle sur tirages neufs et à six défenseurs, valeurs publiées comme réglages de prototype à confirmer.
3. **Option 2, et abaisser aussi le Lance-épieu et le Traqueur de la Horde.** Ils sont « au niveau » à trois défenseurs et nettement au-dessus à six. Non recommandé pour l'instant : la règle fixée d'avance ne les désigne pas.
4. **Ne rien changer.**

Aucune option ne change la difficulté réglée des missions : elle l'est sur l'armée sans boutique, qui ne bouge pas. Un joueur qui s'appuie sur le Pyromancien trouvera en revanche ses missions plus difficiles qu'aujourd'hui. Changer les prix en PO n'est pas proposé : la valeur totale du catalogue est une décision (MAJ-41), et un prix ne rend pas utile une unité qui affaiblit l'armée.

## Limites

- Joueur simulé : achats et améliorations fixes, première carte de bonus. Un joueur place et améliore mieux, surtout les unités de soutien.
- À six défenseurs, chaque renfort est l'unité la moins chère permise de la composition : le contrôle ne cherche pas la meilleure armée de six.
- Une mission par chapitre, en Normal seulement. Les six unités débloquées à 160 missions ou plus ont moins de cinq missions mesurées : les deux balistes (4), l'Alchimiste et le Gobelin des braises (3), les deux Vétérans (2).
- La marge est bornée à 100 % : elle ne dit pas de combien le Pyromancien dépasse ce qu'il faut.
- La conversion entre points de marge et puissance vient de l'Héroïque de la Horde, près de 50 % de marge : c'est un ordre de grandeur.
- Aucun avis du porteur en jeu à ce stade.

Scripts et données : `design/essais/equilibre_bonus/v276/` (`mesure_boutique.py`, `analyse_boutique.py`, `analyse_complement.py`, `mesure_pyromancien.py`, `analyse_pyromancien.py`, résultats et journaux).
