# Brûlure affichée dans la boutique (v0.278)

**Statut.** Décision du porteur du 30 novembre 2026 : « Oui, affiche-la ». L'écran de boutique ne montrait nulle part les dégâts sur la durée, alors qu'ils font 16 des 25 dégâts du Pyromancien. **Les formulations sont un habillage de prototype à confirmer.**

## Ce qui change

| Unité | Ligne ajoutée à sa carte | Ligne ajoutée à « Comparer les chiffres » (unité de base → unité) |
| --- | --- | --- |
| Pyromancien humain | Brûlure : 8 dégâts après 1 s, puis 8 après 2 s, même hors portée | Aucun → 8 + 8 (brûlure) |
| Brûleur de cendres | Brûlure : 11 dégâts après 1 s, puis 11 après 2 s, même hors portée | 4,8 + 4,8 (malédiction) → 11 + 11 (brûlure) |
| Chaman des marais | Malédiction : 4 dégâts après 1 s, puis 4 après 2 s, même hors portée | 4,8 + 4,8 (malédiction) → 4 + 4 (malédiction) |

- Ces trois unités sont les seules de la boutique à infliger des dégâts sur la durée. Le Chaman des marais est traité comme les deux autres : sa malédiction était cachée de la même façon.
- Le nom (« Brûlure » ou « Malédiction ») et les valeurs sont ceux du panneau de mission et du combat.
- La ligne du comparatif s'intitule « Dégâts après 1 s, puis après 2 s » ; elle n'apparaît que pour ces unités.
- Corrigé au passage : le numéro de page (« Page 2 / 10 · 20 unités ») passait sur deux lignes et touchait le bas de l'écran ; il tient sur une ligne (14 px au lieu de 16). Son texte ne change pas.
- **Aucune règle, aucune valeur ne change** : les rapports gardent leur résultat.

## Contrôles

- Régression complète : 165 suites sur 165, 276 869 contrôles Godot, 17 tests Python. Nouveau test `test_shop_burn_v278.gd` (913 contrôles) : les quarante cartes, page par page, dans les deux factions (présence ou absence de la ligne, valeurs du combat, nom du panneau de mission, aucun débordement) et leur comparatif.
- Aucun fichier de règles n'est modifié : seul `shop_screen.gd` change dans les scripts.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 163 captures, 161 identiques ; 2 écarts attendus (le numéro de page de la boutique), regardés, références renouvelées puis recontrôlées 2 sur 2.
- Les six écrans concernés (carte et comparatif des trois unités) ont été regardés.
- Aucun avis du porteur en jeu à ce stade.

## Limites

- Les valeurs affichées sont celles du niveau 1, sans talents, bonus, synergies ni amélioration héroïque, comme les autres chiffres de la boutique.
- Vu, non touché : quand l'unité n'a pas d'effet de zone, le comparatif ne montre pas celui de l'unité de base (l'explosion du Mage humain n'apparaît pas face au Pyromancien).
