# Prototype v0.286 — Plateau sans étiquettes

- **Retiré du plateau** : les numéros E1 à E6, dans les losanges et dans les cartouches sous les défenseurs et l'aperçu d'achat.
- **Gardé** : les losanges, les pointes dorées de l'emplacement sélectionné, la sélection à la souris et aux touches 1 à 6, le numéro dans la fiche, l'aide clavier, les entrées ennemies numérotées, les bilans.
- Le recouvrement signalé en mission 121 (E2 et E4) disparaît.
- **Aucune règle ni valeur ne change.**

Fiches : `design/Plateau_sans_etiquettes_v0286.md`, `design/Visuels_Plateau_Sans_Numeros.md`.

## Contrôles

- Régression complète : 171 suites sur 171, 325 377 contrôles Godot, 17 tests Python. Nouveau test `test_board_labels_v286.gd` (8 642 contrôles) : pointes dorées dans le losange sur les 200 cartes, aucun numéro dessiné sur le plateau, fiche, aide clavier et entrées ennemies conservées dans les deux factions.
- **Combat inchangé** : 104 parties complètes identiques à la v0.285 ; `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 239 changées (toutes celles du plateau). Chaque tache de différence a été mesurée : aucune n'est plus grande qu'une étiquette, sauf douze qui réunissent deux étiquettes voisines. Références renouvelées, puis 251 sur 251 au recontrôle, sans autre charge sur le PC.
- Six situations regardées (Gué, mines, désert, littoral, éruptions ; plateau vide, plein, aperçu d'achat, combat).
- Aucun essai en jeu par le porteur à ce stade.
