# Renfort des bonus de l'Héroïque (v0.264)

**Statut.** Décisions du porteur du 28 novembre 2026, après le plancher de la v0.263 (`Plancher_Heroique_v0263.md`).

- Le porteur a demandé un renfort des bonus, puisque « ce sont les bonus qui doivent porter le joueur ».
- Sur quatre variantes mesurées, il a retenu la variante C : un troisième choix héroïque à la vague 2, à partir du chapitre 11.
- Il a demandé ensuite de recalibrer les PV des chapitres 11 à 20 avec ce renfort, sans descendre sous le plancher de + 5 %.

La règle est validée ; les valeurs restent des réglages de prototype à confirmer en jeu.

## Ce qui change

- **À partir du chapitre 11**, là où commencent les deux rappels par mission, un choix héroïque de plus suit le choix ordinaire de la **vague 2**.
  - Il y a donc des choix héroïques aux vagues 2, 4 et 8.
  - Une partie compte **jusqu'à sept bonus** : quatre ordinaires et trois héroïques.
- **Chapitres 1 à 10 :** rien ne change (choix héroïques aux vagues 4 et 8, six bonus).
- **PV des chapitres 11 à 20 recalibrés** avec ce renfort, mission par mission. Même cible que la v0.262 : la meilleure composition d'un joueur avisé finit avec 40 à 70 % de ses PV de forteresse. Les PV restent au moins à 105 % de ceux du Normal.
- **Interface.**
  - Le récapitulatif « Vos bonus de partie » affiche sept cartes sur deux rangées de quatre, avec des noms en plus petit.
  - « Bonus acquis » compte jusqu'à 7.
  - Le bilan de fin de partie liste les bonus sur deux colonnes au-delà de quatre. Avant, il n'en montrait que quatre, même en Héroïque.

## Variantes mesurées

Héroïque complet aux PV de la v0.263 (plancher de + 5 %), chapitres 11 à 20, joueur avisé, meilleure des 30 compositions, tirages 4, 5 et 6. Fichiers : `design/essais/equilibre_bonus/v263/`.

| Variante | Vagues des choix héroïques | Bonus par partie | Marge moyenne Alliance / Horde | Dans la cible (sur 100) | Missions perdues |
| --- | --- | --- | --- | --- | --- |
| Plancher seul (v0.263) | 4 et 8 | 6 | 35 % / 32 % | 39 / 33 | 3 / 5 |
| A | 4, 6 et 8 | 7 | 37 % / 33 % | 44 / 35 | 1 / 3 |
| B | 2, 4, 6 et 8 | 8 | 66 % / 67 % | 56 / 42 | 0 / 0 |
| **C (retenue)** | **2, 4 et 8** | **7** | **66 % / 65 %** | **52 / 44** | **0 / 0** |
| D | 2 et 8 | 6 | 55 % / 57 % | 52 / 42 | 0 / 0 |
| C avec un plancher de + 10 % | 2, 4 et 8 | 7 | 56 % / 55 % | 57 / 40 | 0 / 0 |

**Ce qu'on en retient :**
- Un choix héroïque tardif (vague 6) ne sert presque à rien.
- Le gain vient d'un bonus héroïque pris **tôt**, à la vague 2 : il agit pendant huit vagues.
- Sans recalibrage, la variante C rendait trop faciles les missions qui n'étaient pas au plancher (Horde, chapitres 12 et 13 : environ 85 % de marge). D'où le recalibrage.

## Recalibrage des chapitres 11 à 20

Cible et plancher inchangés : la meilleure des 30 compositions d'un joueur avisé finit entre 40 et 70 % de ses PV de forteresse, et les PV restent au moins à 105 % de ceux du Normal. Le recalibrage s'est fait en trois temps. Fichiers : `design/essais/equilibre_bonus/v264/`.

