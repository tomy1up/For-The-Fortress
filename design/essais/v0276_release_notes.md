# Prototype v0.276 — Boutique rééquilibrée

## Ce qui change

- **Pyromancien humain** : nettement affaibli (impact 17 → 9, brûlure 22 → 8). Il finissait 95 % des parties mesurées sans perdre un PV.
- **Treize unités relevées** par leurs seuls dégâts : neuf de l'Alliance, quatre de la Horde. Dix des quatorze unités changées sont dans la cible au contrôle, quatre la manquent (voir plus bas). Règles, auras, portées, cadences et prix ne changent pas.
- Sept textes de carte corrigés, devenus faux avec les nouveaux dégâts.
- Les anciens rapports gardent leur résultat. Une partie sans ces unités est identique à la v0.275.

## Valeurs (réglages de prototype à confirmer)

L'écart est la différence de PV de forteresse restants (en points) avec l'armée sans boutique, sur 30 tirages neufs.

| Faction | Unité | Dégâts avant | Dégâts v0.276 | Écart avant → contrôlé |
| --- | --- | --- | --- | --- |
| Alliance | Sentinelle elfe | 6,5 | 11 | −48,3 → +8,6 |
| Alliance | Bombardier nain | 26 impact, 18 éclats | 37 impact, 25,5 éclats | −33,4 → −8,9 |
| Alliance | Pyromancien humain | 17 impact, 22 brûlure | 9 impact, 8 brûlure | +32,9 → −6,0 |
| Alliance | Mage de la foudre humain | 13 impact, 7 éclats | 16 impact, 8,7 éclats | −34,9 → −13,4 |
| Alliance | Mage de givre | 12 | 19,5 | −48,6 → −2,1 |
| Alliance | Éclaireur-observateur | 3 | 7,8 | −33,9 → +8,6 |
| Alliance | Prêtre guerrier | 9 | 26 | −53,8 → −2,4 |
| Alliance | Marchand mercenaire | 8 | 11,5 | −46,0 → +6,4 |
| Alliance | Alchimiste | 6 | 17,5 | −55,3 → −0,9 |
| Alliance | Vétéran royal | 12 | 13,5 | −24,9 → −8,3 |
| Horde | Veilleur des cendres | 6 | 7,9 | −27,8 → −8,8 |
| Horde | Brûleur de cendres | 5 impact, 7,2 brûlure | 7,6 impact, 11 brûlure | −27,4 → −7,8 |
| Horde | Ancien des tribus | 9 | 16 | −26,4 → −0,1 |
| Horde | Pillard gobelin | 7 | 10,5 | −30,4 → −5,2 |

## Ce que donne le contrôle

- **Dix unités sur quatorze sont dans la cible** (entre −10 et 0) à trois défenseurs, Pyromancien compris.
- **Quatre la manquent** : Sentinelle (+8,6), Éclaireur (+8,6) et Marchand (+6,4) au-dessus ; Mage de la foudre (−13,4) au-dessous. Le calibrage portait sur six missions par unité ; l'écart vient surtout des autres.
- **À six défenseurs**, Brûleur (−24,9), Vétéran royal (−22,5, une seule mission) et Mage de givre (−20,8) restent trop faibles ; l'Éclaireur (+20,9, deux missions) est nettement au-dessus.
- Rien n'a été retouché après le contrôle : une seconde passe est à décider.

Fiche : `design/Reequilibrage_boutique_v0276.md`.

## Contrôles

- Régression complète : 163 suites sur 163, 275 090 contrôles Godot, 17 tests Python. Nouveau test `test_shop_values_v276.gd` (1 419 contrôles).
- **Hors de ces quatorze unités, rien ne change** : 94 parties complètes identiques à la v0.275 (28 missions, plus la boutique : toutes les unités avec les anciens dégâts, les unités inchangées avec les nouvelles règles).
- Rapports : ceux d'avant la v0.276 se rejouent à l'identique avec les anciens dégâts, ceux de la v0.276 avec les nouveaux, pour chacune des quatorze unités.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 183 captures, 154 identiques ; 29 écarts attendus (chiffres de dégâts du panneau, un ennemi éliminé un peu plus tôt ou plus tard), regardés sur échantillon, références renouvelées puis recontrôlées 29 sur 29. Dix pages de boutique regardées : textes et chiffres tiennent dans les cartes.
- Défauts préexistants vus, non touchés : la brûlure n'est affichée nulle part dans l'écran de boutique (elle l'est dans le panneau de mission) ; le libellé « Page 2 / 10 · 20 unités » tient sur deux lignes au ras du bas de l'écran.
- Aucun essai en jeu par le porteur à ce stade.
