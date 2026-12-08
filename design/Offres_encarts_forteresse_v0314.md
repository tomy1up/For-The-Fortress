# Détail des offres : encarts de forteresse et d'économie (v0.314)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, cinq maquettes de Codex du détail des offres (branche `art/codex`, lot v0.298) :
- **Intérêts** (R-43) : commit `200c59f7`, fiche `Visuels_Interets_Fiche_Offre_v0298.md` ;
- **Réparations** (R-41) : commit `23dff8c7`, fiche `Visuels_Reparations_Fiche_Offre_v0298.md` ;
- **Pacte de sang** (H-12) : commit `2db2a195`, fiche `Visuels_Pacte_Fiche_Offre_v0298.md` ;
- **Herse et Muraille vivante** (R-47, H-11) : commit `d20f15c0`, fiche `Visuels_Protections_Fiche_Offre_v0298.md` ;
- **Dernier souffle** (R-53) : commit `d2c65029`, fiche `Visuels_Dernier_Souffle_Fiche_Offre_v0298.md`.

Branchement demandé le 8 décembre 2026 (« Oui, v0.314 »). Restent à brancher, dans les prochaines versions : Forge ardente, Promotion et Ascension, zones d'effet (v0.298, prévues en v0.315), puis les maquettes v0.299 et v0.300 (seuils, perce, cibles, champions, exécution, frénésie, moral, rage, placement, composition, ralentissement). Hiver éternel attend toujours l'avis du porteur.

**Aucune règle ni valeur de jeu ne change.** Les encarts lisent les règles du modèle sans rien modifier. Le texte de l'aperçu reste calculé à l'identique (750 cas comparés à la v0.313) et reste en place, caché, sous l'encart.

## Ce qui change dans le détail d'une offre

| Offre | Zone d'aperçu | Titre de la zone |
| --- | --- | --- |
| Intérêts | solde actuel, gain à la fin d'une vague gagnée, part du plafond de 25 or | « À la fin d’une vague gagnée, si ce solde est conservé » |
| Réparations | PV actuels, soins déjà acquis, gain du bonus jusqu'au maximum | « À la fin d’une vague gagnée, à partir de ces PV » |
| Pacte de sang | PV et maximum à la fin de la prochaine vague gagnée, puis les lignes des défenseurs | « Avec votre défense actuelle » |
| Herse, Muraille vivante | passages sans dégâts de chaque vague, celle de l'offre et celle déjà acquise | « Protection au début de chaque vague » |
| Dernier souffle | coup fatal, puis forteresse relevée | « Une fois par partie, si la forteresse tombe à 0 PV » |

La description complète du bonus reste en tête du détail ; l'encart remplace le rappel de la règle qui la répétait dans la zone d'aperçu.

## Intérêts (200c59f7)

