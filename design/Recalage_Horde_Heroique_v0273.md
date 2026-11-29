# Recalage de la Horde en Héroïque (v0.273)

**Statut.** Décision du porteur, 29 novembre 2026 : « Horde Héroïque seule », en réponse à l'état des cibles (`Etat_cibles_v0272.md`, option A sans la mission 85 de l'Alliance). La cible de 40 à 70 % (MAJ-117) et le plancher de +5 % sur le Normal (MAJ-118) sont des décisions du porteur. Les valeurs des coefficients sont des réglages de prototype à confirmer en jeu.

## Ce qui change

35 coefficients de PV de la Horde baissent dans `HEROIC_HP_COEFFICIENTS` (`campaign_catalogue.gd`), de 11 points en moyenne. Aucun ne monte. **Le Normal, l'Alliance et les 165 autres missions de la Horde ne changent pas.**

## Méthode, fixée avant les mesures

- Les 200 missions de la Horde en Héroïque, 30 graines (1 à 30), joueur avisé, notes livrées, talents réels de la mission. 4 800 études nouvelles ; les 40 missions déjà mesurées sont reprises.
- **Nettement trop dure** : moyenne corrigée du bruit (rétrécie vers la moyenne de la faction) sous 40 %, ou au moins 5 tirages sur 30 qu'aucune composition ne gagne. 41 missions répondent à ce critère.
- **Baisse seulement**, par pas de 4 % du coefficient, jamais sous 105. On garde le premier coefficient qui donne au moins 48 % de moyenne et au plus 3 tirages sans gagnant ; on s'arrête aussi au-dessus de 60 %, ou au plancher.
- **Contrôle** sur 30 graines neuves (31 à 60), sans nouveau réglage.

**Un écart à la règle, décidé avant d'avoir vu le contrôle.** Pour la mission 111, la règle donnait 108 : les PV fonctionnent par paliers et la moyenne y saute de 45 à 83 %, au-dessus de la cible. Le dernier coefficient essayé qui reste dans la cible est gardé : 113 (45 %, 2 tirages sans gagnant). Sur les graines neuves, 108 aurait donné 89 % et 113 donne 55 %.

## Résultats

| 200 missions, graines 1 à 30 (celles du réglage) | Avant | Après |
| --- | --- | --- |
| Moyenne de PV restants | 48,7 % [44,3 ; 53,3] | 52,6 % [48,3 ; 56,9] |
| Missions dans la cible | 155 | 188 |
| Missions sous 40 % | 44 | 11 |
| Missions au-dessus de 70 % | 1 (155) | 1 (155) |
| Tirages qu'aucune composition ne gagne | 295 sur 6 000 (4,9 %) | 150 sur 6 000 (2,5 %) |
| Moyennes des chapitres | 36 à 57 % | 48 à 57 % |

Les graines du réglage flattent les missions retenues : seul le contrôle compte pour elles.

| 35 missions recalées, graines 31 à 60 (contrôle) | Avant | Après |
| --- | --- | --- |
| Moyenne | 37,2 % [31,3 ; 43,8] | 59,9 % [55,2 ; 64,8] |
| Dans la cible | — | 34 sur 35 (la 123 à 70,7 %) |
| Sous 40 % | — | 0 |
| Tirages qu'aucune composition ne gagne | 111 sur 1 050 (10,6 %) | 9 sur 1 050 (0,9 %) |

L'écart est de +22,7 points [20,7 ; 24,5]. Les missions recalées finissent un peu au-dessus des 165 autres (56 % contre 52 % sur les graines du réglage) : elles ne sont plus trop dures, sans dépasser la cible.

### Contrôle mission par mission (graines 31 à 60)

