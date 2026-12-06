# Signaux de fin de vague : Pacte, réparations, dégâts, intérêts et montées de niveau (v0.307)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, sept maquettes de Codex (branche `art/codex`) :
- **Pacte de sang** : commit `1884ab7b`, fiche `Visuels_Pacte_de_Sang.md` ;
- **Réparations** : commit `20105d43`, fiche `Visuels_Reparations_Forteresse.md` ;
- **Dégâts et réparations sur la même fin de vague** : commit `2861dbc1`, fiche `Visuels_Degats_Et_Reparations.md` ;
- **Intérêts de fin de vague** : commit `9da4013a`, fiche `Visuels_Interets_Fin_Vague.md` ;
- **Forge ardente** : commit `21ce9a4a`, fiche `Visuels_Forge_Ardente.md` ;
- **Promotion et Ascension** : commit `d4392fb3`, fiche `Visuels_Promotion_Ascension.md` ;
- **Vérification conjointe des effets de fin de vague** : commit `b990427b`, fiche `Visuels_Cumul_Fin_Vague.md`.

Branchement demandé le 6 décembre 2026 (« Oui, v0.307 »).

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. Les signaux lisent la partie sans la modifier. Le modèle gagne deux compteurs que le combat ne lit jamais.

## Fin de vague

