# Horaires par entrée, noms des défenseurs et Sceau des anciens (v0.322)

**Statut.** Le porteur a accepté pour le prototype, le 10 décembre 2026, quatre maquettes de Codex (branche `art/codex`, essais sur la v0.320) :
- **Horaires par entrée** dans la prévision de la vague : commit `f58451d1`, fiche `Visuels_Horaires_Par_Entree_v0320.md` ;
- **Noms des défenseurs** dans le détail des offres : commit `1671ac6e`, fiche `Visuels_Noms_Defenseurs_Offres_v0320.md` ;
- **Sceau des anciens près du panneau du boss** : commit `5516b622`, fiche `Visuels_Sceau_Panneau_Boss_v0320.md` ;
- **Sceau des anciens dans la fiche de l'offre H-04** : commit `450658d4`, fiche `Visuels_Sceau_Fiche_Offre_v0320.md`.

L'audit de la boîte de Codex du 11 décembre 2026 a relevé que ces quatre maquettes n'étaient pas encore branchées. Le porteur a demandé de les brancher en v0.322 (« Oui, v0.322 »).

**Aucune règle ni valeur de jeu ne change.** Les repères lisent la partie sans la modifier :
- horaires d'apparition et trajets des ennemis, tels que la prévision les calcule déjà ;
- rappels de la mission, PV à l'apparition et facteur du Sceau des anciens, gain de dégâts, avec les règles actuelles et celles d'avant la v0.261.

Les libellés, couleurs et tailles sont ceux des ateliers de Codex : habillage de prototype à confirmer.

## Horaires par entrée (f58451d1)

