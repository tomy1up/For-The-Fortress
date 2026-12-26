# Seize missions trop faciles de la Horde

**Statut.** Demande du porteur, 26 décembre 2026 : « corrige les missions trop faciles de la Horde ». Porte sur les seize missions annoncées dans les notes de la v0.344. Types d'ennemis, quantités et PV : **réglages de prototype à confirmer en partie réelle**. Parties simulées, pas un avis de jeu.

## Résultat

Part des PV de forteresse qui reste à la meilleure armée (cible : 40 à 70 %), 30 tirages.

| | Avant (v0.344) | Après |
| --- | --- | --- |
| Normal, moyenne des seize | 84 % | 63 % (de 57 à 68) |
| Normal, chaman / Fureur / Démolition | 73 / 50 / 44 % | 47 / 38 / 35 % |
| Héroïque, moyenne des seize | 62 % | 53 % (de 44 à 62) |

Les trois missions trop faciles en Héroïque rentrent aussi dans la cible : 37 (75 → 60), 92 (71 → 60) et 155 (78 → 62).

## Ce qui change

La Horde seule est concernée. Des ennemis s'ajoutent après ceux de la vague, avant le boss, comme en v0.252 et v0.344. Le joueur les voit dans l'aperçu de la vague et dans les rencontres de la mission.

| Mission | Renforts par vague | Coef. PV Normal | Coef. PV Héroïque | Meilleure armée, Normal | Chaman / Fureur / Démolition, après | Armée de référence, PV restants |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | 2 éclaireurs elfes (vagues 4, 6, 8) | 124 | 202 → 186 | 89 → 57 % | 56 / 29 / 0 | 18 → 14 |
| 9 | 2 éclaireurs elfes (4, 6, 8) | 119 | 205 → 187 | 88 → 68 % | 67 / 13 / 8 | 16 → 14 |
| 10 | 2 éclaireurs elfes (4, 6, 8) | 122 | 202 → 186 | 91 → 66 % | 66 / 30 / 0 | 23 → 21 |
| 16 | 14 sangliers (3, 5, 7) et 3 éclaireurs elfes (4, 6, 8) | 112 → 106 | 202 → 178 | 84 → 68 % | 65 / 54 / 22 | 10 → 4 |
| 19 | 10 sangliers (3, 5, 7) et 4 éclaireurs elfes (4, 6, 8) | 108 → 104 | 202 → 182 | 87 → 68 % | 65 / 40 / 44 | 3 → 3 |
| 30 | 2 éclaireurs elfes (4, 6, 8) | 100 | 166 → 157 | 89 → 59 % | 57 / 24 / 23 | 14 → 6 |
| 36 | 1 éclaireur elfe (4, 6, 8) | 119 | 150 | 79 → 60 % | 49 / 54 / 40 | 8 → 4 |
| 37 | 2 éclaireurs elfes (4, 6, 8) | 119 → 118 | 147 → 148 | 82 → 58 % | 49 / 54 / 28 | 10 → 6 |
| 62 | 8 sangliers (3, 5, 7) | 118 | 121 | 75 → 59 % | 48 / 43 / 32 | 2 → 10 |
| 72 | 8 sangliers (3, 5, 7) | 118 | 133 → 123 | 78 → 58 % | 39 / 24 / 57 | 22 → 17 |
| 85 | 2 éclaireurs elfes (4, 6, 8) | 121 | 120 | 78 → 64 % | 29 / 57 / 48 | 19 → 13 |
| 91 | 10 sangliers (3, 5, 7) et 2 éclaireurs elfes (4, 6, 8) | 102 → 100 | 137 → 122 | 88 → 68 % | 37 / 67 / 17 | 13 → 8 |
| 92 | 16 sangliers (3, 5, 7) | 103 | 126 → 111 | 88 → 66 % | 35 / 50 / 60 | 23 → 12 |
| 151 | 7 sangliers (3, 5, 7) | 132 | 105 | 83 → 59 % | 14 / 23 / 59 | 26 → 24 |
| 155 | 8 sangliers (3, 5, 7) | 133 | 113 | 90 → 63 % | 58 / 17 / 49 | 23 → 19 |
| 192 | 5 sangliers (3, 5, 7) | 132 | 109 | 71 → 66 % | 16 / 24 / 66 | 20 → 19 |

« Sangliers » : Sanglier sauvage (type 2 du code). « Éclaireurs elfes » : type 4 du code, « maraudeur » dans les fiches précédentes.

## Pourquoi ça marche là où les PV échouaient

- **Les PV ennemis touchent surtout le boss.** L'armée de référence des tests perdait contre lui dès un point de plus, alors que le chaman gagnait toujours.
- **Les renforts pèsent sur les vagues, pas sur le boss.** Presque toutes les missions supportent plusieurs renforts sans faire perdre l'armée de référence.
- **Missions 16, 19, 37 et 91 : un échange.** Leurs PV baissent un peu, donc le boss est plus simple, et les renforts durcissent les vagues.
- **Mission 19** : la plus difficile à régler. Un premier réglage (14 sangliers sur cinq vagues de suite, PV baissés à 102) donnait 62 % à trois défenseurs, mais 99 % à six : la baisse des PV facilitait la fin de partie plus que les renforts ne la durcissaient. Il est remplacé par dix sangliers et quatre éclaireurs, avec 104 % de PV : 68 % à trois défenseurs, 75 % à six.
- **Mission 91** : 13 sangliers seuls ramenaient la marge, mais écrasaient le chaman (20 %). Le mélange avec deux éclaireurs lui laisse 37 %.

