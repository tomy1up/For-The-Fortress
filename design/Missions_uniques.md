# Missions uniques — cadre des 200 missions

**Statut.** Demande du porteur, nuit du 1er au 2 janvier 2027. Le principe est décidé. Les règles chiffrées, les noms, les tracés et les vagues ci-dessous sont des **propositions de Claude Code à confirmer** : rien n'est branché dans le jeu, rien n'est simulé.

## Décision du porteur

- Aucune mission ne doit ressembler à une autre.
- La difficulté tient compte de l'équilibrage, du nombre d'emplacements de défense, du nombre d'attaquants et de la forme des champs de bataille.
- Elle suit aussi la progression dans les missions et les chapitres.

## Constat, mesuré sur la v0.355 en Normal

| Critère | Aujourd'hui |
| --- | --- |
| Cartes | 11 à 20 identiques à 1 à 10 (chemins, emplacements, noms). 31 à 39 identiques à 21 à 29. La 40 a le chemin de la 30, avec d'autres emplacements. |
| Chemins à partir de la 41 | Aucun chapitre n'en recopie un autre. Trois paires ont le même chemin : 74 et 87, 125 et 145, 162 et 192. Hors missions 11 à 20 et 31 à 40, 157 paires ont au moins 60 % de chemin commun, symétries comprises. |
| Forteresse | En (17 ; 6) ou (17 ; 5) dans les 200 missions. |
| Entrées | Les 363 entrées sont sur le bord gauche. |
| Emplacements | 6 dans les 200 missions ; `map_definition.gd` refuse un autre nombre. |
| Vagues | Onze listes pour 200 missions. Les cent missions des chapitres impairs partagent la même : 182 attaquants. Chaque chapitre pair a la sienne, commune à ses dix missions. |
| Renforts propres à une mission | Alliance 13 missions, Horde 81. |
| Difficulté visée | La même du début à la fin : la meilleure armée garde 40 à 70 % des PV de la forteresse (MAJ-69, MAJ-79). |

Origine : les dix tracés du chapitre 1 ont été repris au chapitre 2 « pour comparer l'effet des rencontres » (`Gardienne_des_berges_v0102.md`), puis ceux du chapitre 3 au chapitre 4 pour essayer Vents contraires. Aucun accord du porteur sur cette reprise n'a été retrouvé.

## Règles proposées

Chaque mission reçoit une fiche d'identité. Un test refuse deux missions trop proches.

| Critère | Règle proposée |
| --- | --- |
| Chemin | Moins de 60 % de chemin commun avec toute autre mission, symétries comprises. |
| Forteresse et entrées | Les vingt nouvelles cartes les placent librement : au fond, devant, au centre, à gauche ou à droite. |
| Emplacements | De 4 à 8. Peu d'emplacements : chaque place compte. Beaucoup : plusieurs fronts à tenir. |
| Attaquants | De 100 à 340 par partie, 44 au plus par vague (maximum actuel). |
| Or de la partie | 770 à 5 % près hors renforts, comme aujourd'hui : une mission à peu d'attaquants les a plus solides et mieux payés. |
| Rythme | Propre à la mission : marée, départ rapide, peu et lourds, deux fronts, trois assauts… |
| Vagues | Une liste par mission. Deux missions n'ont jamais la même. |
| Nom | Unique. |

Un nouveau type d'ennemi ne paraît pas plus tôt dans une partie qu'aujourd'hui.

## Progression proposée

Les bornes de 40 à 70 % sont conservées, mais la cible descend au fil de la campagne. Elle se resserre dans chaque chapitre, puis le chapitre suivant s'ouvre un peu plus doucement.

| Mission | 1 | 10 | 11 | 20 | 21 | 100 | 101 | 191 | 200 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| PV de forteresse gardés par la meilleure armée | 70 % | 60 % | 69 % | 59 % | 68 % | 51 % | 59 % | 50 % | 40 % |

Les missions 1 à 3 restent faciles pour la prise en main. L'équilibre entre les trois arbres et entre les deux factions garde ses règles. Les PV ennemis servent au réglage final, une fois la carte et les vagues fixées.

