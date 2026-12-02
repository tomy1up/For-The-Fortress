# « ENTRÉE » et « FORTERESSE » au-dessus des unités (v0.288)

**Statut.** Décision du porteur du 1er décembre 2026 : « Oui, passe-les », à la suite de la profondeur du plateau (v0.287). Les deux mots sont remplacés en v0.293 par une flèche et une jauge (`Reperes_plateau_v0293.md`).

- **« ENTRÉE »** (86 cartes à une seule route) et **« FORTERESSE »** sont écrits au-dessus des unités, comme les étiquettes d'entrée des autres cartes.
- Les repères de combat (écus, inspection, vol d'or, bandeaux) restent par-dessus ces mots.
- **Liseré sombre** autour d'« ENTRÉE » : il garde le mot lisible sur un grand ennemi et ne se voit pas ailleurs (habillage de prototype à confirmer). « FORTERESSE » n'en a pas : aucune unité ne la recouvre dans les vagues regardées.
- **Rendu seulement** : aucune règle, aucune valeur ne change.
- Code : `_draw_board_captions` (`valley_view.gd`), appelée juste après la file de volumes.

![Avant et après](essais/libelles_v0288/Entree.png)

## Ampleur

32 000 images de vraies vagues laissées passer (vagues 5 et 10, 200 missions, deux factions) : le mot « ENTRÉE » était recouvert sur 1 208 images, dans les 86 missions à une seule entrée. « FORTERESSE » ne l'était jamais.

## Contrôles

- Régression complète : 172 suites sur 172, 342 506 contrôles Godot, 17 tests Python. `test_board_depth_v287.gd` complété (17 129 contrôles) : libellés dessinés après les volumes et avant les repères de combat, chacun à un seul endroit, cour de la forteresse sans texte.
- **Combat inchangé** : `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 9 changées, toutes regardées : sept montrent « ENTRÉE » devant le boss, deux relèvent de la respiration du Paladin. Les 21 références de ces sept séries sont renouvelées ; au recontrôle, 249 sur 251, et les deux du Paladin (mission 171) varient encore d'une fois sur l'autre : sa respiration suit l'horloge réelle, même dans les captures (une passe réussie sur trois, rejouée seule). À figer dans les captures, sans effet sur le jeu.
- Aucun essai en jeu par le porteur à ce stade.
