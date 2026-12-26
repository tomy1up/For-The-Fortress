# Les trois arbres de la Horde sur toute la campagne — v0.343

**Statut.** Mesure demandée par le porteur le 25 décembre 2026 (« Oui, mesure-les »). **Réglage accepté par le porteur le même jour (« Oui, applique »), publié en v0.344 (`design/essais/v0344_release_notes.md`, MAJ-204).** PV ennemis recalibrés dans la foulée, puis cinq missions renforcées en sprinters (« Oui, ajoute-les », 26 décembre 2026). Parties simulées, pas un avis de jeu.

## Réponse courte

- **L'arbre du chaman (Voie des maléfices) est nettement plus faible que les deux autres à partir du chapitre 4.** À difficulté normale, il gagne 40 % des parties, contre 86 % pour Fureur de guerre et 96 % pour Démolition.
- **L'unité n'est pas en cause, son arbre non plus pris seul : c'est le second chaman qui coûte trop cher.** Il vaut 100 or, contre 50 pour une hache et 75 pour un sapeur. Avec l'or de départ, on ouvre avec deux haches ou deux sapeurs, jamais avec deux chamans.
- **Proposition : renforcer les talents de l'arbre du chaman**, surtout les premiers. L'arbre se place alors entre les deux autres et gagne 88 % des parties (au lieu de 38 % sur les mêmes tirages).
- **Correction, après mesure des 200 missions** : la difficulté bouge plus que ne le laissait croire l'essai sur 20 missions. En Normal, 20 missions de plus dépassaient 70 % ; en Héroïque, 9. Après recalibrage des PV et ajout de sprinters à cinq missions, le Normal compte 16 missions au-dessus (contre 22 avant le réglage) et l'Héroïque 3 (contre 1), **parmi les 80 et 58 missions mesurées sur 30 tirages seulement**. Ces missions sont corrigées depuis : `design/Missions_faciles_Horde.md`, qui donne aussi l'état des autres.

## Méthode

- **Force d'un arbre** : PV ennemis les plus élevés qu'il bat encore, en % des PV actuels de la mission. 100 = il gagne tout juste. C'est la mesure demandée par le projet, plus fidèle que les PV restants, qui s'effondrent dès qu'un arbre passe sous 100.
- 20 missions, une par chapitre (5, 15, … 195), 30 tirages de bonus, talents réels de chaque mission, affixe et renforts compris, première carte de bonus.
- Chaque arbre joue ses trois meilleures armées de trois unités de base, choisies parmi toutes celles qui contiennent son unité. Le chaman peut être acheté dès l'ouverture, et l'or est dépensé dès que possible. Changer le plan de dépense modifie le résultat de 3 % environ : l'hypothèse « le chaman est amélioré trop tard » est écartée.
- **Observation indépendante : le tirage.** Intervalles à 95 % entre crochets.
- **Contrôles** : 36 parties sur 36 identiques à des parties déjà connues ; 48 seuils sur 48 identiques entre la copie d'essai et le jeu.

## Résultat sur la campagne

| Chapitres | Force : Fureur | Maléfices | Démolition | Parties gagnées (même ordre) | Maléfices face à Fureur | Maléfices face à Démolition |
| --- | --- | --- | --- | --- | --- | --- |
| 1 à 3 | 115 | 114 | 110 | 100 / 97 / 89 % | −1 % [−2 ; 0] | +3 % [+2 ; +4] |
| 4 à 7 | 106 | 97 | 109 | 93 / 30 / 89 % | −9 % [−10 ; −8] | −11 % [−12 ; −10] |
| 8 à 10 | 110 | 106 | 120 | 97 / 49 / 100 % | −3 % [−5 ; −1] | −12 % [−13 ; −10] |
| 11 à 15 | 104 | 91 | 117 | 74 / 18 / 100 % | −13 % [−14 ; −12] | −22 % [−24 ; −21] |
| 16 à 20 | 104 | 95 | 118 | 79 / 29 / 100 % | −9 % [−11 ; −8] | −19 % [−21 ; −18] |
| **Campagne** | **107** | **98** | **115** | **86 / 40 / 96 %** | **−8 % [−9 ; −7]** | **−14 % [−15 ; −13]** |