## Essai : chapitre 2

![Dix champs de bataille d'essai](essais/missions_uniques/essai_11_20.webp)

| Mission | Nom d'essai | Entrées | Emplacements | Attaquants | Rythme |
| --- | --- | --- | --- | --- | --- |
| 11 | Le Gué des Tortues | 1 | 6 | 219 | Montée régulière |
| 12 | La Spirale Noyée | 1 | 7 | 339 | Marée de loups |
| 13 | L'Escalier des Sangliers | 1 | 5 | 278 | Départ rapide, chemin court |
| 14 | La Lente Avancée | 1 | 4 | 100 | Peu d'ennemis, très solides |
| 15 | Les Deux Rives | 2 | 8 | 189 | Deux fronts opposés |
| 16 | Le Nœud du Gué | 1 | 5 | 134 | Coups de force, chemin qui se recoupe |
| 17 | Voie Courte, Voie Longue | 2 | 6 | 163 | Deux vitesses |
| 18 | L'Îlot Fendu | 1, puis 2 voies | 7 | 261 | Flux et reflux |
| 19 | Le Grand Détour | 1 | 8 | 165 | Trois assauts |
| 20 | Les Remparts Renversés | 2 | 6 | 179 | Crescendo, forteresse au fond |

Ressemblance la plus forte avec une carte actuelle : 56 % (mission 15). Entre deux essais : 34 %. Outil : `prototype/tools/map_forge/missions_uniques.py`.

Ce chapitre introduit les deux entrées dès la mission 15 ; aujourd'hui elles arrivent à la 21.

## Étapes proposées

1. **Chapitre 2 jouable** : règles du moteur, dix cartes, vagues, réglage des deux factions. Le porteur y joue avant d'aller plus loin.
2. **Chapitre 4**, sur le même modèle.
3. **Chapitres 1 et 3, puis 5 à 20** : une liste de vagues, un nombre d'emplacements et une cible par mission. Redessiner les cartes encore trop proches : une cinquantaine au seuil de 60 % (estimation : en redessiner 49 sépare toutes les paires).
4. **Héroïque** : régler de nouveau, chapitre par chapitre, après le Normal.

La progression du joueur (missions réussies, PO, XP, talents) ne change pas. Les anciens rapports gardent leurs cartes et leurs vagues, par de nouveaux identifiants.

## Décors de Codex

Ses décors plein écran sont dessinés autour des chemins actuels. Ceux des missions 11 à 20 et 31 à 40 seront à refaire, puis ceux des cartes redessinées à l'étape 3. Les autres restent valables, avec la forteresse à droite. Pour varier davantage sans tout repeindre, une piste à essayer : retourner une partie de ces paysages en miroir, entrée à droite et forteresse à gauche.

## À faire dans le code

- `map_definition.gd` : accepter 4 à 8 emplacements. Six boucles de `main.gd` et 66 fichiers de tests supposent ou peuvent supposer six emplacements : à relire un par un.
- `valley_view.gd` : `fortress_center` décale la forteresse vers la droite et le bas ; l'adapter au côté d'arrivée.
- `campaign_data.gd` et `campaign_catalogue.gd` : une liste de vagues par mission.
- Nouveau test d'unicité sur les 200 missions.

## Mesurer la difficulté (repères de Dev3, 2 janvier 2027)

- Horde : `design/essais/equilibre_bonus/faciles_horde/marges.gd`, lancé par `lancer.py`, avec `RULES_CURRENT` pour les talents. Alliance : `prototype/tools/faction_study.gd` ; il manque un script équivalent sur 30 tirages.
- Meilleure armée : moyenne des 30 tirages pour chacune des neuf armées, puis la plus haute. Ne pas prendre le maximum à chaque tirage.
- Coût estimé : 270 parties par mission et par faction, environ 25 s sur 12 processus.
- L'ordre d'achat des emplacements (3, 4, puis 2) est fixé dans le script : à définir pour chaque nouvelle carte.
- Les onze unités de boutique baissées en v0.356 sont réglées sur les missions actuelles : à remesurer une fois les cartes et les vagues changées.
