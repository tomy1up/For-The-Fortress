# Prototype v0.297 — Pictogrammes des bonus

- **Offres de bonus** : une rangée de pictogrammes entre le nom et les chiffres. Le pictogramme principal repère l'effet (dégâts, cadence, portée, or, prix des recrues…), une pastille dans le coin de la case précise la condition (défenseurs de niveau 3 ou 4, ennemis lourds, par vague…), une flèche rouge vers le bas marque la statistique réduite d'une contrepartie (Tir tendu : la flèche est sur l'épée). Les chiffres descendent de 12 px et gardent 74 px de haut.
- **Bonus acquis** : les mêmes motifs, en colonne de 24 px à gauche des chiffres, une ligne par effet. Les chiffres et la portée se décalent de 40 px (59 px pour Pluie de feu, dont les cibles et le rayon sont côte à côte). Titres, portraits des bénéficiaires et boutons gardent leur place.
- **Détail d'un bonus** : la bande disparaît avec la carte, comme dans la maquette.

**Aucune règle ni valeur ne change.** Les textes des cartes sont les mêmes ; seuils et règles propres à chaque faction restent écrits.

Lot 2 « Bonus » des maquettes de Codex (icônes 5C, offres et bonus acquis). Fiche : `design/Pictogrammes_bonus_v0297.md`.

## Contrôles

- Régression complète : 181 suites sur 181, 1 010 952 contrôles Godot, 17 tests Python. Nouveau test `test_bonus_icons_v297.gd` (18 903 contrôles) : associations identiques au manifeste de Codex pour les 75 bonus et les deux factions ; règles de pose des deux maquettes (pas des cases et de la colonne, pastilles, flèches, or centré, Pluie de feu) et présence de chaque image à sa taille ; les 75 offres par trois dans les deux factions (168 présentations) et de trois à huit bonus acquis (988 présentations), avec les mêmes tailles de police des chiffres que les mesures de Codex ; ouverture du détail et retour (bande cachée, focus rendu) ; passage des bonus acquis aux offres et d'une faction à l'autre ; déclarations dans les trois listes d'export. Aucune ancienne suite à adapter.
- **Défauts introduits exprès** : 44, dont 41 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Les trois autres : images jamais dessinées (le test tourne sans rendu ; le dessin est vérifié par les écrans de contrôle et les captures du paquet) et deux hauteurs de chiffres (78 px dans les offres ; anciennes hauteurs dans les bonus acquis) qui donnent les mêmes tailles de police sur tout le catalogue.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.296 et en v0.297.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 164 contrôles de sources (105 de plus : le script et les 52 images avec leurs fichiers d'import), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 505 changent : 492 seulement par le numéro de version affiché, 9 dans les cartes de bonus (offres, bonus acquis, comparaisons des deux factions), 4 par une variation d'animation sans lien avec ce lot (fondu d'un ennemi, drapeau de la forteresse ; de 3 à 43 px).
- Comparaison visuelle sur le jeu exporté : 251 captures sur 251 identiques aux références (elles montrent les défenseurs en combat, pas le panneau des bonus) ; aucune référence renouvelée.
- Écrans rendus à taille de jeu et regardés, dans les deux factions et dans les mêmes états que les 18 captures de Codex (trois groupes d'offres, de trois à huit bonus acquis) : identiques au pixel près dans la bande, les chiffres et la portée ; seuls les portraits des bénéficiaires et le focus des boutons diffèrent. Captures du paquet regardées (offres de la Horde, bonus acquis). Planches avant/après dans `design/essais/bonus_v0297/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
