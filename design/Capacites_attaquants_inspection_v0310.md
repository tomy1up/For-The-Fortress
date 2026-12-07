# Fiche d'inspection : capacités des attaquants des biomes (v0.310)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, cinq maquettes de Codex (branche `art/codex`) :
- **Braises du Golem** : commit `28ae5a90`, fiche `Visuels_Golem_Braises_Inspection.md` ;
- **Vol d'or du Crabe pilleur** : commit `dc8f7e35`, fiche `Visuels_Crabe_Vol_Inspection.md` ;
- **Charge du Bouquetin** : commit `76a5b2d8`, fiche `Visuels_Bouquetin_Charge_Inspection.md` ;
- **Accélération du Scorpion** : commit `b07ccb1c`, fiche `Visuels_Scorpion_Inspection.md` ;
- **Taupe en surface et sous terre** : commit `56681708`, fiche `Visuels_Taupe_Inspection.md`.

Branchement demandé le 7 décembre 2026 (« Oui, v0.310 »).

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. La fiche lit l'ennemi inspecté et la partie sans les modifier.

## Cadres des attaquants

- **Place.** Comme les statuts de la v0.309, les cadres remplacent la ligne de statut de la fiche, en (14, 160), ou en (14, 182) sous la ligne de l'entrée.
- **Style commun aux cinq maquettes.**
  - Cadre de 22 px de haut, bord de 1 px, coins de 4 px.
  - Pictogramme en 16 × 16 à (5, 3), texte en 12 px à x = 25, 7 px de marge après le texte, 5 px entre deux cadres.
  - Un état sans effet en cours (aucun or à voler, charge utilisée, vitesse normale, en surface) est atténué : pictogramme à 62 %, teintes neutres.
- **Malédiction.** « Maudit », ou « Maudite » pour la Taupe, ferme la rangée ; son infobulle « Malédiction active. » est celle de la v0.309.
- **Priorité.** Les cadres des attaquants viennent après ceux de la v0.309 : bouclier, relève, traits du champion, Gardienne, Gueule-de-Vase, puis attaquants des biomes.

## Golem de magma et Crabe pilleur

![Golem, Golem maudit, Crabe avec 100, 7 et 0 or, dans les deux factions, avant et après](essais/fiche_attaquants_v0310/Golem_et_Crabe.png)

- **Golem de magma** (maquette `28ae5a90`).
  - « 2 Braises à l’élimination » avec le pictogramme `explosion_mort_24` ; le nombre est lu dans `Attackers.EMBERS`.
  - À droite, une vignette de 26 × 22 avec le portrait de la Braise en 20 × 20.
  - La Braise garde sa ligne écrite : elle ne reçoit pas le repère du Golem.
- **Crabe pilleur** (maquette `dc8f7e35`).
  - « −20 or si passage réussi » : l'or de combat, plafonné à 20 (`Attackers.CRAB_THEFT`), comme le vol réel.
  - Le montant suit l'or à chaque rafraîchissement de la fiche ; sans or, « Aucun or à voler », atténué.
  - Le texte reste conditionnel : la Herse ou la Muraille vivante peuvent bloquer le passage, et l'or peut changer avant l'arrivée.

## Bouquetin, Scorpion et Taupe

![Bouquetin prêt, en charge puis charge utilisée, Scorpion dans la rafale, Taupe sous terre, avant et après](essais/fiche_attaquants_v0310/Bouquetin_Scorpion_Taupe.png)

- **Bouquetin des crêtes** (maquette `76a5b2d8`).
  - Avant la charge : « Charge sous 50 % de vie » (`Attackers.CHARGE_THRESHOLD`), et un trait sur la jauge de vie à la moitié de sa largeur réelle : 2 px clairs (`e9cf95`) sur un soutien sombre (`142820`) de 4 px qui déborde d'un pixel.
  - Pendant la charge : « Charge · Vitesse +70 % » (bonus de la charge, `boost_rate`) ; le trait disparaît dès le déclenchement.
  - Après : « Charge utilisée », atténuée.
- **Scorpion des dunes** (maquette `b07ccb1c`).
  - Seulement sur une carte avec la Tempête de sable ; sinon, la ligne écrite reste.
  - « Vitesse normale », atténuée, entre les rafales et pendant l'alerte ; « Rafale · Vitesse ×2 », dorée, quand la rafale l'accélère (1 + `boost_rate`).
  - Pictogramme de l'affixe, celui de la prévision.
- **Taupe des galeries** (maquette `56681708`).
  - « En surface », atténuée, ou « Sous terre · À couvert », selon `enemy_underground` : changement d'état à la frontière du tronçon, retour en surface sur la dernière case.

## Code

- **`inspection_marks.gd`** :
  - `attacker_cards` donne le cadre de chaque attaquant ; `status` les range dans la famille `attacker` et ajoute `tick` (seuil de charge) pour un Bouquetin qui n'a pas chargé ;
  - `Sheet` pose les cadres et la vignette de la Braise, et `threshold` dessine le seuil sur la jauge.