| Mission | Coefficient | Moyenne (%) | Tirages sans gagnant sur 30 |
| --- | --- | --- | --- |
| 4 | 202 → 194 | 41,4 → 58,5 | 2 → 0 |
| 14 | 202 → 186 | 40,4 → 52,5 | 0 → 0 |
| 17 | 183 → 169 | 41,6 → 57,4 | 1 → 0 |
| 48 | 157 → 145 | 32,6 → 58,9 | 5 → 0 |
| 49 | 139 → 133 | 40,1 → 61,8 | 0 → 0 |
| 50 | 157 → 145 | 36,3 → 55,3 | 1 → 0 |
| 52 | 148 → 130 | 39,2 → 69,5 | 1 → 0 |
| 58 | 142 → 130 | 40,6 → 62,0 | 1 → 0 |
| 64 | 139 → 127 | 36,2 → 66,7 | 4 → 1 |
| 79 | 133 → 123 | 40,7 → 55,0 | 1 → 1 |
| 81 | 128 → 118 | 39,0 → 58,7 | 2 → 1 |
| 85 | 130 → 120 | 32,7 → 57,8 | 4 → 1 |
| 89 | 125 → 115 | 35,8 → 53,9 | 3 → 1 |
| 91 | 149 → 137 | 38,6 → 59,5 | 2 → 0 |
| 92 | 128 → 123 | 45,0 → 59,0 | 2 → 1 |
| 96 | 149 → 131 | 33,7 → 57,8 | 3 → 0 |
| 97 | 149 → 143 | 46,2 → 57,6 | 1 → 0 |
| 99 | 120 → 110 | 37,7 → 58,5 | 3 → 0 |
| 102 | 121 → 111 | 42,0 → 65,7 | 3 → 1 |
| 105 | 120 → 110 | 41,8 → 69,5 | 3 → 0 |
| 106 | 119 → 105 | 43,6 → 68,4 | 0 → 0 |
| 110 | 133 → 128 | 45,5 → 58,8 | 2 → 1 |
| 111 | 128 → 113 | 30,8 → 55,4 | 7 → 0 |
| 114 | 137 → 127 | 30,8 → 61,5 | 7 → 0 |
| 115 | 145 → 127 | 32,4 → 63,7 | 8 → 0 |
| 116 | 126 → 116 | 36,1 → 57,2 | 2 → 0 |
| 117 | 137 → 127 | 41,6 → 59,3 | 1 → 0 |
| 118 | 135 → 125 | 27,8 → 58,1 | 8 → 0 |
| 120 | 126 → 116 | 32,5 → 57,0 | 4 → 0 |
| 121 | 128 → 113 | 20,0 → 52,0 | 14 → 1 |
| 122 | 129 → 119 | 33,1 → 54,1 | 5 → 0 |
| 123 | 126 → 121 | 31,1 → 70,7 | 3 → 0 |
| 125 | 126 → 116 | 37,8 → 63,6 | 5 → 0 |
| 127 | 125 → 120 | 35,6 → 60,4 | 1 → 0 |
| 128 | 131 → 121 | 41,9 → 59,6 | 2 → 0 |

## Ce que le recalage ne règle pas

- **Six missions sont trop dures et déjà au plancher de 105 % : 101, 131, 132, 141, 183 et 189.** Moyennes de 30, 34, 35, 32, 26 et 37 % ; 183 (7 tirages sur 30 sans gagnant), 141 (6) et 101 (5) sont les plus marquées. Les PV de l'Héroïque ne peuvent plus descendre sans toucher au plancher choisi par le porteur : seules d'autres voies restent (renfort de bonus, or, PV du Normal de la mission). Aucune n'est décidée. Ces six missions n'ont pas été mesurées sur les graines neuves.
- Cinq autres missions (7, 55, 94, 112, 177) sont entre 39 et 40 % : à la limite, pas nettement trop dures.
- **Mission 85 de l'Alliance** (29 %, 9 tirages sur 30 sans gagnant) : non touchée, la décision portait sur la Horde seule.
- Limites de mesure : le joueur simulé ne change pas de composition en cours de partie et n'a ni héros ni unité de boutique. La difficulté ressentie reste à juger en jeu.

## Autre correction : la ligne d'affixe pendant la vague du boss

Le panneau du boss (x 340) recouvrait la fin de la ligne d'affixe dans dix des onze biomes. Il commence maintenant à x 460, après la plus longue ligne (34 à 445), et fait 460 px de large au lieu de 580. `test_boss_status.gd` contrôle la largeur de toutes les lignes d'affixe réellement affichées (200 missions, Normal et Héroïque) et celle des textes du panneau.

## Contrôles

- Régression complète : 160 suites sur 160, 267 911 contrôles Godot, 17 tests Python (159 suites en une passe ; `test_slate_campaign.gd`, longue de plusieurs minutes, a dépassé le délai de 120 s de cette passe et a été rejouée seule jusqu'au bout : 1 110 contrôles).
- **Rien d'autre n'a changé** : 28 études de 30 parties rejouées avant et après, en Normal et en Héroïque, dans les deux factions ; les 26 qui ne devaient pas changer sont identiques ligne à ligne, les deux missions recalées changent comme prévu.
- Régression visuelle : 251 captures comparées ; les 28 écarts sont les 28 captures avec boss, tous dans le panneau déplacé. Elles ont été regardées, leurs références remplacées, puis retrouvées identiques.
- Paquet Windows vérifié : 1 050 cas et 752 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Captures du jeu exporté regardées : vague du boss en Héroïque, missions 118, 165 et 195, deux factions.
- Aucun essai en jeu par le porteur à ce stade.

Scripts et données : `design/essais/equilibre_bonus/v273/` (`calibrage_horde.py`, `controle_horde.py`, `analyse_horde.py`, journaux ; `controle_regle_initiale.txt` garde le contrôle avec 108 pour la mission 111).
