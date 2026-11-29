# État des cibles de difficulté, 30 graines (v0.272)

**Statut : mesure de Claude Code, 29 novembre 2026, état de la v0.272.** Décision du porteur le même jour : « Horde Héroïque seule », sans la mission 85 de l'Alliance. Recalage livré en v0.273 (MAJ-128, `Recalage_Horde_Heroique_v0273.md`).

## Pourquoi

Les calibrages des v0.255 à v0.266 et la cible du Normal (MAJ-79) ont été réglés sur trois à six tirages de bonus. Une graine donne presque les mêmes offres dans toutes les missions : trois graines valent donc trois observations, et non 600 parties. Cette fiche mesure où en est le jeu avec 30 graines.

## Méthode

- 40 missions, deux par chapitre (5, 8, 15, 18, … 195, 198), 30 graines (1 à 30), les deux factions, talents réels de la mission. 4 800 études, dont 2 400 nouvelles (missions 8, 18, …) ; chaque étude joue les 24 compositions que l'or d'ouverture permet d'acheter.
- **Normal** : première carte proposée, cible du porteur de 40 à 70 % de PV restants pour la meilleure composition (MAJ-79).
- **Héroïque** : joueur avisé, même cible (MAJ-117).
- Les mesures Alliance des missions 5, 15, … viennent de la v0.270 ; 60 études tirées au hasard et rejouées avec le jeu actuel donnent exactement le même résultat.
- Intervalle à 95 % de la moyenne : rééchantillonnage des 30 graines. « Hors cible net » : l'intervalle de la mission sort entièrement de 40 à 70 %.

## Résultats

| | Moyenne | Dans la cible | Au-dessus de 70 % | Sous 40 % | Hors cible net | Tirages qu'aucune composition ne gagne |
| --- | --- | --- | --- | --- | --- | --- |
| Alliance, Normal | 66,1 [59,2 ; 72,7] | 30 sur 40 | 10 | 0 | aucune | 22 sur 1 200 (1,8 %) |
| Horde, Normal | 64,3 [57,7 ; 71,0] | 29 sur 40 | 11 | 0 | 95, 155, 158, 165 (au-dessus) | 39 sur 1 200 (3,2 %) |
| Alliance, Héroïque | 53,0 [47,8 ; 58,5] | 36 sur 40 | 1 | 3 (55, 65, 85) | 85 (au-dessous) | 31 sur 1 200 (2,6 %) |
| Horde, Héroïque | 48,8 [44,3 ; 53,3] | 31 sur 40 | 1 | 8 (48, 55, 58, 85, 105, 115, 118, 125) | 118 (au-dessous) | 73 sur 1 200 (6,1 %) |

1. **Le Normal est dans la cible en moyenne, et les deux factions y sont à égalité** (66,1 et 64,3). Il se situe dans le haut de la fourchette : un quart des missions dépasse 70 %, aucune ne passe sous 40 %.
2. **L'Héroïque est dans la cible en moyenne pour les deux factions.** Pour l'Alliance, une seule mission mesurée pose un vrai problème (85 : 29 %, neuf tirages sur trente sans aucune composition gagnante).
3. **L'Héroïque de la Horde a une zone trop dure : chapitres 9 et 11 à 13.** Sur les huit missions mesurées (85, 88, 105, 108, 115, 118, 125, 128), 47 tirages sur 240 (20 %) ne sont gagnés par aucune composition, contre 26 sur 960 (2,7 %) ailleurs. Les moyennes des chapitres 9, 12 et 13 sont de 36, 28 et 37 %. Les missions nouvelles, choisies sans connaître les résultats des premières, confirment surtout le chapitre 12 (118 : 24 %), puis les chapitres 9 et 13 (88 : 41 %, 128 : 40 %) ; le chapitre 11 ne tient qu'à la mission 105 (34 %, contre 49 % pour la 108).
4. **Cause probable de cette zone : les graines du calibrage.** Sur les graines 7, 8 et 9, l'Héroïque de la Horde donne 61 % au lieu de 49 % sur trente ; les coefficients de PV des missions 115 à 128 y ont été fixés à 126 à 145 %, contre 105 à 120 % dans les missions voisines. Le plancher (105 %, MAJ-118) laisse donc de la place pour les baisser. Inversement, le Normal de l'Alliance valait 56 % sur ces mêmes graines et 66 % sur trente : il est plus facile qu'on ne le pensait.

## Ce que trois, six et trente graines permettent de voir

| | Erreur type par mission, 3 graines | 6 graines | 30 graines | Dispersion vraie entre missions |
| --- | --- | --- | --- | --- |
| Normal | 13 à 14 | 9 à 10 | 4,1 à 4,4 | 6 à 8 |
| Héroïque | 13 | 9 | 4,0 à 4,2 | 9 à 11 |

À trois graines, l'erreur dépasse la différence réelle entre missions : le réglage fin mission par mission des v0.255 à v0.266 n'était pas fondé. À trente, elle est plus petite. Le bruit propre à une mission (une fois retirée la chance commune à toute la graine) tombe entre 2 et 4 points.

## Options

- **A (recommandée) : recaler seulement l'Héroïque de la Horde, plus la mission 85 de l'Alliance.** Mesurer les 200 missions de la Horde en Héroïque sur 30 graines (environ une heure et quart), baisser les seules missions nettement trop dures, sans passer sous le plancher, puis contrôler sur 30 graines neuves (31 à 60). Le Normal ne change pas. Une version.
- **B : tout recaler sur 30 graines** (200 missions, deux factions, deux difficultés). Environ sept heures de calcul par passe, quatre passes : plus d'une journée. Gain faible en Normal, où rien n'est trop dur et où l'écart entre factions est de deux points.
- **C : ne rien recaler** avant un essai en jeu du porteur.

## Limites

- 40 missions sur 200 : un chapitre est jugé sur deux missions. La liste des missions trop dures est donc incomplète.
- Les mêmes 30 graines servent à toutes les missions : la moyenne d'une faction garde une incertitude de 5 à 7 points, et le contrôle d'un recalage doit se faire sur d'autres graines.
- Beaucoup de comparaisons (160) : quelques missions « hors cible net » sont attendues par hasard. La mission 118 (24 %) et le chapitre 12 sont confirmés par deux missions distinctes ; la mission 95 et le chapitre 16 en Normal (155 : 78 %, 158 : 79 %) sont trop faciles, pas trop durs.
- Le joueur simulé ne change pas sa composition en cours de partie et n'a ni héros ni unité de boutique : la difficulté ressentie reste à juger en jeu.

Données et scripts : `design/essais/equilibre_bonus/v272/` (`cibles_graines.py`, `analyse_cibles.py`, `puissance_cibles.py`, `verif_alliance.py`) et `v271/mesure_graines.json`.