- **`main.gd`** : la fiche transmet la place de la jauge de vie à `Sheet`.
- **Tests** : nouveau `test_biome_inspection_v310.gd` ; la table des familles de `test_inspection_marks_v309.gd` compte la nouvelle famille.
- Aucun nouveau fichier d'exécution : les listes d'export sont inchangées.

## Écarts avec les maquettes

- **Combinaisons.** Aucune maquette ne les montre (habillage de prototype à confirmer) :
  - un attaquant champion montre ses traits, comme la Gardienne championne en v0.309 ;
  - avec le bouclier du Cor d'alarme, la capacité suit le bouclier en cadre de texte seul, sans la vignette de la Braise ; le seuil du Bouquetin reste sur la jauge ;
  - un attaquant protégé par une Gardienne montre la protection ;
  - les effets temporaires passent sur la rangée suivante, 26 px plus bas.
- **Malédiction.** Son cadre garde l'infobulle de la v0.309, que les maquettes, des images, ne montrent pas.

## Contrôles

- Régression complète : 194 suites sur 194, 1 530 457 contrôles Godot, 17 tests Python. Nouveau test `test_biome_inspection_v310.gd` (1 070 contrôles), qui écrit tels quels les couleurs, tailles, places et textes des maquettes, dans les deux factions, avec les vraies règles du modèle.
  - **Choix du cadre** : Golem et vignette de la Braise, Braise sans cadre ; Crabe avec 100, 20, 19, 1 et 0 or ; Bouquetin prêt (seuil à 50 %), en charge, charge pas encore commencée ou échue, charge utilisée ; Scorpion sans Tempête de sable (ligne écrite) ; Taupe en surface et sous terre ; Taupe « Maudite » ; Crabe champion (ses traits) ; bouclier du Cor sur le Golem (Braises en texte, sans vignette) et sur le Bouquetin (seuil gardé).
  - **Golem** (mission 71) : Golem, maudit, puis éclatement réel en deux Braises, dont la fiche garde sa ligne écrite.
  - **Crabe** (mission 171) : 100, 7 et 0 or, maudit ; fantassin témoin ; le Crabe qui passe emporte bien les 7 or annoncés.
  - **Bouquetin** (mission 31) : prêt, au seuil exact sans charge, en charge après de vrais dégâts sous le seuil, charge utilisée et maudit ; trait du seuil à la moitié de la jauge réelle, retiré dès la charge.
  - **Scorpion** (mission 111) : alerte de tempête, rafale, Scorpion arrivé pendant la rafale et maudit, après la rafale ; même carte sans tempête.
  - **Taupe** (mission 131) : surface, frontière du tronçon, sous terre, remontée, dernière case, enfouie et maudite.
  - **Ensemble** : marque un pas de 26 px sous le cadre du Bouquetin, fiche agrandie d'autant ; cadres et seuil gardés tant que rien ne change, seuil retiré pour un autre ennemi et remis au retour ; partie inchangée par la fiche.
  - `test_inspection_marks_v309.gd` (3 424 contrôles) compte la nouvelle famille dans sa table.
- **Défauts introduits exprès** : 63, tous détectés. Exemples : teintes inversées entre la charge prête et la charge en cours, attaquants en ligne écrite, Taupe « Maudit », seuil gardé après la charge ou posé au tiers, vignette gardée sous le Cor, une seule Braise, Braise traitée comme le Golem, vol non plafonné, réserve vide annoncée comme un vol, rafale annoncée pendant l'alerte, Taupe toujours en surface, seuil jamais retiré ou compté depuis la ligne de statut, vignette de 24 px, pictogramme net, jauge non transmise. Un premier passage en a laissé passer un (charge comptée après son échéance, avant que le modèle ne l'efface) : le test a été complété. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses cinq ateliers sont rejoués avec le jeu branché, dans les deux factions. Les 54 fiches, comparées en entier (trait de seuil et vignette de la Braise compris), sont identiques au pixel près à ses images « après » : 8 du Golem, 12 du Crabe, 10 du Bouquetin, 12 du Scorpion, 12 de la Taupe.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.309 et en v0.310.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 210 contrôles de sources (listes d'export inchangées : aucun nouveau fichier), sur bureau caché. Sur 1 049 captures, 496 changent : 491 par le seul numéro de version, 5 par des variations d'animation déjà connues (poussière aux pieds d'un ennemi, souverain touché). Aucune capture du paquet ne montre la fiche d'un attaquant des biomes : elle est comparée aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251/251 références inchangées.
- **Captures regardées** : Golem, Crabe, Bouquetin, Scorpion et Taupe dans les deux factions, et les 5 captures du paquet qui changent. Planches avant/après dans `design/essais/fiche_attaquants_v0310/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les textes des cadres sont ceux des maquettes (habillage de prototype à confirmer).
