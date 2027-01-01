# Les trois arbres de la Horde en fin de campagne — étude v0.347, réglage v0.353

**Statut.** Étude demandée par le porteur le 27 décembre 2026 (« Oui, étudie-le »). Il a choisi le même jour « Fureur et chaman ». **Réglage de la v0.353 (MAJ-216).** Valeurs des talents, PV et renforts : réglages de prototype à confirmer en partie réelle. Parties simulées, pas un avis de jeu.

## Résultat en v0.353

Les quatre talents du sommet (lignes 5 et 6) sont renforcés : Fureur × 1,5, chaman × 2. Démolition et Alliance ne changent pas. Les missions de la Horde sont ensuite recalibrées.

PV de forteresse restants, trois défenseurs. La meilleure armée est celle qui finit le mieux à chaque tirage ; sa cible est de 40 à 70 %.

**Normal, missions 64 à 200, 30 tirages**

| | v0.349 | Talents seuls | Après recalibrage |
| --- | --- | --- | --- |
| Meilleure armée | 64 % | 74 % | 66 % |
| Chaman / Fureur / Démolition | 26 / 30 / 59 % | 51 / 58 / 59 % | 41 / 50 / 49 % |
| Missions où cet arbre est le meilleur (chaman / Fureur / Démolition) | 14 / 11 / 112 | — | 41 / 40 / 56 |
| Démolition seule au-dessus de 40 % | 70 missions | 10 | 12 |
| Moins de deux arbres à 40 % | 74 | 12 | 24 |
| Meilleure armée au-dessus de 70 % | 16 | 96 | 4 |

Aucune mission n'est sous 40 %. Les quatre au-dessus de 70 % : 91, 129 et 193 (72 %), 195 (71 %).

La colonne « Talents seuls » repose sur 10 tirages pour 77 missions, corrigés par comparaison avec les mêmes tirages de la v0.349.

**Héroïque, 200 missions, 30 tirages**

| | Talents seuls | Après recalibrage |
| --- | --- | --- |
| Meilleure armée | 63 % | 61 % |
| Chaman / Fureur / Démolition | 39 / 50 / 46 % | 37 / 47 / 44 % |
| Démolition seule au-dessus de 40 % | 15 missions | 17 |
| Moins de deux arbres à 40 % | 59 | 65 |
| Meilleure armée au-dessus de 70 % | 48 | 21 |
| Meilleure armée sous 40 % | 5 | 2 |

Sur les 43 missions dont les PV ennemis changent, la meilleure armée passe de 75 à 67 %.

La v0.349 n'a été mesurée en Héroïque que sur 50 missions et 10 tirages. Ces tirages sont plus cléments que les 30 : les pourcentages ci-dessous ne se comparent qu'entre eux.

| | v0.349 | v0.353 |
| --- | --- | --- |
| Meilleure armée | 60 % | 67 % |
| Chaman / Fureur / Démolition | 24 / 38 / 55 % | 41 / 53 / 51 % |
| Moins de deux arbres à 40 % | 24 missions | 7 |
| Démolition seule au-dessus de 40 % | 21 | 4 |

**L'Héroïque devient donc un peu plus facile qu'en v0.349** : environ 7 points de plus pour la meilleure armée, contre 2 en Normal. Sa moyenne reste dans la cible.

## Ce qui change

- **Talents** : `TREE_SCALE` prend un troisième facteur, celui du sommet. Les rapports de la v0.344 à la v0.352 se rejouent avec `RULES_V344`. Valeurs affichées plus bas.
- **Normal** : 96 missions, de la 69 à la 199. PV relevés dans 57 et baissés dans une (la 149), sangliers ou éclaireurs elfes ajoutés dans 48 ; dix missions ont les deux. L'armée de référence gagne partout ; sa plus petite marge est de 3 PV, à la mission 91. Détail : `design/essais/equilibre_bonus/v353/table_normal.md`.
- **Héroïque** : 83 coefficients. Quarante baissent seulement pour garder les mêmes PV ennemis quand ceux du Normal montent. Quarante missions sont durcies, trois adoucies (84, 97 et 112). Détail : `table_heroique.md`, même dossier.
- **Vagues denses de sangliers** : 25 ajoutés à la mission 92 (33 à la vague 3), 17 aux missions 95, 101 et 142, 16 à la 149. À juger en jouant.
- **Test de parité** : la Horde joue aussi les missions 80, 110, 140, 170 et 200. Écart entre les arbres : 1,115 pour une limite inchangée de 1,15.

**Règle suivie.** Une mission trop facile est ramenée vers 70 % tant qu'un deuxième arbre garde environ 35 %. En Héroïque, un point de PV peut coûter 15 points de marge. Vingt et une missions restent donc au-dessus de 70 % :