L'Héroïque reçoit les mêmes renforts. Neuf missions y devenaient trop dures (de 8 à 44 %, 12 tirages) ; leurs PV héroïques baissent donc. Le coefficient de la 37 compense seulement la baisse de son Normal.

## À six défenseurs

Les réglages sont calés sur trois défenseurs. Contrôle avec jusqu'à six défenseurs, en Normal, sur les tirages 1 à 12, avant et après (`six_resume.txt`) :

- la meilleure armée passe de 88 à 76 % en moyenne, et baisse dans les seize missions ;
- douze missions sur 16 y restent au-dessus de 70 %, surtout 30 (92), 10 (86), 8 (85) et 9 (84). Ces douze tirages sont plus cléments que la moyenne des trente, donc ces chiffres sont plutôt hauts ;
- la cible du porteur (MAJ-69, MAJ-79) est appliquée ici, comme en v0.344, à des armées de trois défenseurs. Aucune décision ne dit si elle doit aussi tenir à six.

## Ce qui reste au-dessus de la cible

**Correction d'une affirmation de la v0.344.** Ses notes annonçaient seize missions trop faciles en Normal. Ce compte ne portait que sur les 80 missions mesurées sur 30 tirages ; les 120 autres n'en avaient que 6. Elles sont maintenant mesurées aussi.

Sur les 184 autres missions en Normal, la meilleure armée garde 66 % en moyenne, et aucune mission n'est sous 40 %. **36 dépassent encore 70 %** ; elles ne sont pas modifiées ici.

- **Nettement au-dessus, 15 missions** (même en tenant compte du hasard des tirages) : 1 (99), 2 (94), 3 (95), 5 (86), 6 (89), 20 (78), 31 (78), 64 (81), 79 (76), 117 (78), 136 (79), 158 (79), 172 (83), 176 (77), 194 (77). Les missions 2 et 3 sont laissées faciles exprès depuis la v0.252, pour la prise en main.
- **Au-dessus de peu, 21 missions**, de 71 à 76 % : l'écart avec 70 % reste dans la marge d'erreur. 11, 15, 23, 39, 51, 70, 87, 99, 114, 121, 122, 131, 132, 138, 150, 173, 175, 179, 180, 189, 191.

En Héroïque, aucune mission connue ne dépasse 70 %. Six étaient douteuses (52, 57, 123, 125, 133, 166) : mesurées sur 30 tirages, elles finissent entre 60 et 69 %. Les autres missions non recalibrées en v0.344 n'ont que 6 tirages, tous ≤ 70 % en moyenne, alors que ces six tirages sont les plus cléments.

## Contrôles

- Réglages essayés sur la partie témoin de chaque mission (celle des suites de campagne) avant toute mesure : la copie redonne les PV restants des suites sur les neuf missions où elles les affichent (30, 62, 72, 85, 91, 92, 151, 155, 192), et les limites connues des missions 36, 37 et 62.
- 576 marges rejouées sur le catalogue du jeu : toutes identiques aux essais. Mission 19 rejouée après son changement : 270 marges à trois défenseurs et 108 à six, toutes identiques.
- `test_wave_reinforcements.gd` contrôle les renforts et les coefficients des seize missions. Défauts volontaires : 8 sur 8 détectés (`C:/Projet/.tools/copieprof/mutation_horde_faciles.py`).
- Régression complète, v0.346 réunie : 218 suites sur 218, 2 206 237 contrôles, 22 tests Python. L'armée de référence gagne toutes les missions que les suites lui font jouer.
- Régression visuelle ciblée sur la seule mission modifiée qui a des captures (62) : deux images changées sur quatre, les 8 sangliers ajoutés en vague 3 ; références renouvelées après regard. La régression visuelle entière reste à faire à la préparation de la version.
- Plateau regardé aux missions 8, 16 et 19, vagues renforcées : lisible (la 19 avec son réglage définitif).

## Limites

- **Les seize missions ne sont pas toutes les missions trop faciles.** Voir « Ce qui reste au-dessus de la cible ».
- **Un seul arbre finit au-dessus de 40 % dans huit missions** : 8, 9, 10, 30, 72, 91, 151 et 192. C'était déjà le cas aux missions 9, 151 et 192 ; aux cinq autres, c'est le prix de la correction. À la mission 30, les trois arbres dépassaient 40 % avant.
- Le chaman reste faible aux missions 151 et 192 (14 et 16 %) ; il l'était déjà (30 et 27 %).
- Missions 11 à 20 : aucune suite ne fait jouer l'armée de référence. Elle a servi de témoin dans les essais, pas dans les tests.
- Unités de base, emplacements fixes, première carte de bonus en Normal.

Données et scripts : `design/essais/equilibre_bonus/faciles_horde/` (`marges.py` mesure, `coefs.py` compare les réglages essayés, `bilan.py` refait le tableau, `reste.py` la liste des missions restantes, `six.py` le tableau à six défenseurs, `applique.py` écrit les valeurs).