L'écart de force paraît modeste, mais il suffit à perdre : les missions sont réglées pour que la meilleure armée gagne avec une marge, et le chaman tombe juste sous la barre. Démolition est aussi devant Fureur, d'environ 8 %.

## D'où vient l'écart

**Pas de l'unité.** Sans talents ni bonus (5 missions, 30 tirages), l'armée du chaman est la plus forte des trois : +7 % sur Fureur, +16 % sur Démolition. Les talents renversent l'ordre : ils ajoutent 44 % de force au chaman, 67 % à Fureur et 88 % à Démolition. Les bonus de vague l'aident moins aussi (12 %, contre 20 % pour les deux autres).

**Pas de la campagne.** Sans affixe, sans renforts et avec les PV de base, l'écart reste le même (−10 % et −17 % ; −10 % et −16 % en jeu réel, mêmes missions).

**C'est le second exemplaire de l'unité** (relevé indicatif : 5 missions, 2 tirages) :

| Arbre | Une seule unité de l'arbre | Deux unités de l'arbre | Gain |
| --- | --- | --- | --- |
| Fureur de guerre | 80 | 99 | +24 % |
| Voie des maléfices | 85 | 90 | +5 % |
| Démolition | 86 | 107 | +24 % |

Un arbre ne renforce que son unité : il rapporte donc surtout à qui en aligne deux. Les 150 or de départ paient deux haches ou deux sapeurs, mais pas deux chamans : le second arrive au mieux à la vague 3, et souvent trop tard. Exemple à la mission 65 (six tirages, PV ennemis à 108 %) : l'armée du chaman perd 10 à 12 PV à la vague 2, contre 0 à 4 pour les deux autres, et cinq parties sur six sont perdues avant la vague 5.

**Pourquoi le test de parité ne voit rien** (175, 179 et 189, donc équilibré) : il joue un seul exemplaire de chaque unité, le cas où les arbres se valent.

## Réglage appliqué

Réglage de prototype, accepté par le porteur. Les facteurs de l'arbre (`TREE_SCALE`) passent de **1,15 / 1,0 à 2,0 / 1,2** (premiers talents / derniers talents). Exemples de valeurs affichées :

| Talent | Jusqu'à la v0.343 | v0.344 |
| --- | --- | --- |
| Rituels (5 rangs) | +3,4 % par rang | +6 % par rang |
| Choc initial | +9,2 % | +16 % |
| Usure | +17,2 % | +30 % |
| Pacte des esprits | +8 % | +9,6 % |
| Voix des ancêtres | +12 % et +16 % | +14,4 % et +19,2 % |
| Arbre complet, tirs directs | +77 % | +114 % |
| Arbre complet, malédictions | +97 % | +138 % |
| Arbre complet, portée | +1,23 | +1,61 (Démolition : +1,60) |

Contrôle sur les 20 missions, avec 12 tirages qui n'ont pas servi à choisir le réglage :

| Chapitres | Fureur | Maléfices, avant → après | Démolition | Parties gagnées par le chaman |
| --- | --- | --- | --- | --- |
| 1 à 3 | 114 | 114 → 120 | 112 | 100 → 100 % |
| 4 à 7 | 106 | 96 → 108 | 110 | 29 → 88 % |
| 8 à 10 | 110 | 107 → 123 | 120 | 44 → 100 % |
| 11 à 15 | 104 | 91 → 105 | 117 | 15 → 68 % |
| 16 à 20 | 105 | 95 → 111 | 117 | 27 → 95 % |
| **Campagne** | **107** | **98 → 112** | **115** | **38 → 88 %** |

Le chaman finit à +4 % [+3 ; +6] de Fureur et à −3 % [−4 ; −2] de Démolition.

**Ce qui reste imparfait**
- Missions 95 et 155 : le chaman y devient le meilleur arbre et augmente la force de la meilleure armée de 13 % et 9 %. Voir le recalibrage ci-dessous.
- Mission 135 : il n'y gagne toujours aucune partie (force 94).
- Démolition garde son avance sur les deux autres aux chapitres 11 à 20.

**Autres réglages essayés** (6 missions, 8 tirages) : renforcer surtout les derniers talents (1,15 / 1,8) aide moins aux chapitres 4 à 7, où peu sont débloqués, et allonge beaucoup la portée. Un réglage plus prudent (1,7 / 1,3) amène le chaman au niveau de Fureur, mais plus loin de Démolition.

