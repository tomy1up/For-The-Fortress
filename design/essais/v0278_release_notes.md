# Prototype v0.278 — Brûlure affichée dans la boutique

## Ce qui change

| Unité | Ligne ajoutée à sa carte | Ligne ajoutée à « Comparer les chiffres » (unité de base → unité) |
| --- | --- | --- |
| Pyromancien humain | Brûlure : 8 dégâts après 1 s, puis 8 après 2 s, même hors portée | Aucun → 8 + 8 (brûlure) |
| Brûleur de cendres | Brûlure : 11 dégâts après 1 s, puis 11 après 2 s, même hors portée | 4,8 + 4,8 (malédiction) → 11 + 11 (brûlure) |
| Chaman des marais | Malédiction : 4 dégâts après 1 s, puis 4 après 2 s, même hors portée | 4,8 + 4,8 (malédiction) → 4 + 4 (malédiction) |

- Le numéro de page de la boutique tient de nouveau sur une ligne.
- Aucune règle ni valeur ne change. Formulations à confirmer par le porteur.

Fiche : `design/Brulure_boutique_v0278.md`.

## Contrôles

- Régression complète : 165 suites sur 165, 276 869 contrôles Godot, 17 tests Python. Nouveau test `test_shop_burn_v278.gd` (913 contrôles) : les quarante cartes, page par page, dans les deux factions (présence ou absence de la ligne, valeurs du combat, nom du panneau de mission, aucun débordement) et leur comparatif.
- Aucun fichier de règles n'est modifié : seul `shop_screen.gd` change dans les scripts.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 163 captures, 161 identiques ; 2 écarts attendus (le numéro de page de la boutique), regardés, références renouvelées puis recontrôlées 2 sur 2.
- Les six écrans concernés (carte et comparatif des trois unités) ont été regardés.
- Aucun avis du porteur en jeu à ce stade.