![Prévision de la vague en v0.321 et en v0.322 : cartouche d'une entrée survolé, puce survolée](essais/reperes_v0322/Horaires_par_entree.png)

Dès que la prévision a deux groupes et deux entrées, chaque ligne a sa piste d'apparition (v0.311). Au survol d'une entrée, la piste montre quand cette entrée lâche chaque ennemi :
- **puce survolée** (« Entrée 2 · 3 ») : la piste de sa seule ligne ;
- **cartouche d'entrée survolé sur le plateau** : les pistes de toutes les lignes.

Sur une piste concernée, le trait du groupe s'assombrit de 70 % vers le fond de piste (`2d4740`). Chaque apparition par cette entrée prend un repère de 3 × 4 px, à la couleur de l'entrée, posé sur la même échelle que la première et la dernière apparition. Un groupe qui n'emprunte pas l'entrée garde le trait assombri seul.

Le survol simple d'une ligne, hors de ses puces, ne change pas les pistes. Rien ne change non plus avec une seule entrée ou un seul groupe. Les horaires suivent la planification et l'affectation des trajets de la prévision, renforts, rappels et éboulements compris.

## Noms des défenseurs (1671ac6e)

![Détail d'une offre en v0.321 et en v0.322 : Pyromancien humain, Chef de guerre vétéran](essais/reperes_v0322/Noms_defenseurs.png)

Dans les lignes des défenseurs du détail des offres, le nom dispose de 194 px à x = 56, au lieu de 149 px. Les valeurs commencent à x = 258, au pas de 144 px, avec 140 px utiles par colonne. Les cinq colonnes, les rangées et les hauteurs ne changent pas.

Les sept noms qui passaient sur deux lignes tiennent maintenant sur une seule : Pyromancien humain, Lanceur de javeline troll, Mage de la foudre humain, Lanceur de masse orc, Éclaireur-observateur, Marchand mercenaire, Chef de guerre vétéran. Le plus long fait 191 px. Un nom plus long que 194 px passerait encore à la ligne.

## Sceau des anciens près du panneau du boss (5516b622)

![En-tête de la mission en v0.321 et en v0.322, sous le Sceau des anciens : missions 142 et 158 en Héroïque](essais/reperes_v0322/Sceau_panneau_boss.png)

Sous le Sceau des anciens, le cadre du rappel affiche le sceau et « Scellé ». Les cadres s'arrêtent 8 px avant le panneau du boss (v0.312). Quand le cadre complet ne tient pas, il perd « Rappel · » et garde le nom de l'affixe, les deux pictogrammes et « Scellé ». Jusqu'ici, c'était « Scellé » qui disparaissait.

C'est le cas en Héroïque, dans les deux factions, pour les missions 142, 145, 148, 149, 152, 155, 156 et 158. Si le cadre ne tenait toujours pas sans « Rappel · », le sceau resterait seul, comme avant ; aucune mission n'en arrive là. L'infobulle du cadre ne change pas.

## Sceau des anciens dans la fiche de l'offre H-04 (450658d4)

![Détail de l'offre H-04 en v0.321 et en v0.322 : deux rappels, attaquant seul, affixe seul, règles d'avant la v0.261](essais/reperes_v0322/Sceau_fiche_offre.png)

Le détail de l'offre H-04 remplace « Avec votre défense actuelle » par « Effets du Sceau sur la mission ». Il montre, de gauche à droite, jusqu'à trois cadres de 307 × 115 px au pas de 326 px :

| Cadre | Pictogramme | Titre | Résultat | Précision |
| --- | --- | --- | --- | --- |
| Affixe rappelé | celui de l'affixe | nom de l'affixe | « Affixe rappelé annulé » | — |
| Attaquant rappelé | portrait de l'ennemi | nom de l'ennemi | « 181 → 73 PV » (Horde, mission 113) | « Attaquant rappelé · PV avant mutation » |
| Vos défenseurs | `degats_24` | « Vos défenseurs » | « +15 % aux dégâts » | « Dès le choix » |

- **Seuls les cadres utiles s'affichent.** Une mission peut n'avoir qu'un rappel d'attaquant (31) ou qu'un rappel d'affixe (32) : les cadres suivants se décalent alors vers la gauche. Avec les règles d'avant la v0.261, le Sceau ne donne aucun gain de dégâts : le cadre des défenseurs disparaît.
- **PV de l'attaquant rappelé** : ses PV à l'apparition dans cette mission, puis multipliés par le facteur du Sceau (×0,4, ou ×0,6 avec les règles d'avant la v0.261). Le calcul garde sa précision ; seul l'affichage arrondit à l'entier. « Avant mutation » rappelle que les champions mutants de l'Héroïque reçoivent leurs PV supplémentaires ensuite.
- **Affixe du biome** : sous les cadres, son pictogramme et « Tempête de sable · Affixe du biome toujours actif », en 15 px.
- **Lignes des défenseurs** dont les dégâts changent : 169 px sous le haut de la fiche, ou 130 px sans affixe du biome. Sans défenseur concerné, la fiche s'arrête aux cadres : la description de l'offre est déjà écrite au-dessus.

Les cadres des ateliers de Codex ont des pictogrammes de 32 px, un titre en 16 px (`d4c195`), un résultat en 18 px (`d8e8cc`) et une précision en 14 px (`b1c5b9`). Le fond est `1d3028`, le bord `60765b`, les coins font 4 px.

## Code

- **`forecast_marks.gd`** : `entry_times` relève les horaires de chaque groupe par entrée, avec la même planification et la même affectation des trajets que `forecast_for_routes`. La piste (`Track.focus`) assombrit son trait et place ses repères ; `place` les cache au repos.
- **`main.gd`** : `_update_wave_forecast` garde ces horaires avec la prévision (`forecast_times`) et passe le cartouche survolé à `_focus_forecast_chips`. Celle-ci applique les horaires à la ligne de la puce, ou à toutes les lignes depuis le plateau.
- **`offer_sheet.gd`** : nouvelles mesures des lignes (`ROW_NAME`, `METRIC_X`, `METRIC_STEP`, `METRIC_WIDTH`, `METRIC_VALUE_WIDTH`). La fiche du Sceau se place au-dessus des lignes des défenseurs, avec 196 px au moins.
- **`mission_marks.gd`** : `affix_cards` retire « Rappel · » avant « Scellé ».
- **Nouveau `offer_seal.gd`** : valeurs (`facts`) et dessin (`draw`) de la fiche du Sceau. Il est déclaré dans les trois listes d'export, et `offer_cartouches.gd` lui transmet l'offre H-04.
- **Tests** :
  - nouveau `test_mock_ups_v322.gd` ;
  - `test_offer_sheet_v313.gd` attend les nouvelles mesures des lignes et la fiche du Sceau ;
  - `test_mission_marks_v312.gd` attend « Rappel · » retiré avant « Scellé ».

## Écarts avec les maquettes et limites

- **Lignes des défenseurs dans la fiche du Sceau** : la maquette du Sceau date d'avant celle des noms. Dans la fiche H-04, les valeurs des défenseurs suivent donc les nouvelles mesures (x = 258), pas celles de la maquette du Sceau (x = 211). Le reste de la fiche est identique au pixel près.
- **Pictogramme des dégâts** : l'atelier agrandit `degats_24` à 32 px. Le jeu fait de même, pour rester fidèle à la maquette acceptée. Un `degats_32` existe ; le choix revient à Codex.
- **Description de l'offre avec les règles d'avant la v0.261** : en haut du détail, la description garde le texte actuel (« 60 % de PV en moins », « +15 % de dégâts »), alors que ces règles donnent ×0,6 et aucun gain. Ce décalage existait déjà ; il ne concerne que les parties commencées avant la v0.261. La fiche du Sceau, elle, montre les valeurs de ces règles.
- **Plusieurs attaquants rappelés** : la campagne n'en rappelle jamais qu'un type par mission. Si une mission en rappelait deux, seul le premier aurait son cadre.
- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.

## Contrôles

- Régression complète : 207 suites sur 207, 2 131 463 contrôles Godot, 17 tests Python.
- **Nouveau test `test_mock_ups_v322.gd`** (40 025 contrôles), dans les deux factions :
  - **horaires** : les 200 missions en Normal et en Héroïque, chaque vague, comparées à la prévision (nombre, premier et dernier horaire, ordre, entrées) ; survol des lignes, des puces et des cartouches du plateau pour les missions 197 (vague 7, Héroïque) et 131 (vague 3), aux vitesses 1 et 2 ; retour au repos ; partie inchangée ; une seule entrée et un seul groupe ;
  - **noms** : chaque défenseur de la faction aux niveaux 1 et 4, dans chaque offre qui le concerne, comme l'atelier de Codex ;
  - **Sceau près du boss** : les 280 scènes de l'atelier, dont les 16 compactes (huit missions, deux factions), et l'en-tête des missions 142 et 158 à l'arrivée du boss ;
  - **fiche du Sceau** : valeurs des missions 21 à 200 avec les règles actuelles et d'avant la v0.261, comparées aux PV donnés par le moteur à l'apparition et au gain de dégâts du combat ; fiches des missions 31, 32 et 113, sans défenseur concerné, sans affixe du biome ; les autres offres sont inchangées.
- **Suites adaptées** : `test_offer_sheet_v313.gd` (38 414 ; tous les noms du jeu sur une ligne, un nom fictif plus long passe encore à la ligne) et `test_mission_marks_v312.gd` (10 164).
- **Défauts introduits exprès** : 58. Le premier passage en a détecté 56.
  - Le retrait des repères d'un survol à l'autre, sans mise à jour entre deux, n'était pas contrôlé. Il l'est maintenant, et ce défaut est détecté.
  - Le dernier défaut ne peut rien changer en partie : il relève des horaires sur une carte à un seul trajet du réseau, et aucune carte n'en a. Les cartes à une entrée n'ont pas de réseau, les autres en ont au moins deux.
- **Comparaison aux maquettes** : les quatre ateliers de Codex rejoués sur la v0.321, puis avec le jeu branché en vérification seule. Toutes leurs vérifications passent avec les mêmes nombres : 174 horaires et 52 retours au repos, 3 638 valeurs de défenseurs (nom le plus long : 191 px), 280 scènes du Sceau dont 16 compactes, 8 fiches du Sceau.
  - Numéro de version mis à part, 53 images sur 59 sont identiques au pixel près.
  - Les six autres sont les fiches H-04 avec des défenseurs, selon les règles actuelles. Elles ne diffèrent que par les valeurs des défenseurs, à x = 258 (maquette des noms) au lieu de x = 211.
- **Paquet Windows** : 1 050 cas sans erreur, 1 220 contrôles de sources. Sur 1 049 captures comparées à la v0.321 :
  - 487 sont identiques ;
  - 554 ne changent que par le numéro de version ;
  - 2 montrent les nouvelles mesures des lignes des défenseurs dans le détail d'une offre ;
  - 6 ne diffèrent que par une image d'animation d'un ennemi ou du souverain. Cinq d'entre elles variaient déjà entre la v0.320 et la v0.321.
  
  Aucune capture du paquet ne montre le survol d'une entrée ni l'offre H-04 : ces deux repères sont contrôlés par le nouveau test et par les ateliers.
- **Régression visuelle du combat sur le jeu exporté**, sur le bureau caché : 251 captures, aucun écart. Aucune fenêtre du jeu ne s'est ouverte à l'écran.
