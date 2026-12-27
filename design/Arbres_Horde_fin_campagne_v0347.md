# Les trois arbres de la Horde en fin de campagne — v0.347

**Statut.** Étude demandée par le porteur le 27 décembre 2026 (« Oui, étudie-le »). **Proposition, non appliquée : le jeu n'a pas changé.** Toutes les valeurs proposées sont des réglages de prototype à confirmer. Parties simulées, pas un avis de jeu.

## Réponse courte

- **L'écart est plus large que les sept missions déjà citées.** De la mission 71 à la 200, la Démolition est seule à finir au-dessus de 40 % des PV de forteresse dans 68 missions sur 130.
- **La cause est l'arbre de talents, pas l'unité.** Sans talents, le sapeur est le plus faible des trois. Ses talents multiplient sa force par 2,4, contre 1,9 pour les deux autres.
- **Proposition : renforcer les quatre talents du sommet** (lignes 5 et 6) de la Fureur (× 1,5) et du chaman (× 2). La Démolition et les autres talents ne changent pas.
- **Prix à payer** : la meilleure armée devient trop forte dans environ trois missions tardives sur quatre. Il faudrait recalibrer les PV ennemis de la Horde.

## Situation actuelle

Normal, 200 missions, 30 tirages, trois défenseurs. PV de forteresse restants avec la meilleure armée de chaque arbre.

| Missions | Chaman | Fureur | Démolition | Démolition seule au-dessus de 40 % |
| --- | --- | --- | --- | --- |
| 1 à 30 | 58 % | 53 % | 26 % | 0 mission |
| 31 à 70 | 40 % | 52 % | 38 % | 2 |
| 71 à 100 | 43 % | 38 % | 56 % | 6 |
| 101 à 150 | 22 % | 32 % | 58 % | 27 |
| 151 à 200 | 21 % | 21 % | 62 % | 35 |

L'inverse existe au début : la Démolition y est la plus faible. Ce n'était pas la question posée ; aucun réglage n'est proposé ici.

## Cause

Force : PV ennemis les plus élevés qu'une armée bat encore, en % des PV du jeu. Moyenne de 13 missions (6 sans talents), quatre tirages.

| Arbre | Sans talents | Avec talents | Multiplié par |
| --- | --- | --- | --- |
| Fureur | 54 | 103 | 1,9 |
| Chaman | 57 | 109 | 1,9 |
| Démolition | 48 | 115 | 2,4 |

Les talents de fin de la Démolition ont un facteur de 1,4 ; ceux de la Fureur, 1,0 ; ceux du chaman, 1,2.

## Trois réglages comparés

Missions 73 à 193, une sur dix (13 missions, 30 tirages, Normal). Les doses viennent d'essais sur d'autres missions ; le choix entre les trois réglages, lui, s'appuie sur ce tableau et le suivant.

| Réglage | Chaman | Fureur | Démolition | Meilleure armée | Missions avec moins de deux arbres à 40 % | Au-dessus de 70 % |
| --- | --- | --- | --- | --- | --- | --- |
| v0.347 | 23 % | 31 % | 60 % | 64 % | 6 | 1 |
| Fureur seule | 23 % | 59 % | 60 % | 71 % | 1 | 7 |
| **Fureur et chaman, version douce (proposée)** | **46 %** | **59 %** | **60 %** | **74 %** | **1** | **10** |
| Fureur et chaman, version complète | 56 % | 59 % | 60 % | 77 % | 1 | 11 |

Héroïque, dix missions, 30 tirages. Tous les talents y sont acquis dès la mission 1.

| Réglage | Chaman | Fureur | Démolition | Meilleure armée | dont missions 5, 16, 31 et 37 |
| --- | --- | --- | --- | --- | --- |
| v0.347 | 22 % | 34 % | 50 % | 57 % | 56 % |
| Fureur seule | 22 % | 53 % | 50 % | 62 % | 62 % |
| **Version douce (proposée)** | **45 %** | **53 %** | **50 %** | **69 %** | **75 %** |
| Version complète | 57 % | 53 % | 50 % | 74 % | 86 % |

