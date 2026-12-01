# Plateau sans étiquettes E1 à E6 (v0.286)

**Statut.** Décision du porteur du 1er décembre 2026, notée par Codex (`Visuels_Plateau_Sans_Numeros.md`) ; intégration demandée le même jour (« Oui, retire-les »).

- **Retiré du plateau** : les numéros E1 à E6, dans les losanges et dans les cartouches sous les défenseurs et l'aperçu d'achat.
- **Gardé** : les losanges, les pointes dorées de l'emplacement sélectionné, la sélection à la souris et aux touches 1 à 6, le numéro dans la fiche, l'aide clavier, les entrées ennemies numérotées, les bilans.
- Le recouvrement signalé en mission 121 (E2 et E4) disparaît.
- **Aucune règle ni valeur ne change.**
- Code : `_draw_slot_marker` (v0.280) devient `_draw_slot_selection`, qui ne dessine que les pointes dorées (`valley_view.gd`).

## Contrôles

- Régression complète : 171 suites sur 171, 325 377 contrôles Godot, 17 tests Python. Nouveau test `test_board_labels_v286.gd` (8 642 contrôles) : pointes dorées dans le losange sur les 200 cartes, aucun numéro dessiné sur le plateau, fiche, aide clavier et entrées ennemies conservées dans les deux factions.
- **Combat inchangé** : 104 parties complètes identiques à la v0.285 ; `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 239 changées (toutes celles du plateau). Chaque tache de différence a été mesurée : aucune n'est plus grande qu'une étiquette, sauf douze qui réunissent deux étiquettes voisines. Références renouvelées, puis 251 sur 251 au recontrôle, sans autre charge sur le PC.
- Six situations regardées (Gué, mines, désert, littoral, éruptions ; plateau vide, plein, aperçu d'achat, combat).
- Aucun essai en jeu par le porteur à ce stade.

## Constaté, non touché

Des textes nomment encore un emplacement par son numéro, qui n'est plus lisible sur le plateau : le bandeau des Éruptions (« E6 sera désactivé », le plateau montre l'alerte sur l'emplacement visé), les synergies à former (« E2, E4 »), le bilan de partie et l'aide (« Sélectionnez E1 à E6 »). La fiche de Codex garde l'aide clavier et le numéro de la fiche ; les autres textes sont à l'appréciation du porteur. Bandeau des Éruptions réglé en v0.289 (`Medaillon_Eruptions_v0289.md`), synergies à former en v0.290 (`Maillon_synergies_v0290.md`), fiches, bilans et aide en v0.291 (`Lisibilite_v0291.md`).
