# Les trois arbres de la Horde sur toute la campagne — v0.343

**Statut.** Mesure demandée par le porteur le 25 décembre 2026 (« Oui, mesure-les »). **Réglage accepté par le porteur le même jour (« Oui, applique »), écrit pour la v0.344 sur la branche `feature/mesure-chapitre-7`, ni fusionné ni publié.** Les PV ennemis ne sont pas encore recalibrés : voir « Effet mesuré sur la difficulté ». Parties simulées, pas un avis de jeu.

## Réponse courte

- **L'arbre du chaman (Voie des maléfices) est nettement plus faible que les deux autres à partir du chapitre 4.** À difficulté normale, il gagne 40 % des parties, contre 86 % pour Fureur de guerre et 96 % pour Démolition.
- **L'unité n'est pas en cause, son arbre non plus pris seul : c'est le second chaman qui coûte trop cher.** Il vaut 100 or, contre 50 pour une hache et 75 pour un sapeur. Avec l'or de départ, on ouvre avec deux haches ou deux sapeurs, jamais avec deux chamans.
- **Proposition : renforcer les talents de l'arbre du chaman**, surtout les premiers. L'arbre se place alors entre les deux autres et gagne 88 % des parties (au lieu de 38 % sur les mêmes tirages).
- **Correction, après mesure des 200 missions** : la difficulté bouge plus que ne le laissait croire l'essai sur 20 missions. En Normal, 20 missions de plus dépassent la cible ; en Héroïque, 9.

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

## Réglage proposé

Prototype à confirmer. Les facteurs de l'arbre (`TREE_SCALE`) passent de **1,15 / 1,0 à 2,0 / 1,2** (premiers talents / derniers talents). Exemples de valeurs affichées :

| Talent | Aujourd'hui | Proposé |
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
- Missions 95 et 155 : le chaman y devient le meilleur arbre et augmente la force de la meilleure armée de 13 % et 9 %. PV ennemis à revoir.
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

- **Normal, sortent de la cible (20)** : 4, 14, 24, 25, 26, 32, 37, 43, 56, 57, 62, 86, 101, 109, 112, 115, 119, 161, 182, 198. **Déjà au-dessus et encore montées (16)** : 9, 10, 13, 19, 30, 36, 72, 91, 95, 97, 118, 128, 142, 149, 155, 165.
- **Héroïque, sortent de la cible (9)** : 27, 34, 37, 92, 95, 101, 128, 142, 191.
- **Hausses essayées en Normal** (+4, +8 et +13 % de PV, 12 tirages) : +4 % ramène une bonne partie de ces missions sous 70 %, mais coûte cher aux deux autres arbres (mission 4 : Fureur de 55 à 22 %). Les missions 95, 101, 142 et 155 restent au-dessus de 70 % même à +13 %.

Données : `design/essais/equilibre_bonus/v344/`.

## Suite prévue

1. Nouveaux facteurs, avec un nouveau jeu de règles pour que les anciens rapports se rejouent à l'identique.
2. Test de parité complété avec deux exemplaires de l'unité, pour qu'il voie ce genre d'écart.
3. Remesure de la difficulté et recalibrage des missions qui sortent de la cible, dont la 95 et la 155.

## Limites

- Une mission par chapitre, unités de base, trois défenseurs, emplacements fixes, première carte de bonus, mode Normal.
- Le réglage renforce aussi le Brûleur de cendres et le Chaman des marais (boutique), de la même famille : effet non mesuré.
- Non mesurés avec le réglage : PV de forteresse restants, six défenseurs, joueur avisé, mode Héroïque.
- L'arbre du mage (Alliance) coûte aussi 100 or par unité et paraît faible au chapitre 7 (35 %). La même cause est probable, sans être vérifiée.

Données et scripts : `design/essais/equilibre_bonus/v343_arbres/`. `banc.py` mesure les arbres du jeu, `essai.py` essaie un réglage sur une copie ; `essai_sans_affixe.txt` a été obtenu avec `MODE=4`, `essai_nu.txt` avec `MODE=44`.
