# Intégration des visuels validés (v0.265)

**Statut.** Branchement par Claude Code de lots de Codex que le porteur a validés le 28 novembre 2026. Le dessin revient à Codex ; le rendu, les événements et les contrôles reviennent à Claude Code. Les réglages sont ceux des fiches de Codex. Aucune règle de combat ne change.

| Lot | Validation | Fiche de Codex |
| --- | --- | --- |
| Cor d'alarme | premier jet `1ceb2750`, consigné dans `100f39b0`. La lisibilité des boucliers en groupe reste à affiner. | `Visuels_Cor_Alarme.md` |
| Pictogrammes et aura des champions | `d7a5ed24`, consigné dans `d99f4499` | `Visuels_Champions_Heroiques.md` |
| Bouquetin des crêtes | silhouette `f3c95498` (`99f8ef48`), marche `6b9c4c9b` (`dfcf09fd`), charge `3fd547c7` (`4de1eed8`), élimination `9ce24ce7` (`4fab96a7`) | `Visuels_Bouquetin_Cretes.md` |

**Restent sur `art/codex`, en attente de l'avis du porteur :**
- les Courants ascendants (`e7a44e57`) ;
- les poses fixes du Golem et de la Braise (`419f6446`).

Ces commits n'ont pas été fusionnés : les lots validés ont été repris un par un.

## Cor d'alarme (Citadelle, missions 81 à 100, et rappels de l'Héroïque)

| Moment | Planche `effect.alarm` | Rendu |
| --- | --- | --- |
| Annonce (3 s) | `warning`, en progression | Cor dans le bandeau, à la place du triangle d'alerte. Échelle 0,44, décalage (−1 ; +1). |
| Impulsion | `spawn`, 0,55 s | Ondes autour du cor, dernière pose tenue jusqu'à la fin du bandeau. |
| Application | `level_up`, 0,40 s | Éclat sur chaque ennemi protégé, suivi par son identifiant (position de l'événement en repli). |
| Bouclier | `idle`, 18 images par seconde | Bouclier à facettes tant que la réserve tient, ancré aux pieds, à l'échelle de l'ennemi. |
| Rupture | `death`, 0,27 s | Éclats dès que l'absorption épuise la réserve, y compris après une explosion. |

- **Dans les groupes**, le bouclier et l'éclat s'atténuent quand le voisin le plus proche à l'écran est entre 46 et 15 px. L'opacité passe de 0,94 à 0,42, et l'échelle de 1 à 0,80.
- **La jauge dorée** du bouclier passe à 4 px au-dessus des PV.
- **Hors des missions au cor**, le bouclier du champion Bouclier garde son anneau provisoire.
- **Moteur** (`valley_model.gd`) :
  - l'événement visuel du cor porte l'identifiant de l'ennemi ;
  - un bouclier épuisé produit un événement `shield_break` (`_break_shield`).

  Ces événements servent seulement au rendu.

## Pictogrammes et aura des champions (Héroïque)

- **Pictogrammes.** La planche `assets/effects/champions/traits.png` compte douze cellules de 11 × 11 px, au pas de 12 px, dans l'ordre de `Champions.TRAITS`.
  - Ils sont dessinés à taille native à gauche des PV, avec une origine arrondie au pixel, espacés de 11 px.
  - La pastille et sa lettre restent pour un trait inconnu.
- **Aura.** `assets/effects/champions/aura.png` est un anneau segmenté blanc, teint de la couleur du premier trait.
  - Il est dessiné au sol en 44 × 19,8 px avant l'échelle de l'ennemi, et pulse en temps de combat.
  - Un second trait ajoute le même anneau à 77 % de la taille, dans sa couleur.

## Bouquetin des crêtes (Ardoises, missions 31 à 40, et rappels de l'Héroïque)

- **Silhouette fixe.** `assets/enemies/rosters/bouquetin_des_cretes_v001.png`, cadre 526 × 560, ancre (154 ; 560), hauteur 36,9 px. La teinte provisoire est retirée.
- **Marche.** `assets/animations/enemy.neutral.ibex/` contient deux planches de 60 images (`walk`, `walk_up`) :
  - cadre 132 × 118, ancre (50 ; 106), hauteur 51 px ;
  - foulée de 16 px en mode distance ;
  - inclinaison de 13,3° le long de la route, comme l'Ours et la Tortue.
- **Charge.** `assets/animations/enemy.neutral.ibex.charge_1` à `_4` : quatre degrés de posture, avec les réglages de la marche.
  - Pendant la charge du Bouquetin (2 s à +70 % de vitesse), l'effort monte en 0,28 s, puis redescend pendant les 0,33 dernières secondes, avec une interpolation douce. Le degré le plus proche est dessiné.
  - Une autre accélération, comme celle du champion Galvanisant, ne déclenche pas la posture de charge.
- **Élimination.** La silhouette garde sa dernière posture, y compris en charge, et s'efface en 0,15 s.
  - Une bouffée de poussière la remplace : planche `effect.ibex_elimination/death`, 15 images sur 0,25 s, échelle 0,77.
  - Comme l'éclat de la Garnison, la bouffée est partagée par les éliminations proches (moins de 43 px et 45 ms, +14 % par ennemi jusqu'à trois).
  - Elle remplace les particules génériques. L'événement d'élimination d'un Bouquetin en charge garde le début et la fin de son bonus de vitesse, pour figer le bon degré de posture.
- Les planches de marche, de charge et d'élimination ont été copiées depuis `design/essais/bouquetin_marche_v0263/`, `bouquetin_charge_v0264/` et `bouquetin_elimination_v0264/`, comme le prévoyait la fiche de Codex.

## Paquet

- **Planches d'animation** : incluses telles quelles (`assets/animations/*`).
- **Pictogrammes, aura et silhouette du Bouquetin** : déclarés dans les trois listes d'export.
- **Fichiers `.import`** : générés pour toutes les nouvelles images.

## Contrôles

- **Tests :**
  - `test_biome_affixes.gd` : identifiant de l'ennemi sur l'éclat, rupture, planches chargées dans une mission au cor seulement, bandeau identifié, atténuation dans les groupes ;
  - `test_champions.gd` : dimensions des deux textures ;
  - `test_animation_library.gd` : marche et quatre degrés de charge du Bouquetin, calcul de l'effort, poussière d'élimination, posture de charge figée ;
  - `test_biome_attackers.gd` : silhouette sans teinte.
- **Captures en combat**, depuis les sources puis le jeu exporté (bureau caché) :
  - Cor d'alarme sur les missions 92 (Horde) et 84 (Alliance) : annonce, impulsion, boucliers, groupes ;
  - champions de la mission 191 en Héroïque : pictogrammes, aura, cor rappelé ;
  - Bouquetin de la mission 31 dans les deux factions : marche inclinée, tête basse en charge (séquences au dixième de seconde).
  - L'élimination du Bouquetin n'a pas été saisie dans les captures : les éliminations tombent à des instants imprévisibles et la poussière ne dure que 0,25 s. Ses réglages suivent la fiche de Codex et sont couverts par les tests.

## Limites

- La lisibilité des boucliers dans les groupes très serrés reste faible, comme le porteur l'a relevé ; Codex doit l'affiner.
- L'aura d'un champion caché derrière un défenseur se voit peu, puisqu'elle est au sol.
- Les Courants ascendants et les poses du Golem et de la Braise attendent l'avis du porteur.