**Écarté sans mesure : baisser le prix du chaman.** Le prix concerne tous les joueurs de la Horde, et le chaman fait partie de l'armée qui sert à régler les missions : il faudrait revoir les PV de toute la campagne.

## Effet mesuré sur la difficulté

PV de forteresse restants de la meilleure armée de la Horde (cible : 40 à 70 %). Repérage des 200 missions sur 6 tirages, puis 30 tirages pour celles que le réglage déplace (97 à 98 % de l'effet total).

| Mode | Missions à 30 tirages | Meilleure armée, avant → après | Arbre du chaman | Au-dessus de 70 % |
| --- | --- | --- | --- | --- |
| Normal | 80 | 66 → 74 % | 26 → 61 % | 22 → 42 |
| Héroïque | 58 | 53 → 61 % | 8 → 42 % | 1 → 10 |

Ce sont les valeurs **avant recalibrage**. Une remarque pour la suite : la difficulté monte par paliers. Un point de coefficient de plus peut coûter 40 points de PV à un arbre (mission 109 : le chaman passe de 92 à 49 % entre 116 et 117).

## Recalibrage des PV ennemis

Demandé par le porteur le 25 décembre 2026 (« Oui, applique », puis « Oui, continue »). Valeurs choisies par Claude Code : réglages de prototype à confirmer.

**Règle suivie.** La plus petite hausse qui ramène la meilleure armée vers 70 %, à deux conditions : un deuxième arbre finit encore avec au moins 35 % de ses PV, et l'armée de référence des tests gagne toujours. Sinon, la mission garde ses PV : la durcir pénaliserait surtout Fureur et Démolition.

| | Avant le réglage | Chaman renforcé seul | PV recalibrés et sprinters |
| --- | --- | --- | --- |
| **Normal** (80 missions, 30 tirages) : meilleure armée | 66 % | 74 % | 69 % |
| Chaman / Fureur / Démolition | 26 / 47 / 46 % | 61 / 47 / 46 % | 54 / 43 / 43 % |
| Missions au-dessus de la cible | 22 | 39 | 16 |
| **Héroïque** (58 missions, 30 tirages) : meilleure armée | 53 % | 61 % | 59 % |
| Chaman / Fureur / Démolition | 8 / 34 / 47 % | 42 / 34 / 47 % | 40 / 32 / 46 % |
| Missions au-dessus de la cible | 1 | 10 | 3 |

Une mission compte au-dessus de la cible à partir de 70,5 % ; les missions 14, 43 et 182, à 70 %, ne changent pas.

- **Normal, 19 missions relevées** (coefficient) : 4 (117 → 119), 13 (115 → 120), 24 (114 → 118), 25 (100 → 104), 26 (109 → 110), 32 (102 → 105), 57 (107 → 109), 62 (115 → 118), 86 (100 → 103), 97 (100 → 107), 109 (111 → 117), 112 (123 → 125), 115 (140 → 143), 118 (100 → 104), 119 (106 → 112), 149 (104 → 111), 161 (147 → 149), 165 (139 → 146), 198 (121 → 122). Toutes finissent entre 55 et 70 %, sauf la 62 (75 %).
- **Héroïque, 5 missions relevées** de 2 à 5 % de PV : 27, 34, 37, 92, 191. Elles finissent entre 64 et 71 %, sauf la 37 (75 %). Pour les missions à sprinters, voir plus bas.
- **L'Héroïque des 19 missions du Normal garde ses PV** (à 1 % près), sauf la 109 (+5 %, de 58 à 45 %) et la 161 (+1 %, 54 %), déjà au plancher de 105 % du Normal.
- **Armée de référence** : elle perdait les missions 36 et 37 dès un point de plus, et la 62 au-delà de 118. Les deux premières gardent donc leurs PV.

**Restent au-dessus de la cible en Normal** (avant le réglage → maintenant) :
- sorties à cause du chaman : 37 (67 → 82), 62 (67 → 75) ;
- déjà au-dessus avant, et montées d'au moins 3 points : 9 (79 → 88), 10 (84 → 91), 19 (82 → 87), 30 (80 → 89), 36 (73 → 79), 72 (73 → 78), 91 (71 → 88), 155 (78 → 90) ;
- déjà au-dessus avant, presque inchangées : 8, 16, 85, 92, 151, 192.

En Héroïque : 37 (75), 92 (71) et 155 (78, contre 74 avant).

## Sprinters en renfort dans cinq missions

**Décision du porteur, 26 décembre 2026 (« Oui, ajoute-les »).** C'est la méthode qu'il avait demandée en v0.252 et v0.256 pour les missions que les PV ne règlent pas. Les sprinters, rapides et peu résistants, gênent surtout le chaman. Renforts aux vagues 3, 5 et 7, pour la Horde seulement. Quantités : réglages de prototype à confirmer.

| Mission (Normal) | Sprinters par vague | Meilleure armée | Chaman | Fureur | Démolition |
| --- | --- | --- | --- | --- | --- |
| 56 | 11 | 89 → 68 % | 88 → 64 | 59 → 56 | 47 → 36 |
| 95 | 17 | 100 → 68 % | 100 → 63 | 78 → 55 | 81 → 55 |
| 101 | 11 | 95 → 70 % | 95 → 70 | 62 → 41 | 44 → 12 |
| 128 | 5 | 89 → 65 % | 88 → 57 | 28 → 14 | 71 → 59 |
| 142 | 14 | 100 → 67 % | 100 → 67 | 42 → 10 | 68 → 41 |

La proposition donnait 16 sprinters à la 95, qui restait à 74 % ; elle en reçoit 17.

L'Héroïque reçoit les mêmes sprinters. Sans correction, les missions 56 et 95 devenaient beaucoup trop dures (17 et 28 %) ; leurs PV héroïques baissent donc, comme ceux de la 142.

| Mission (Héroïque) | Coefficient héroïque, v0.343 → v0.344 | Meilleure armée | Chaman | Fureur | Démolition |
| --- | --- | --- | --- | --- | --- |
| 56 | 163 → 138 | 60 % | 18 | 56 | 52 |
| 95 | 134 → 118 | 61 % | 56 | 38 | 42 |
| 101 | 105 (inchangé) | 52 % | 50 | 10 | 14 |
| 128 | 121 (inchangé) | 56 % | 50 | 21 | 44 |
| 142 | 123 → 113 | 63 % | 53 | 18 | 45 |

30 tirages. L'armée de référence gagne les cinq missions dans les suites de chapitre. Contrôle : 120 marges rejouées avec le catalogue du jeu, toutes identiques aux essais. Les missions 30 et 155 répondraient aussi aux sprinters (10 sprinters : 70 % ; 8 sprinters : 63 % sur 12 tirages) ; elles ne sont pas changées.

**Point faible** : en Normal, un seul autre arbre que celui du chaman reste à l'aise aux missions 101 (Fureur), 128 et 142 (Démolition). À la 101 héroïque, ni Fureur ni Démolition ne suit (10 et 14 %) ; elles y étaient déjà faibles avant ces changements (20 et 22 %).

Données et scripts : `design/essais/equilibre_bonus/v344/` (`marges.py` mesure, `coefs.py` compare les réglages essayés, `bilan.py` refait le tableau ci-dessus).

## Limites

- Une mission par chapitre, unités de base, trois défenseurs, emplacements fixes, première carte de bonus, mode Normal.
- Le réglage renforce aussi le Brûleur de cendres et le Chaman des marais (boutique), de la même famille : effet non mesuré.
- Non mesurés avec le réglage : six défenseurs. Les 120 missions que le repérage n'a presque pas déplacées en Normal (142 en Héroïque) n'ont eu que 6 tirages : elles ne sont pas jugées ici.
- L'arbre du mage (Alliance) coûte aussi 100 or par unité et paraît faible au chapitre 7 (35 %). Le test de parité à une et deux unités le trouve pourtant équilibré ; la cause n'est pas établie.

Données et scripts : `design/essais/equilibre_bonus/v343_arbres/`. `banc.py` mesure les arbres du jeu, `essai.py` essaie un réglage sur une copie ; `essai_sans_affixe.txt` a été obtenu avec `MODE=4`, `essai_nu.txt` avec `MODE=44`.