1. **Recalibrage sur les tirages 7, 8 et 9.** Même méthode qu'en v0.262, environ 1 140 études (`calibrage_heroique.py`, `etat_calibrage.json`). Sur ces tirages, 186 réglages sur 200 étaient dans la cible.
2. **Premier contrôle sur les tirages 4, 5 et 6** (`controle_456.json`). L'Alliance tenait (55 % de marge moyenne, 86 réglages sur 100 dans la cible). La Horde tombait à 41 % (53 sur 100), avec des chapitres 14 à 20 plus durs de 15 à 25 points. Avec trois choix héroïques, la partie dépend davantage des cartes tirées : trois tirages ne suffisaient plus.
3. **Affinage sur la moyenne des six tirages 4 à 9** (`affinage_6tirages.py`, `etat_affinage.json`). 27 réglages ont changé (3 de l'Alliance, 24 de la Horde). Sur ces six tirages, 183 réglages sur 200 sont dans la cible.

**Contrôle final sur les tirages 1, 2 et 3**, jamais utilisés (`controle_123.json`) :
- marge moyenne de 57 % (Alliance) et 59 % (Horde), au milieu de la cible ;
- 71 et 45 réglages sur 100 dans la cible ;
- aucune mission perdue sur les trois tirages.

La Horde y trouve les chapitres 11 et 12 plus durs (29 et 35 %) et les chapitres 14 à 20 plus faciles (65 à 75 %). La marge d'un chapitre varie donc d'environ 15 points d'un groupe de trois tirages à l'autre.

**Bilan sur les neuf tirages (1 à 9), aux coefficients définitifs**, la mesure la plus fiable :

| | Alliance | Horde |
| --- | --- | --- |
| Réglages dans la cible (40 à 70 %) | 85 sur 100 | 84 sur 100 |
| Sous 40 % | 11 | 9 |
| Au-dessus de 70 % | 4 | 7 |
| Marge moyenne (v0.263 : 35 et 32 %) | 54 % | 55 % |
| Parties perdues par les 30 compositions (sur 900) | 11 | 36 |
| Missions perdues sur les neuf tirages | 0 | 0 |
| Coefficient moyen (v0.263 : 106 %) | 111 % | 115 % |
| Coefficient le plus haut | 128 % | 145 % |
| Réglages au plancher (105 %) | 38 | 31 |

Coefficient moyen par chapitre (v0.263 → v0.264, en % des PV du Normal), marge moyenne sur les neuf tirages et missions dans la cible :

| Chapitre | Alliance : coefficient | marge | dans la cible | Horde : coefficient | marge | dans la cible |
| --- | --- | --- | --- | --- | --- | --- |
| 11 | 106 → **109** | 60 % | 8 | 106 → **116** | 46 % | 7 |
| 12 | 106 → **112** | 59 % | 9 | 108 → **132** | 47 % | 7 |
| 13 | 106 → **110** | 57 % | 10 | 106 → **122** | 53 % | 9 |
| 14 | 105 → **108** | 49 % | 9 | 105 → **106** | 58 % | 8 |
| 15 | 106 → **111** | 51 % | 8 | 106 → **114** | 62 % | 8 |
| 16 | 107 → **115** | 55 % | 9 | 108 → **116** | 59 % | 9 |
| 17 | 106 → **109** | 55 % | 9 | 105 → **111** | 58 % | 9 |
| 18 | 106 → **110** | 50 % | 7 | 106 → **111** | 59 % | 9 |
| 19 | 105 → **111** | 50 % | 8 | 105 → **109** | 56 % | 9 |
| 20 | 107 → **113** | 56 % | 8 | 108 → **114** | 56 % | 9 |

**Ce qu'on en retient :**
- Avec le renfort, les PV des chapitres 11 à 20 remontent à 111 % (Alliance) et 115 % (Horde) des PV du Normal en moyenne, contre 106 % en v0.263. Ils vont jusqu'à 145 % pour la Horde au chapitre 12.
- Sur neuf tirages, 169 réglages sur 200 sont dans la cible, et le joueur avisé ne perd aucune mission à coup sûr.
- **Plancher.** Il reste atteint dans 69 réglages (38 de l'Alliance, 31 de la Horde). Dans 16 d'entre eux, la meilleure composition finit encore sous 40 % en moyenne sur six tirages : missions 108, 134, 141, 150, 151, 161, 171, 172, 181, 193 pour l'Alliance, 131, 132, 141, 179, 183, 189 pour la Horde. Le plancher décidé par le porteur passe avant la cible. La mission 171 de l'Alliance est la plus serrée (environ 14 % de marge).
- **Falaise.** La mission 155 de la Horde en est une : un point de PV de plus fait passer de plus de 70 % à moins de 40 %.

## Technique

- **Règle** (`prototype/scripts/campaign_data.gd`) :
  - `HEROIC_LATE_CHAPTER` (11) et `HEROIC_OFFER_WAVES_LATE` ([2, 4, 8]) ;
  - `heroic_offer_waves(chapitre, rules_v264)`.
- **Combat** (`valley_model.gd`) :
  - `rules_v264` ;
  - `heroic_waves()` (règle du chapitre, ou vagues imposées par `heroic_offer_waves` pour les études) ;
  - `max_bonuses()`.
- **Rejeu** (`tests/report_replay.gd`) : `rules_v264_for`. Les rapports des v0.261 à v0.263 gardent leurs deux choix héroïques (vagues 4 et 8).
- **Interface** (`main.gd`) :
  - huit emplacements de cartes (`BONUS_SLOTS`) ;
  - deux rangées de quatre au-delà de six bonus ;
  - `_fill_summary_bonuses` pour le bilan.
- **Catalogue** (`campaign_catalogue.gd`) : coefficients des missions 101 à 200 remplacés par ceux de l'affinage sur six tirages ; missions 1 à 100 inchangées.
- **Outil d'étude** : `HEROIC_WAVES` (`tools/faction_study.gd`) impose les vagues des choix héroïques.
- **Tests** :
  - `test_heroic_bonuses.gd` couvre les vagues par chapitre, le choix de la vague 2, la règle de rejeu, les parties à sept bonus et l'affichage ;
  - `test_heroic_calibration.gd` couvre les nouveaux coefficients ;
  - `test_bonus_panel_cache.gd` vérifie les huit emplacements.

## Limites

- Aucun essai en jeu par le porteur.
- Mesure faite avec un joueur avisé ; un joueur qui prend la première offre aura plus de mal.
- Le bilan abrège les noms de bonus trop longs quand ils sont sur deux colonnes.