![Intérêts avec 85 or dans l'Alliance et 1 234 567 or dans la Horde, en v0.313 et en v0.314](essais/offres_v0314/Interets.png)

- Cadre de 544 × 91 px (fond `252e24`, bord `70613e`) : pièces de 24 px et repère « par vague » de 16 px, « Pour 85 or en réserve » en 17 px, gain en 20 px aligné à droite (« +8 or » en doré `f5d490`, « 0 or » en `b1c5b9` s'il est nul).
- Jauge de 405 × 8 px (fond `4a4b39`) remplie (`deb365`) du rapport entre le gain et le plafond, « 25 or max. » en 14 px à droite.
- Gain calculé par la règle du jeu (`interest_gain`) : 10 % du solde actuel, arrondi inférieur, 25 or au plus. Il sera versé à la fin d'une vague gagnée si le solde est alors le même.

## Réparations (23dff8c7)

![Réparations avec 2 PV manquants dans l'Alliance et avec des soins déjà acquis dans la Horde, en v0.313 et en v0.314](essais/offres_v0314/Reparations.png)

- Cadre de 642 × 132 px (fond `1d3028`, bord `586f55`) : soin de 24 px et repère « par vague », explication en 17 px : « +2 PV grâce au bonus », « Forteresse déjà intacte » ou « Les soins déjà acquis suffisent ».
- « 18 / 20 PV  →  20 / 20 PV » en 16 px ; une barre de 608 × 8 px en quatre segments : maximum (`3c5147`), PV actuels (`789284`), soins déjà acquis (`91aab3`), gain du bonus (`c4e3a8`). Avec des soins déjà acquis (versions Horde de Maçonnerie renforcée, Forteresse blindée et Forteresse imprenable), « +3 PV de soins déjà acquis » en 14 px.
- Deux projections par la règle du jeu (`wave_end_fortress`), sans puis avec le bonus ; la part de Réparations est leur différence. Les PV montrés sont ceux après les réparations de fin de vague.

## Pacte de sang (2db2a195)

![Pacte de sang à 12/20 PV dans l'Alliance et avec Réparations dans la Horde, en v0.313 et en v0.314](essais/offres_v0314/Pacte_de_sang.png)

- Cadre de 704 × 63 px (fond `252a25`, bord `795c49` quand le maximum baisse, `55695b` au plancher) en tête de la zone, puis 82 px réservés avant les lignes des défenseurs de la v0.313 (ou le reste du texte sans défenseur).
- Forteresse de 24 px et repère de malus 16 px, « −1 PV max. » en corail (« Plancher de 1 PV max. atteint » au plancher), « À la fin d’une vague gagnée » en 14 px ; « 12 / 20 PV  →  12 / 19 PV » en 17 px (« 14 / 19 PV » avec Réparations) ; dessous, « À partir des PV actuels » ou « Avec les soins de fin de vague acquis ».
- Projection dans l'ordre du jeu : soins de fin de vague acquis, puis maximum réduit de 1 (jamais sous 1) et PV bornés au nouveau maximum.

## Herse et Muraille vivante (d20f15c0)

![Herse seule dans l'Alliance et Muraille vivante avec la Herse dans la Horde, en v0.313 et en v0.314](essais/offres_v0314/Protections.png)

- Cadre de 544 px (99 px pour une protection, 132 px pour deux), fond `1d3028` : « 6 passages sans dégâts » en 19 px.
- Une rangée de 33 px par protection, la Herse d'abord : pictogramme de 24 px, nom en 16 px, un losange de 10 px par passage au pas de 17 px, « Avec ce choix » ou « Déjà acquise » en 14 px.
- Capacités de chaque vague lues sur le jeu (`wave_protections`) : 1 pour la Herse, 5 pour la Muraille vivante (3 avec les règles d'avant la v0.261), quel que soit ce qui a été dépensé dans la vague précédente.

## Dernier souffle (d2c65029)

![Dernier souffle à 20 PV maximum dans l'Alliance et dans la Horde, en v0.313 et en v0.314](essais/offres_v0314/Dernier_souffle.png)

- Deux cadres de 307 × 86 px et une flèche en 22 px : « Coup fatal 0 / 20 PV » (fond `302927`, corail) puis « Forteresse sauvée » (fond `1d3028`, vert `c4e3a8`), jauges de 283 × 8 px sur l'échelle du maximum après le sauvetage.
- Résultat par la règle du jeu (`last_stand_outcome`) : Alliance, 11 PV au plus (11 / 20 PV) ; Horde depuis la v0.271, +6 PV maximum et soin complet (26 / 26 PV) ; Horde avec les règles plus anciennes, comme l'Alliance.
- La Horde voit ainsi ses propres valeurs : en v0.313, le texte de l'aperçu (gardé, caché) reprenait la règle de l'Alliance, alors que la description en tête du détail était déjà celle de la Horde.

## Code

- **Nouveau `offer_cartouches.gd`**, déclaré dans les trois listes d'export : valeurs des cinq maquettes, `facts` (valeurs d'un encart, lues sur le modèle) et le dessin de chaque encart (`interest`, `repairs`, `pact`, `protections`, `last_stand`). Les libellés sont construits comme dans les ateliers de Codex.
- **`valley_model.gd`** : règles en lecture seule, utilisées à la fois par les encarts et par la partie : `repairs_per_wave`, `interest_gain`, `wave_end_fortress` (réparations puis Pacte, appliqué par `_wave_cleared_bonuses`), `wave_protections` et `last_stand_outcome` (appliqué à la chute). Constantes `REPAIRS_PER_WAVE`, `INTEREST_RATE`, `INTEREST_CAP` et `LASTSTAND_HP`.
- **`offer_sheet.gd`** : `build` reçoit les valeurs de l'encart ; un encart seul forme la fiche avec le titre propre de sa zone, l'encart du Pacte se place au-dessus des lignes.
- **`main.gd`** : `_set_offer_sheet` reçoit `OfferCartouches.facts` de l'offre.
- **Tests** : nouveau `test_offer_sheet_v314.gd` ; `test_offer_sheet_v313.gd` attend désormais les encarts pour ces six offres.

## Écarts avec les maquettes

- **Pacte de sang** : la maquette décalait de 82 px le texte de la v0.298 et ses portraits. Le jeu décale de 82 px les lignes par défenseur de la v0.313. Les images sont identiques au pixel près à ce montage (encart de Codex dessiné par son atelier au-dessus des lignes de la v0.313).
- **Réparations avec le Pacte déjà acquis** (cas absent des maquettes) : l'encart montre les PV après les réparations, avant la baisse du maximum par le Pacte, qui intervient ensuite dans la même fin de vague.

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