- 1 à 3 points de trop : 16, 24, 32, 34, 42, 43, 53, 59, 61, 95, 123, 125, 173 et 185 ;
- 4 à 8 points : 21, 25, 47 et 71 ;
- nettement trop faciles : 27 (83 %), 37 (87 %) et 49 (82 %). Le chaman y domine ; les durcir ne laisserait que lui.

Deux missions restent sous 40 % : la 183 (34 %) et la 94 (39,9 %). Leur coefficient est déjà au plancher.

## Six défenseurs et unités de boutique

Six défenseurs, 14 missions, 10 tirages, Normal :

| | v0.349 | v0.353 |
| --- | --- | --- |
| Meilleure armée | 69 % | 71 % |
| Chaman / Fureur / Démolition | 20 / 39 / 65 % | 32 / 60 / 58 % |

Armées avec une unité de boutique, 9 missions, 12 tirages, Normal :

| Armée | v0.349 | v0.353 |
| --- | --- | --- |
| Fureur, unités de base | 28 % | 56 % |
| avec Hache en chaîne | 70 % | 85 % |
| avec Lance-épieu | 75 % | 92 % |
| avec Traqueurs | 83 % | 92 % |
| avec Lanceurs doubles | 70 % | 87 % |
| Chaman, unités de base | 20 % | 32 % |
| avec Brûleur de cendres | 23 % | 32 % |
| avec Chaman des marais | 12 % | 27 % |

Les unités de boutique de la Fureur dépassaient déjà la cible en v0.349 et montent encore. Rien n'est réglé ici ; onze d'entre elles sont baissées en v0.356 (`Boutique_Fureur_apres_v0353.md`).

## Puissance face à l'Alliance

Sur les cartes du test de parité, la moyenne des trois arbres de la Horde dépassait celle de l'Alliance de 6 % en v0.347 ; elle la dépasse maintenant d'environ 12 % (mesure de l'étude, non refaite). La règle du 10 novembre 2026 demande la même puissance. Les missions sont réglées faction par faction, donc la difficulté reste comparable.

## Contrôles

- Le jeu rejoue à l'identique les parties mesurées : 96 missions en Normal, 200 en Héroïque.
- Régression de la v0.353 : 218 suites sur 218, 2 275 978 contrôles, 22 tests Python ; défauts volontaires 18 sur 18, quatre témoins verts (`C:/Projet/.tools/copieprof/mutation353_horde.py`).
- Captures : 273 comparées, cinq changées comme prévu (PV du boss aux missions 87, 165 et 195, nombre d'ennemis à la 105), références renouvelées

## Limites

- Unités de base, emplacements fixes, première carte de bonus.
- Démolition faible aux missions 1 à 30 en Normal (26 %) : hors du sujet, non réglée.
- Trois arbres de l'Alliance non mesurés en fin de campagne.
- La cible de 40 à 70 % n'est pas décidée pour six défenseurs.

Données et scripts : `design/essais/equilibre_bonus/v353/`. `reglages.py` contient les valeurs retenues, `applique.py` les écrit dans le catalogue, `bilan_normal.py` et `bilan_hero.py` refont les tableaux, `controle_autres.py` ceux des six défenseurs et de la boutique. Seules les mesures des réglages retenus sont gardées pour l'Héroïque.

---

# Étude de la v0.347 (27 décembre 2026)

Texte de l'étude au moment du choix. « Proposé » désigne la version douce, retenue depuis.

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

## Contrôles de l'étude

- Copie d'essai identique au jeu : 144 parties sur 144, aucun écart avec la v0.347.
- Doses choisies à part (Fureur : 13 missions, six tirages ; chaman : force sur 23 missions, quatre ou cinq tirages), puis mesurées sur 30 tirages : Fureur 29 → 59 % (20 missions), +29 points [+26 ; +32] ; chaman doux 21 → 45 % (26 missions), +24 points [+22 ; +26].
- Six défenseurs, sept missions, huit tirages, **version complète** : chaman 22 → 48 %, Fureur 37 → 63 %, Démolition 61 %, meilleure armée 67 → 79 %.

## Limites de l'étude

- En force pure, la Fureur × 1,5 reste sous la Démolition d'environ 5 % ; à PV restants, elle l'égale. La dose est choisie sur les PV restants, qui servent aussi à régler la difficulté.

Données et scripts : `design/essais/equilibre_bonus/arbres_horde_fin/`. `etat.py` dresse la situation, `analyse.py` la force, `grille.py` les doses, `options.py` compare les réglages. `essai.py` (`v343_arbres/`) fabrique la copie d'essai, `marges.py` (`faciles_horde/`) la joue.
