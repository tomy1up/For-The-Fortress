# Menus de campagne : mission et Héroïque (v0.299)

**Statut.** Quatre maquettes de Codex, acceptées pour le prototype par le porteur le 4 décembre 2026. Branchement demandé par le porteur le 5 décembre 2026 : « Oui, lot 4 ». Première moitié du lot 4 « Menus et campagne » de la revue de lisibilité. La seconde moitié vient en v0.300 : choix de faction, progression, récompenses, biomes, option de boutique et reste des icônes 5B. Lots précédents : écran de mission (v0.295 et v0.296), bonus (v0.297), bilan de partie ([v0.298](Bilan_v0298.md)).

- **Rencontres.** Chaque fiche d'ennemi montre trois repères : ses PV (cœur), les PV qu'il retire à la forteresse par passage (tour) et son effectif (×N). Les PV s'affichent en nombre entier, arrondis au plus proche, selon la décision du porteur du 5 décembre 2026 (« PV entiers », `Visuels_PV_Entiers.md` sur la branche de Codex). Les autres écrans (prévision, inspection, boss, bilan) suivront dans un lot dédié. Sur « Toute la mission », elle indique aussi ses vagues d'apparition : « Vague 4 », « Vagues 4 à 10 » ou « Entre les vagues 4 et 9 ». Sur une vague filtrée, le numéro n'est pas répété. La liste défile à la molette, et chaque filtre la ramène en haut. **Erreur corrigée** (relevée par Codex) : l'écran ne montrait que neuf fiches. Il cachait le dixième type d'ennemi dans 94 vues sur 8 800, toutes en Héroïque sur « Toute la mission ». Exemple : le Maréchal de l'Alliance, boss de la vague 10 de la mission 197 côté Horde.
- **Rappels de l'Héroïque, fiche de mission.** Chaque rappel tient sur une ligne : image (portrait de l'attaquant ou pictogramme de l'affixe), nom et moment (« Vagues 4, 7, 10 », « Décalé de 6 s » ou « Permanent »). Le biome d'origine et la règle s'affichent au survol. **Erreur corrigée** (relevée par Codex) : les Vents contraires rappelés étaient annoncés « décalés de 6 s ». Or ils s'appliquent dès la préparation. Ils sont maintenant annoncés « permanents » sur la fiche de mission, dans l'infobulle de l'affixe en combat et dans le rapport de partie.
- **Fiche du chapitre héroïque.** Chaque bonus débloqué porte ses pictogrammes d'effet du lot 5C, avec sa condition ou sa contrepartie. La mention « NOUVEAU » quitte le titre : un repère « Nouveau » s'aligne à droite de la ligne.
- **Encart héroïque de l'écran de campagne.** Les nouveautés du chapitre deviennent des lignes illustrées : trait, bonus, puis règles en libellé court, avec le détail au survol. La ligne « Chapitre terminé : laurier obtenu » disparaît, car le laurier le montre déjà. Au chapitre 20, une carte présente l'unité héroïque : portrait, nom, puis chapitres réussis sur 20 avec une barre, ou « Débloquée ».

**Aucune règle ni valeur de jeu ne change.** Les nombres affichés viennent des mêmes données qu'avant.

![Rencontres, avant et après](essais/menus_v0299/Rencontres.png)

