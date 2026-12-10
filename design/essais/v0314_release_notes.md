# Prototype v0.314 — Détail des offres : encarts de forteresse et d'économie

- **Intérêts** : le détail de l'offre montre le solde actuel, le gain qu'il rapporterait à la fin d'une vague gagnée et sa part du plafond de 25 or.
- **Réparations** : les PV actuels, les soins de fin de vague déjà acquis et le gain du bonus jusqu'au maximum, sur une même barre.
- **Pacte de sang** : au-dessus des lignes des défenseurs, les PV et le maximum à la fin de la prochaine vague gagnée (soins acquis compris, plancher de 1 PV).
- **Herse et Muraille vivante** : le nombre de passages sans dégâts de chaque vague, un losange par passage, avec la protection déjà acquise.
- **Dernier souffle** : le coup fatal, puis la forteresse relevée, selon la règle de la faction (11 PV au plus dans l'Alliance, +6 PV maximum et soin complet dans la Horde).

**Aucune règle ni valeur de jeu ne change.** Les valeurs viennent des règles du jeu elles-mêmes, désormais partagées entre la partie et le détail des offres.

Maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 (`200c59f7`, `23dff8c7`, `2db2a195`, `d20f15c0`, `d2c65029`), branchement demandé le 8 décembre. Forge ardente, Promotion, Ascension et zones d'effet suivront. Fiche : `design/Offres_encarts_forteresse_v0314.md`.

## Contrôles

- Régression complète : 198 suites sur 198, 1 971 557 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v314.gd` (5 028 contrôles), qui écrit telles quelles les couleurs, tailles, places et textes des cinq maquettes, dans les deux factions. `test_offer_sheet_v313.gd` (38 894 contrôles) attend désormais les encarts sur les six offres concernées : titre propre de la zone, texte de l'aperçu gardé et caché, encart du Pacte au-dessus des lignes décalées de 82 px.
  - **Règles partagées** : intérêts de 0 à 399 or, plafond à 1 234 567 et 999 999 999 or ; 1 024 fins de vague (deux factions, règles de la Horde d'avant et depuis la v0.271, toutes les combinaisons de Réparations, Maçonnerie renforcée, Forteresse blindée, Forteresse imprenable et Pacte de sang, huit couples de PV et de maximum) : la fin de vague jouée donne les PV, le maximum et les soins comptés que prévoient les règles lues par l'encart.
  - **Intérêts** : huit soldes de 0 à 1 234 567 or, dont deux gains nuls (encre neutre) et le plafond de 25 or ; l'or reçu à la fin de la vague gagnée est celui de l'encart.
  - **Réparations** : forteresse intacte, 1, 2 et 8 PV manquants, soins de la Horde cumulés (Maçonnerie renforcée et Forteresse blindée, Forteresse imprenable) ; PV de fin de vague égaux à ceux de la barre.
  - **Pacte de sang** : six cas, dont forteresse intacte, sans défenseur, au plancher de 1 PV maximum, avec Réparations et avec les soins de la Horde ; PV et maximum de fin de vague égaux à ceux de l'encart.
  - **Herse et Muraille vivante** : sept cas, chaque offre avec et sans l'autre protection déjà acquise, et les règles d'avant la v0.261 (Muraille à trois passages) ; passages sans dégâts de la vague suivante égaux aux losanges.
  - **Dernier souffle** : maximums de 1, 6, 11, 12 et 20 PV, Horde avec les règles d'avant la v0.271 ; la chute jouée relève la forteresse aux valeurs de l'encart.
  - Pour chaque cas, l'aperçu ne change rien à la partie et aucun élément ne capte la souris. L'encart est gardé tant que rien ne change, refait quand l'or change (l'ancien retiré), et lit les PV à l'ouverture.
- **Défauts introduits exprès** : 161, tous détectés (deux aussi par une erreur de script). Exemples : titre des intérêts sans « gagnée », légendes et libellés aux encres échangées, cadre doré au fond vert ; intérêts : cadre de 540 px, jauge sur 30 or, gain nul doré, gain calculé sur l'or suivant ; réparations : barre de 600 × 7 px, soins acquis oubliés, gain sans le bonus, PV après sur le maximum suivant, segments mal bornés ; Pacte : 80 px réservés, encart sous les lignes ou oublié, fin de vague sans le Pacte, bordure du plancher brune ; protections : losanges au pas de 16 px, un losange de moins, Muraille à trois passages, Herse de l'offre oubliée, losange ouvert ; Dernier souffle : cadres de 300 px, échelle du maximum actuel, coup fatal à 1 PV ; règles : réparations de 3 PV, intérêts de 12 % ou plafonnés à 30 or, sauvetage à 10 PV, soins de la Horde oubliés, réparations au-delà du maximum, Pacte jusqu'à 0 PV maximum, chute relevée au maximum ; cadres ou barres qui captent la souris, encart de la première carte partout. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt (5 028 et 38 894).
- **Comparaison aux images de Codex** : ses cinq ateliers rejoués avec le jeu branché, dans les deux factions, avec les mêmes contrôles (16, 12, 8, 10 et 8). Les 54 images sont identiques au pixel près à ses maquettes rejouées sur la v0.313 (seul le numéro de version change). Pour le Pacte, la référence est son encart, dessiné par son atelier au-dessus des lignes par défenseur de la v0.313 et décalées de 82 px.
- **Texte de l'aperçu inchangé** : 750 cas (75 offres, deux factions, cinq défenses) donnent le même texte en v0.313 et en v0.314.
- **Fin de vague et chute inchangées** : 23 040 états de fin de vague (17 902 où elle change les PV, le maximum ou l'or) et 32 chutes donnent la même empreinte en v0.313 et en v0.314.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.313 et en v0.314.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 214 contrôles de sources (un de plus : `offer_cartouches.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 558 par le seul numéro de version, 4 par des variations d'animation déjà connues (poussière aux pieds, souverain touché). Aucune capture du paquet ne montre les encarts : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 54 images rejouées, réunies en cinq planches avant/après dans `design/essais/offres_v0314/`, et les quatre petits écarts d'animation du paquet.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les intitulés des zones et des encarts sont ceux des maquettes ; ils restent des habillages de prototype à confirmer.
