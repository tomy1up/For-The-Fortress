# Prototype v0.310 — Fiche d'inspection : Golem, Crabe, Bouquetin, Scorpion et Taupe

- **Golem de magma** : « 2 Braises à l’élimination » et la vignette de la Braise ; la Braise garde sa ligne habituelle.
- **Crabe pilleur** : l'or qu'il emporterait s'il passait (« −20 or si passage réussi », plafonné à 20 et suivant l'or de combat), ou « Aucun or à voler ».
- **Bouquetin des crêtes** : « Charge sous 50 % de vie » et un trait sur la jauge de vie à ce seuil, puis « Charge · Vitesse +70 % » pendant la charge, puis « Charge utilisée ».
- **Scorpion des dunes** : avec la Tempête de sable, « Vitesse normale » entre les rafales ou « Rafale · Vitesse ×2 » quand la rafale l'accélère.
- **Taupe des galeries** : « En surface » ou « Sous terre · À couvert ».
- **Malédiction** : « Maudit » (« Maudite » pour la Taupe) ferme la rangée, comme pour les statuts de la v0.309.

**Aucune règle ni valeur de jeu ne change** : la fiche lit l'ennemi sans le modifier.

Maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 (`28ae5a90`, `dc8f7e35`, `76a5b2d8`, `b07ccb1c`, `56681708`), branchement demandé le 7 décembre. Fiche : `design/Capacites_attaquants_inspection_v0310.md`.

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