![Effets simultanés d'une fin de vague, Alliance et Horde, avant et après](essais/signaux_fin_vague_v0307/Fin_de_vague.png)

- **Pacte de sang.**
  - Quand le Pacte baisse le maximum, une pastille « −1 max » de 57 × 20, en 14 px, prend la place du libellé « Forteresse ».
  - Un trait de 2 px souligne le nouveau maximum.
  - Le signal dure 1,05 s, dont 0,28 s de fondu.
  - Rien au minimum de 1 PV maximum.
- **Réparations.**
  - Une pastille verte de 56 × 22 montre l'icône de soin et le gain effectif.
  - Elle se place sous la jauge de la forteresse, centrée à (0, +52) de son centre.
  - Elle remonte de 4 px en 0,75 s et dure 0,95 s, dont 0,28 s de fondu.
  - Les bonus qui se cumulent donnent un seul total.
  - Rien quand la forteresse est déjà à son maximum.
  - Le gain se lit au moment du soin, avant la baisse du maximum par le Pacte : une forteresse à 19/20 affiche « +1 », puis passe à 19/19.
- **Intérêts.**
  - Une pastille ambrée de 40 × 20 montre « +N » en 14 px, à 7 px du solde d'or.
  - Si elle devait toucher le libellé « Or de combat », elle prend sa place le temps du signal.
  - Elle apparaît en 0,1 s et dure 0,95 s, dont 0,28 s de fondu.
  - Le montant est celui du versement, même si un vol d'or change le solde au même instant.
- **Forge ardente.**
  - Un anneau cuivré de 10,5 px, un second anneau de 11 à 16 px et trois étincelles marquent le badge de niveau du défenseur amélioré.
  - Le signal dure 0,8 s, dont 0,28 s de fondu.
  - Il est dessiné juste après le badge, à la profondeur de l'appui au sol du défenseur : une unité plus proche peut le masquer.

## Dégâts et réparations

![Un ou deux passages avec Réparations, avant et après](essais/signaux_fin_vague_v0307/Degats_et_reparations.png)

- **Ce que montre chaque signal.**
  - Le cartouche rouge montre la perte réellement subie aux passages.
  - La pastille verte montre le soin.
  - Le compteur affiche les PV après les deux opérations ; il rougit pendant le cartouche, comme après toute perte.
- **Ce qui changeait.** Avant, le cartouche lisait la baisse nette des PV :
  - un soin qui compensait la perte le faisait disparaître ;
  - à pleine vie, le Pacte faisait apparaître « −1 PV » après un passage sans dégâts.
- **Sans perte, pas de cartouche.** Un passage bloqué sans perte n'en montre pas, pas plus que la seule baisse due au Pacte.

## Promotion et Ascension

![Promotion dans les deux factions, avant et après](essais/signaux_fin_vague_v0307/Promotion.png)

- Au retour sur le plateau, le même anneau marque chaque défenseur que le choix vient d'améliorer.
- Rien pour un défenseur déjà au niveau 3.
- L'animation habituelle de montée de niveau du défenseur (sa planche `level_up`, quand il en a une) est inchangée et se joue aussi, comme dans la maquette. Il en va de même après la Forge ardente : l'animation est sur l'unité, l'anneau sur son badge.

## Moment du signal

- **Plateau visible.** Les signaux se jouent dès que le plateau est visible.
- **Fin de vague suivie d'un choix de bonus.**
  - Le panneau de choix couvre l'écran : les signaux attendent la fermeture du dernier panneau, comme la pastille du maximum en v0.306.
  - Avec un choix qui change aussi le maximum, une seule pastille montre la variation totale, au format de la pastille du choix (13 px). Exemple : le Pacte puis Maçonnerie renforcée donnent « +3 max ».
- **Vitesse et durée.** En vitesse accélérée, les signaux sont les mêmes ; leurs durées restent en temps réel. Le jeu n'a pas de pause (vitesses ×1, ×2 et ×10).
- **Pas de répétition.** Aucun signal n'est rejoué sans nouvelle fin de vague, même après l'ouverture d'un panneau.
- **Nouvelle partie.** Elle efface les signaux en cours ou en attente.

## Code

- **`wave_cues.gd`** (nouveau, déclaré dans les trois listes d'export) :
  - les constantes des maquettes ;
  - la lecture des événements de fin de vague (`read_events`) ;
  - l'anneau de niveau (`ring_marks`, `draw_level_ring`) ;
  - les pastilles `RepairBadge` et `InterestBadge`, qui reprennent tel quel le dessin des ateliers de Codex.
- **`choice_marks.gd`** : `MaxHealthBadge` reçoit une taille de police (13 px après un choix, 14 px pour le Pacte).
- **`main.gd`** :
  - après chaque mise à jour du combat, la lecture des signaux et le cartouche de la perte réelle ;
  - la mise en attente pendant les panneaux de choix (`_queue_wave_cues`, `_play_wave_cues`) ;
  - le relevé des défenseurs promus par un choix ;
  - l'effacement à la remise à zéro.
- **`valley_view.gd`** : les anneaux de niveau (`level_rings`, `ring_levels`), dessinés par `_draw_level_ring` dans `_draw_defender_actor`, juste après le badge.
- **`valley_model.gd`** : deux compteurs en lecture seule, `repaired_total` (gain effectif des réparations) et `pact_cut_total` (PV actuels retirés avec le maximum).

## Écarts avec les maquettes

- **Emplacement de repli des réparations.**
  - Il n'est pas nécessaire aujourd'hui : sur les 200 missions, la forteresse occupe l'une de deux places, et la pastille y tient toujours sous la jauge, dans la zone de carte. Le test le vérifie.
  - Aucun autre signal ne se pose encore à côté de la forteresse ; ceux du passage bloqué et du Dernier souffle viennent ensuite.
- **Fin de vague suivie d'un choix.** Les maquettes ne montrent que des fins de vague sans choix. Les signaux attendent le retour sur le plateau, et la pastille du maximum additionne le Pacte et le choix.
- **Dernier souffle.** Quand la forteresse est sauvée, le cartouche reste celui d'avant : rien. Le signal propre du Dernier souffle est prévu ensuite.

## Contrôles

- Régression complète : 191 suites sur 191, 1 522 956 contrôles Godot, 17 tests Python. Nouveau test `test_wave_end_cues_v307.gd` (1 620 contrôles), qui écrit tels quels les couleurs, tailles, places et durées des maquettes pour qu'une valeur modifiée par erreur soit vue. Les fins de vague passent par le vrai `_process` du jeu, dans les deux factions.
  - **Pacte de sang** : 12/20 → 12/19, 20/20 → 19/19, avec Réparations 12/20 → 14/19, rien au minimum de 1 ni sans le Pacte ; pastille « −1 max » en 14 px, libellé masqué puis rendu, fin à 1,05 s ; aucun cartouche rouge.
  - **Réparations** : gains de +2, +1 et, en Horde, +8 avec les bonus qui se cumulent ; rien à pleine vie ni sans le bonus. Place à (0, +52) du centre de la forteresse, sous les panneaux de l'interface et sous la jauge visible, remontée de 4 px à 0,75 s, fin à 0,95 s. Sur les 200 missions, la pastille tient sous la jauge, dans la zone de carte.
  - **Dégâts et réparations** : un passage (−1 puis +2), deux passages (−2 puis +2), passage bloqué par la Herse (pas de cartouche), sans réparations (−2) ; le cartouche montre la perte réelle et le souverain est touché. Dernier souffle : ni cartouche ni pastille, comme avant.
  - **Intérêts** : +7 sur 78 or, +25 sur 380 or, solde très long (pastille à la place du libellé), rien sous le seuil ni sans le bonus ; place à 7 px du nombre, fin à 0,95 s, libellé rendu. Avec un vol d'or au même instant, la pastille garde le versement.
  - **Forge ardente** : anneau sur le seul défenseur amélioré, rien quand tous sont au niveau 3 ni sans le bonus ; dessiné juste après le badge de ce défenseur, avant les unités plus proches ; éteint à 0,8 s.
  - **Promotion et Ascension** : anneaux sur les défenseurs montés, aucun pour un défenseur déjà au niveau 3, niveau et revente gardés, or inchangé ; avec deux choix dans la même vague, anneau gardé jusqu'au second panneau fermé.
  - **Fin de vague suivie d'un choix** : signaux gardés pendant le panneau, puis joués au retour ; Pacte puis Maçonnerie renforcée : « +3 max » en 13 px ; Pacte puis Herse : « −1 max » en 14 px ; même chose avec deux choix.
  - **Effets simultanés, vitesse, remise à zéro** : Pacte, Réparations, Intérêts et Forge dans la même fin de vague, PV lus avant la baisse du maximum ; mêmes signaux en vitesse ×10 ; rien n'est rejoué sans nouvelle fin de vague ; une nouvelle partie efface les signaux en cours et en attente.
- **Défauts introduits exprès** : 67, tous détectés. Exemples : Pacte en 13 px, pastille de réparation à (0, +48) ou sur la jauge, remontée de 6 px, intérêts collés au nombre ou jamais à la place du libellé, libellé de l'or jamais rendu, anneau de 12 px, vert, aux pieds ou dessiné avant le badge, cartouche sur la baisse nette ou avec la baisse du Pacte, réparation lue sur l'écart des PV, signaux joués panneau ouvert ou perdus au choix, anneau sur tous les défenseurs, rien effacé à la remise à zéro. Un premier passage a montré des gardes sans effet (doublons écartés deux fois, tests de visibilité avant d'arrêter une pastille, redessin au démarrage) : elles ont été retirées, et le test étendu pour que chaque défaut restant soit vu. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses sept ateliers sont rejoués avec le jeu branché, dans les deux factions ; les signaux sont déclenchés par le jeu, puis figés aux âges de ses images. Les 562 zones comparées (70 du Pacte, 64 des réparations, 18 des dégâts et réparations, 64 des intérêts, 34 de la Forge, 184 des effets simultanés, 128 de la Promotion) sont identiques au pixel près à ses images « après ».
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.306 et en v0.307.
- **Paquet Windows vérifié** : 1 050 cas, tous terminés sans erreur, et 1 208 contrôles de sources (un de plus pour `wave_cues.gd`), sur un bureau caché, sans fenêtre sur l'écran du porteur. Sur 1 049 captures, 496 changent :
  - 490 seulement par le numéro de version affiché ;
  - 6 par une variation d'animation sans lien avec ce lot (poussière aux pieds d'ennemis, souverain touché ; 1 à 46 px), comme dans les versions précédentes.
  Aucune capture du paquet ne montre une fin de vague avec ces signaux : ils sont comparés aux images de Codex par ses ateliers rejoués.
- **Comparaison visuelle sur le jeu exporté** : 251 captures sur 251 identiques aux références ; aucune référence renouvelée.
- **Captures regardées** : effets simultanés dans les deux factions, dégâts avec réparations, Promotion. Planches avant/après dans `design/essais/signaux_fin_vague_v0307/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Sur une carte dense, la pastille de réparation peut couvrir une unité placée sous la forteresse pendant 0,95 s.
