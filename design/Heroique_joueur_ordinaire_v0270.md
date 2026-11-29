# L'Héroïque pour un joueur ordinaire (mesure, v0.270)

> **Correction du 29 novembre 2026, à lire d'abord.** Les chiffres de cette fiche viennent de trois graines, soit environ trois observations (voir `Bonus_Horde_v0271.md`). Mesure refaite sur 30 graines et 20 missions, écart avisé − première carte en Héroïque : **Horde 18,5 points [12,0 ; 25,1]** (31 ici), **Alliance 9,4 [3,3 ; 16,1]** (environ 2 ici). La Horde dépend donc davantage du choix des bonus (différence 9,0 [3,0 ; 15,0]), mais moins que ne le disait cette fiche. La « cause » (16 bonus sous 20 pour la Horde, aucun pour l'Alliance) comparait des notes dont le niveau neutre diffère (10 et 31). Enfin, 24 des 30 compositions sont réellement jouées.

**Statut.** Mesure seulement : aucune règle ni aucun réglage ne change. Elle répond à une question restée ouverte depuis le calibrage de la v0.262. L'Héroïque est réglé pour un joueur avisé (cible validée par le porteur le 27 novembre 2026). Comment s'en sort un joueur qui prend toujours la première carte de bonus ? La suite à donner est une décision du porteur (voir « Question au porteur »).

## Méthode

- **Périmètre.** Les 200 missions héroïques, dans les deux factions, sur les tirages 1, 2 et 3. Ces tirages n'ont servi qu'aux contrôles des v0.264 et v0.266, jamais au calibrage. Les PV sont ceux du catalogue (coefficients de la v0.266).
- **Deux joueurs, sur les mêmes tirages :**
  - **avisé** : le joueur du calibrage. Il prend la carte la mieux notée pour sa faction et relance une offre faible (`Reference.choose_bonus`) ;
  - **ordinaire** : il prend toujours la première carte proposée, ordinaire ou héroïque, et ne relance jamais.
- **Armées.** Pour chaque partie, les 30 compositions (3 arbres × 10 armées de trois unités de base) et l'armée de référence des tests.
- **Volume.** 4 800 études, sans erreur.
- **Scripts.** `design/essais/equilibre_bonus/v270/mesure_joueur_ordinaire.py` (mesure, `mesure_123.json`) et `analyse.py` (synthèse, `analyse_123.txt`).

On lit la **marge de la meilleure composition** : PV de forteresse restants de la meilleure des 30 armées, en moyenne sur les trois tirages. La cible du calibrage est de 40 à 70 %. Une **partie perdue** est un tirage où les 30 compositions perdent.

## Résultats

| | Alliance avisée | Alliance ordinaire | Horde avisée | Horde ordinaire |
| --- | --- | --- | --- | --- |
| Marge de la meilleure composition, chapitres 1 à 10 | 44 % | 30 % | 57 % | 25 % |
| Marge de la meilleure composition, chapitres 11 à 20 | 57 % | 68 % | 59 % | 28 % |
| Missions dans la cible (sur 200) | 132 | 79 | 125 | 46 |
| Parties perdues par les 30 compositions, chapitres 1 à 10 (sur 300) | 14 | 59 | 7 | 78 |
| Parties perdues par les 30 compositions, chapitres 11 à 20 (sur 300) | 6 | 9 | 13 | 108 |
| Compositions gagnantes, en moyenne (sur 30) | 5,8 | 4,0 | 4,3 | 1,6 |
| Armée de référence : parties gagnées (sur 600) | 392 | 325 | 469 | 232 |

**Ce qu'on en retient :**
- **La Horde dépend beaucoup plus du choix des bonus que l'Alliance.**
  - Avec la première carte, la marge de la Horde tombe de 58 à 27 % sur toute la campagne.
  - Sur 600 parties, 186 sont perdues par les 30 compositions, contre 20 pour la Horde avisée.
  - Sur 121 missions, au moins un tirage sur trois est perdu quelle que soit l'armée.
- **L'Alliance ordinaire souffre surtout aux chapitres 1 à 10** : marge de 30 % au lieu de 44 %, et 59 parties perdues sur 300. Aux chapitres 11 à 20, elle fait même mieux que l'Alliance avisée (68 % contre 57 %). Les notes de bonus du joueur avisé ont été mesurées avec l'armée de référence. Sur les 29 autres compositions, la carte la mieux notée n'est pas toujours la meilleure : le joueur avisé sert de repère, il ne joue pas un choix optimal.
- **Plus fort écart par chapitre.**
  - Horde : chapitres 1, 2, 5 et 15 à 20, où la marge passe de 54 à 75 % à 17 à 31 %.
  - Alliance : chapitre 7 (de 48 à 13 %).

## Cause

Les notes des bonus (`tests/reference_army.gd`, mesurées en v0.255) donnent les PV de forteresse restants quand l'armée de référence prend ce bonus au premier choix.

| Notes des 60 bonus ordinaires | Alliance | Horde |
| --- | --- | --- |
| Moyenne | 51 | 34 |
| Médiane | 50 | 30 |
| Plus faible | 21 | 6 |
| Bonus notés sous 20 | 0 | 16 |

Pour la Horde, une carte prise au hasard est donc souvent un bonus qui aide peu son armée. Le Normal est réglé sur la première offre (MAJ-79) : ses PV tiennent compte de ce hasard. L'Héroïque est réglé sur le joueur avisé : les PV de la Horde y sont plus élevés (coefficient moyen de 209 % au chapitre 1, contre 176 % pour l’Alliance), car ses bons choix rapportent davantage.

## Question au porteur

Trois suites possibles :

1. **Garder la cible du joueur avisé.** L'Héroïque reste un mode où le choix des bonus compte, davantage pour la Horde. Rien ne change ; la mesure est consignée.
2. **Recalibrer l'Héroïque pour le joueur ordinaire de la Horde** (et de l'Alliance aux chapitres 1 à 10). Les PV baissent là où la meilleure composition du joueur ordinaire perd trop souvent. Le joueur avisé y finirait au-dessus de 70 %.
3. **Revoir les bonus faibles pour la Horde.** Les 16 cartes notées sous 20 seraient renforcées ou adaptées à ses unités. C'est la cause elle-même, mais le chantier touche aussi le Normal et demande d'en recalibrer les PV.

## Limites

- Trois tirages seulement ; la marge d'une mission varie d'une dizaine de points d'un groupe de trois tirages à l'autre.
- Le joueur ordinaire garde ici la meilleure des 30 compositions, ce qui est généreux. La ligne de l'armée de référence montre ce que donne une armée fixe.
- Le joueur ordinaire ne relance jamais ; une seule relance par partie suffit parfois à éviter les pires offres.
- Aucun essai en jeu par le porteur.