- **Pourquoi la version douce** : elle rend le chaman jouable presque partout sans le faire dominer au début de l'Héroïque. La version complète l'y porte à 79 %, contre 43 % pour la Démolition.
- **Ce qu'elle ne règle pas** : en fin de campagne, le chaman reste 15 points derrière la Démolition [11 à 19], contre 38 aujourd'hui. Sa force dépend beaucoup de la carte ; un facteur unique ne peut pas l'égaliser partout.
- **Écarté** : baisser aussi la Démolition. Les arbres se rapprochent, mais ses joueurs perdent de la puissance, et l'armée de référence, qui sert à régler les missions tardives, s'affaiblit.
- **Écarté** : doubler le sommet de la Fureur. Elle dépasse alors les deux autres (80 à 86 %).

## Valeurs affichées, version douce

| Talent (par rang) | v0.347 | Proposé |
| --- | --- | --- |
| Briseur de lignes (Fureur) | +3 % | +4,5 % |
| Tempête de haches | +4 % | +6 % |
| Vigie des Cendres, portée | +0,10 | +0,15 |
| Seigneur des haches | +12 % et +16 % | +18 % et +24 % |
| Maître du choc (chaman) | +3,6 % | +7,2 % |
| Maître des maléfices | +4,8 % | +9,6 % |
| Veille des esprits, portée | +0,12 | +0,24 |
| Voix des ancêtres | +14,4 % et +19,2 % | +28,8 % et +38,4 % |

Pour comparaison, les talents équivalents de la Démolition donnent +4,2 %, +5,6 %, +0,14, puis +16,8 % et +22,4 %.

## Conséquences à accepter

1. **Recalibrer les PV ennemis de la Horde.** Dans l'échantillon, 10 missions tardives sur 13 dépassent 70 % en Normal, et 4 missions sur 10 en Héroïque. Le compte exact demande de mesurer toutes les missions concernées. Le recalibrage réduira aussi la marge de la Démolition.
2. **Test de parité à revoir.** Il compare les arbres à 51 points sur trois cartes du début, et limite l'écart à 1,15. Il donne 1,14 aujourd'hui, 1,08 avec la Fureur seule, 1,18 avec la version douce et 1,24 avec la version complète. Il ne voit pas la fin de campagne ; il faudrait y ajouter des missions tardives, pas seulement élever la limite.
3. **Puissance face à l'Alliance.** Sur ces mêmes cartes, la moyenne des trois arbres de la Horde vaut 218, contre 205 pour l'Alliance (+6 %). Elle passerait à 229 (+12 %). La règle du 10 novembre 2026 demande la même puissance. Les missions sont réglées faction par faction, donc la difficulté peut rester égale ; l'écart de puissance, lui, augmente.

## Contrôles

- Copie d'essai identique au jeu : 144 parties sur 144, aucun écart avec la v0.347.
- Doses choisies à part (Fureur : 13 missions, six tirages ; chaman : force sur 23 missions, quatre ou cinq tirages), puis mesurées sur 30 tirages : Fureur 29 → 59 % (20 missions), +29 points [+26 ; +32] ; chaman doux 21 → 45 % (26 missions), +24 points [+22 ; +26].
- Six défenseurs, sept missions, huit tirages, **version complète** : chaman 22 → 48 %, Fureur 37 → 63 %, Démolition 61 %, meilleure armée 67 → 79 %.

## Limites

- Version douce non mesurée à six défenseurs.
- En force pure, la Fureur × 1,5 reste sous la Démolition d'environ 5 % ; à PV restants, elle l'égale. La dose est choisie sur les PV restants, qui servent aussi à régler la difficulté.
- Unités de boutique des mêmes familles (Brûleur de cendres, Chaman des marais) : elles profiteraient des talents ; effet non mesuré.
- Les trois arbres de l'Alliance ne sont pas mesurés en fin de campagne.
- Équilibre après recalibrage : non mesuré.

Données et scripts : `design/essais/equilibre_bonus/arbres_horde_fin/`. `etat.py` dresse la situation, `analyse.py` la force, `grille.py` les doses, `options.py` compare les réglages. `essai.py` (`v343_arbres/`) fabrique la copie d'essai, `marges.py` (`faciles_horde/`) la joue.