![Rappels de l'Héroïque, avant et après](essais/menus_v0299/Rappels.png)

![Fiche du chapitre héroïque, avant et après](essais/menus_v0299/Fiche_heroique.png)

![Encart héroïque, avant et après](essais/menus_v0299/Encart_heroique.png)

## Maquettes reprises

| Élément | Lot de Codex | Fiche (branche `art/codex`) |
|---|---|---|
| Fiches et défilement des Rencontres | 6e517f3b | `Visuels_Fiches_Rencontres.md` |
| Lignes des rappels héroïques | 836e4f72 | `Visuels_Fiche_Rappels_Heroiques.md` |
| Pictogrammes de la fiche héroïque | d2fee275 | `Visuels_Bonus_Detail_Heroique.md` |
| Nouveautés et récompense de l'encart | 1e83bd84 | `Visuels_Nouveautes_Encart_Heroique.md` |

Réglages des maquettes :
- **Rencontres.** Fiches de 356 × 140 px au pas de 384 × 152 px, dans une liste de 1 140 × 450 px. Ligne des chiffres à (110, 55), pictogrammes de 16 px.
- **Rappels.** Lignes de 358 × 24 px au pas de 26 px depuis (870, 632), image de 24 × 22 px.
- **Fiche héroïque.** Pictogrammes de 24 px au pas de 30 px à x = 586, pastilles de 16 px décalées de (12, 11). Textes à x = 657, sur 412 px pour un bonus nouveau et 499 px sinon. Repère de 84 × 17 px à x = 1 072.
- **Encart.** Lignes de 166 × 25 px (deux lignes de texte si besoin), espacées de 3 px à partir de 28 px, image de 19 px. Carte de 176 × 69 px, barre de 115 × 3 px, bouton 8 px sous le dernier bloc.

## Écarts avec les maquettes

- **Portraits.** Depuis la v0.295, le jeu affiche des portraits recadrés (maquette acceptée en v0.295). Les maquettes du lot 4 ont été faites sur la v0.294 et montrent le sprite entier. Les lignes des rappels et la carte de l'unité héroïque prennent donc le portrait actuel, par la même fonction que celle des maquettes.
- **PV des Rencontres.** La maquette 6e517f3b montre des décimales (« 134,8 PV ») ; le jeu affiche « 135 PV », selon la décision du porteur sur les PV entiers, prise après la maquette.
- **Perce-armures (H-10), fiche héroïque.** La pastille « Lourds » se pose sur le second effet (dégâts), comme dans la maquette d2fee275. Les offres de bonus de la v0.297 la posent sur le premier (perce-armure). Signalé à Codex.
- **Comparaison zone par zone** avec les captures « après » de Codex, dans les mêmes états : 26 zones comparées, 5 identiques au pixel. 8 diffèrent par le portrait (6 lignes de rappel d'un attaquant, 2 cartes de l'unité héroïque) et 5 par les PV entiers des Rencontres (voir plus haut). Les 8 autres diffèrent sur les bords des pictogrammes : d'un ou deux niveaux de couleur sur 8 à 113 px dans les Rencontres et la fiche, jusqu'à 23 niveaux sur les bords des images de l'encart, réduites de 24 à 19 px (3 zones). Le jeu lit les images importées, les scripts de Codex les PNG bruts ; l'écart est invisible à taille de jeu.

## Défauts trouvés et corrigés pendant le lot

Le nouveau test a relevé deux écarts visibles avec les maquettes, corrigés avant publication :
- les images des lignes de nouveautés mesuraient 24 px au lieu de 19, parce que la taille était posée avant le mode d'étirement ;
- le titre « Nouveautés du chapitre » mesurait 23 px de haut au lieu de 20, ce qui décalait le texte de 1,5 px.

Le repère « Nouveau » de la fiche prend aussi la hauteur de 17 px de la maquette, sans effet visible.

## Limites

- La molette de la liste des Rencontres est essayée sur les écrans de contrôle rendus : la liste descend de 146 px et la dixième fiche est atteinte. Elle ne l'est pas dans la régression : sans fenêtre, la molette n'atteint pas l'interface, et le test descend la liste par le code.
- Vérifié en 1280 × 800 seulement ; pas encore essayé en jeu par le porteur.

## Code

- `mission_scout.gd` : liste défilante, fiches créées à la demande (`_ensure_cards`), ligne des chiffres (`Stats`), PV arrondis à l'entier (au moins 1), `appearances` et `list_height`. Pictogrammes `pv_16` et `forteresse_16` du lot 5C, déjà déclarés dans les listes d'export.
- `heroic_recalls.gd` : `PERMANENT_AFFIXES`, `permanent_affix` et `affix_timing`, utilisés par la fiche de mission, l'infobulle de combat (`main.gd`) et le rapport (`run_report.gd`).
- `campaign_screen.gd` : lignes des rappels (`recall_rows`, `_show_recalls`) et encart (`heroic_news_entries`, `_fill_heroic_news`, `_fill_heroic_reward`, `_layout_heroic_box`).
- `heroic_overview.gd` : pictogrammes et repère « Nouveau » des bonus, libellés courts des règles (`chapter_news_short`).
- `bonus_icons.gd` : `heroic_layout` (disposition de la fiche) et `first_effect` (image d'un bonus dans l'encart).

## Contrôles

- Régression complète : 183 suites sur 183, 1 402 645 contrôles Godot, 17 tests Python. Nouveau test `test_menus_v299.gd` (380 149 contrôles) : réglages des maquettes (tailles, pas, positions, teintes, polices) écrits tels quels dans le test, pour qu'une constante modifiée par erreur soit vue. Rencontres : 8 800 vues (chaque mission des deux factions, en campagne et en Héroïque, sur « Toute la mission » et sur chaque vague), avec PV entiers, dégâts à la forteresse, effectif et vagues d'apparition comparés aux données des vagues, jusqu'à dix fiches par vue (94 vues en ont dix), défilement et retour en haut à chaque filtre sans perdre le focus. Rappels : 400 fiches de mission de l'Héroïque, 560 lignes (image, nom, moment, survol), profil inchangé ; Vents contraires « permanents » sur la fiche, dans l'infobulle de combat et dans le rapport, les autres affixes toujours « décalés de 6 s ». Fiche héroïque : pictogrammes et pastilles des bonus des 20 chapitres dans les deux factions, recalculés à part dans le test, et repère « Nouveau ». Encart : quatre états de profil (nouveau profil dans chaque faction, 13 et 20 chapitres réussis) et carte de l'unité héroïque. Déclarations des pictogrammes dans les trois listes d'export.
- Six tests adaptés à l'affichage nouveau : `test_heroic_overview.gd`, `test_heroic_recalls.gd`, `test_heroic_units.gd`, `test_pictures_v292.gd`, `test_visuals_v274.gd` et `test_readability_v291.gd` (ce dernier laisse passer une image toutes les 20 scènes : sans cela, la file de messages de Godot débordait et le test s'arrêtait).
- **Défauts introduits exprès** : 51, dont 49 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Les deux autres n'ont pas d'effet : taille des étiquettes de chiffres non réimposée (leur police tient déjà dans la case) et pastille de condition posée malgré une contrepartie (aucun bonus de l'Héroïque n'a les deux). Le défaut « pas de retour en haut », d'abord non vu, a fait renforcer le test.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.298 et en v0.299.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 167 contrôles de sources (autant qu'en v0.298 : aucun fichier ajouté), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 502 changent : 491 seulement par le numéro de version affiché, 6 dans les Rencontres (missions 1, 11 et 20, dans les deux factions), 5 par une variation d'animation sans lien avec ce lot (3 à 39 px : fumée, image d'animation).
- Comparaison visuelle sur le jeu exporté : 251 captures sur 251 identiques aux références (elles montrent les défenseurs en combat, pas les menus) ; aucune référence renouvelée.
- Écrans de contrôle rendus à taille de jeu dans les mêmes états que les captures « après » de Codex, dans les deux factions : 26 zones comparées, 5 identiques au pixel, écarts expliqués plus haut. Molette essayée sur les écrans rendus : la liste des Rencontres descend de 146 px. Captures du paquet regardées (Rencontres des missions 1 et 20 dans les deux factions). Planches avant/après dans `design/essais/menus_v0299/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
