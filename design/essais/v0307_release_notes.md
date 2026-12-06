# Prototype v0.307 — Signaux de fin de vague : Pacte, réparations, dégâts, intérêts et montées de niveau

- **Pacte de sang** : quand le maximum baisse en fin de vague, une pastille « −1 max » remplace un instant le libellé « Forteresse » et un trait souligne le nouveau maximum.
- **Réparations** : une pastille verte montre sous la jauge de la forteresse les PV rendus, avec l'icône de soin. Rien quand la forteresse est déjà au maximum.
- **Dégâts et réparations** : le cartouche rouge montre la perte réellement subie aux passages, même quand les réparations la compensent dans la même fin de vague ; un passage sans perte ou la seule baisse due au Pacte n'en montrent plus.
- **Intérêts** : une pastille ambrée « +N » apparaît à côté du solde d'or, ou à la place du libellé quand le solde est très long.
- **Forge ardente, Promotion et Ascension** : un anneau cuivré et trois étincelles marquent le badge de niveau de chaque défenseur amélioré, à sa profondeur sur le plateau.
- **Moment** : quand la fin de vague ouvre un choix de bonus, les signaux attendent le retour sur le plateau ; avec un choix qui change aussi le maximum, une seule pastille montre la variation totale.

**Aucune règle ni valeur de jeu ne change** : les signaux lisent la partie sans la modifier.

Maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 (`1884ab7b`, `20105d43`, `2861dbc1`, `9da4013a`, `21ce9a4a`, `d4392fb3`, `b990427b`), branchement demandé le 6 décembre. Fiche : `design/Signaux_fin_vague_v0307.md`.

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
