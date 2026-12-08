# Détail des offres : aperçus sur la miniature (v0.315)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, trois maquettes de Codex du détail des offres (branche `art/codex`, lot v0.298) :
- **Forge ardente** (H-03) : commit `22597391`, fiche `Visuels_Forge_Fiche_Offre_v0298.md` ;
- **Promotion et Ascension** (R-44, R-55) : commit `750bfbf9`, fiche `Visuels_Niveaux_Fiches_Offres_v0298.md` ;
- **Zones d'effet** de Dernier rempart, Embuscade et Dernier carré (R-29, R-30, H-15) : commit `0aaf160f`, fiche `Visuels_Zones_Fiches_Offres_v0298.md`.

Branchement demandé le 8 décembre 2026 (« Oui, v0.315 »). Le lot v0.298 du détail des offres est ainsi entièrement branché. Restent les maquettes v0.299 et v0.300 (seuils, perce, cibles, champions, exécution, frénésie, moral, rage, placement, composition, ralentissement). Hiver éternel attend toujours l'avis du porteur.

**Aucune règle ni valeur de jeu ne change.** Les aperçus lisent les règles du modèle sans rien modifier. Le texte de l'aperçu reste calculé à l'identique (750 cas comparés à la v0.314) et reste en place, caché, sous l'aperçu.

## Ce qui change dans le détail d'une offre

| Offre | Zone d'aperçu | Titre de la zone |
| --- | --- | --- |
| Forge ardente | défenseur qui gagnera le niveau à la prochaine vague gagnée, repère doré sur la miniature | « À la prochaine vague gagnée, avec cette défense » |
| Promotion, Ascension | une ligne par défenseur amélioré, repères dorés sur la miniature, statistiques après défilement | « N défenseurs améliorés dès le choix · Gratuit » ou « Aucun défenseur éligible » |
| Dernier rempart, Embuscade, Dernier carré | partie du trajet où le bonus s'applique, en bleu sur la miniature ; un bouton par entrée sur les cartes à plusieurs entrées | « Zone d’effet sur le trajet des ennemis » |

La description complète du bonus reste en tête du détail. Deux textes d'aperçu, désormais cachés, étaient trompeurs :
- celui de la Forge disait « Aucun défenseur actuel concerné » même quand un défenseur allait gagner le niveau ;
- celui de l'Embuscade reprenait la note de l'Alliance (35 % du trajet) dans la Horde, dont la règle et la description disent 50 %.

## Forge ardente (22597391)

![Forge ardente sur le Gué et à la Grotte aux Cristaux, en v0.314 et en v0.315](essais/offres_v0315/Forge_ardente.png)

**Carte du bénéficiaire.** Cadre de 445 × 94 px (fond `1d3028`, bord `586f55`) :
- portrait de 57 × 65 px ;
- nom en 18 px ;
- pictogramme de niveau de 24 px, puis « Niveau 2  →  3 » en 17 px et « Gratuit » en 15 px, tous deux en vert `c4e3a8`.

**Miniature.** Miniature de la mission de 365 × 186 px à droite de la carte. Un losange doré (`f5cb70`) marque l'emplacement du bénéficiaire ; un losange atténué (`83ac9d`) marque chacun des autres emplacements occupés. Les repères se distinguent même quand deux défenseurs ont le même portrait.

**Sans bénéficiaire.** Le cadre indique « Aucun défenseur déployé » ou « Tous les défenseurs sont au moins niveau 3 » (17 px), puis « Une future recrue pourra en bénéficier. » (14 px), sans miniature.

**Règle partagée.** Le bénéficiaire vient de la règle du jeu (`forge_target`) : parmi les défenseurs de niveau inférieur à 3, le niveau le plus bas, puis le premier emplacement à égalité. La fin de vague gagnée appelle désormais cette même règle.

**Lisibilité sur une carte à trois entrées** (demande de la fiche de Codex) : à la Grotte aux Cristaux, avec six défenseurs, le repère doré reste lisible dans les deux factions (dernière rangée de la planche).

## Promotion et Ascension (750bfbf9)

![Promotion et Ascension en v0.314 et en v0.315, statistiques après défilement, aucun défenseur éligible et Grotte aux Cristaux](essais/offres_v0315/Promotion_Ascension.png)

**Lignes et miniature.** Une ligne de 498 × 35 px au pas de 39 px par défenseur amélioré (fond `1d3028`) :
- portrait de 29 × 33 px ;
- nom en 16 px ;
- « Niveau 1  →  2 » en 16 px vert.

À droite, la miniature de 440 × 230 px marque les emplacements améliorés en doré et les autres en atténué. Six lignes et la miniature tiennent ensemble dans la zone visible.

**Statistiques.** Sous la légende « Statistiques après amélioration » (14 px, y = 248), les lignes par défenseur de la v0.313 reprennent à y = 278. On y accède en faisant défiler l'aperçu.

**Aucun défenseur éligible.** Le titre devient « Aucun défenseur éligible ». Une seule phrase explique que le bonus s'applique aux défenseurs déjà déployés et admissibles au moment du choix.

**Règle partagée.** Les niveaux viennent de la règle du jeu (`promoted_level`), celle qu'applique le choix du bonus.

**Défilement à l'ouverture.** L'aperçu repart du haut à chaque ouverture (demande de la maquette). Ce retour en haut vaut pour le détail de toutes les offres.

## Zones d'effet (0aaf160f)

![Dernier rempart, Embuscade et Dernier carré en v0.314 et en v0.315](essais/offres_v0315/Zones_d_effet.png)

**Miniature.** Miniature de 575 × 240 px. Sur le trajet de l'entrée choisie, la zone du bonus est tracée :
- en bleu `a7e4f0` (5 px) sur un liseré `193237` (9 px) ;
- par-dessus la chaussée et sous les pièces de décor, les entrées, les emplacements et la forteresse ;
- un point clair (`c9f3f8`) marque la limite.

La coupe se calcule sur la distance parcourue dans les coordonnées du plateau, puis se reporte sur la miniature. Chaque route garde sa propre zone après une jonction.

**Valeurs.** « Dégâts +25 % » en 23 px bleu, puis « Avant 35 % du trajet » ou « Après 65 % du trajet » en 17 px.

**Entrées.** Sur les cartes à plusieurs entrées, un bouton par entrée (105 × 36 px, au pas de 116 px). La première entrée est choisie à l'ouverture. Le bouton actif prend le contour bleu du tracé (fond `264952`, bord `a7e4f0`). On passe d'une entrée à l'autre à la souris, ou au clavier avec les flèches et la validation. L'entrée choisie reste en place tant que la fiche n'est pas refaite.

**Règle partagée.** Les seuils et les bonus viennent de `zone_rule`, qui lit les mêmes valeurs que le combat (constantes `RAMPART_FROM` et `ZONE_BONUS`, fonction `ambush_fraction`, valeurs de Dernier carré de la Horde) :
- Dernier rempart : +25 % après 65 % du trajet ;
- Embuscade : +25 % avant 35 % du trajet dans l'Alliance, avant 50 % dans la Horde depuis la v0.271 ;
- Dernier carré : seuil et bonus de la Horde selon la version des règles (+150 % après 75 % aujourd'hui).

## Code

- **Nouveau `offer_maps.gd`**, déclaré dans les trois listes d'export :
  - valeurs des trois maquettes ;
  - `facts` (valeurs d'un aperçu, lues sur le modèle) ;
  - le dessin de chaque aperçu (`forge`, `levels`, `zone`) ;
  - la miniature à tracé `RouteMap`, qui étend la miniature de campagne.
- **`valley_model.gd`** : règles en lecture seule, appliquées aussi par la partie :
  - `forge_target`, appelée par la fin de vague gagnée ;
  - `zone_rule`, pour l'aperçu, et `ambush_fraction`, appelée aussi par le bonus de dégâts du combat ;
  - constantes `RAMPART_FROM`, `AMBUSH_BEFORE` et `ZONE_BONUS`, qui remplacent les nombres écrits dans le combat.
- **`campaign_miniature.gd`** : un point d'accroche `_draw_route_marks`, vide par défaut, dessiné avant le décor.
- **`offer_cartouches.gd`** : passe les six offres à `offer_maps.gd`.
- **`offer_sheet.gd`** : la Forge et les zones forment une fiche seule avec le titre de leur zone. Promotion et Ascension placent leurs lignes et la miniature au-dessus des statistiques.
- **`main.gd`** : l'aperçu repart du haut à chaque ouverture du détail.
- **Tests** : nouveau `test_offer_sheet_v315.gd`. `test_offer_sheet_v313.gd` attend désormais les nouveaux aperçus pour ces six offres.

## Écarts avec les maquettes

- **Promotion et Ascension** : sous la légende des statistiques, la maquette gardait le texte de la v0.298. Le jeu y place les lignes par défenseur de la v0.313, à y = 278 comme ce texte. Les images sont identiques au pixel près à ce montage : la maquette de Codex, dessinée par son atelier au-dessus des lignes de la v0.313.
- **Règles historiques** (demande de la fiche des zones) : les anciennes valeurs de l'Embuscade et de Dernier carré ne servent qu'à rejouer d'anciens rapports, sans interface. La description garde donc ses valeurs actuelles. La miniature lit la règle du moteur, qui donne les mêmes chiffres en partie.
- **Forge, repère de combat au moment du gain** : hors de ce lot, comme le prévoit la fiche de Codex. Il reste à intégrer séparément.

## Contrôles

- Régression complète : 199 suites sur 199, 1 991 558 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v315.gd` (19 925 contrôles), qui écrit telles quelles les couleurs, tailles, places et textes des trois maquettes, dans les deux factions. `test_offer_sheet_v313.gd` (38 969 contrôles) attend désormais les aperçus sur la miniature pour les six offres concernées.
  - **Règle de la Forge** : 64 défenses de trois emplacements (niveaux 0 à 3) et 6 défenses de six emplacements à la Grotte aux Cristaux, dans les deux factions : la fin de vague gagnée jouée fait monter d'un niveau, sans or, le défenseur annoncé par l'aperçu, et lui seul.
  - **Règle des zones** : sur les 181 cartes de la campagne, chaque route (335 routes en tout), dans les deux factions, avec les règles actuelles et les anciennes, pour les trois offres : le bonus de dégâts du combat s'applique d'un côté de la limite annoncée et pas de l'autre (à 0,1 % près). Le tracé couvre exactement la part annoncée de la route, mesurée sur le plateau, et son report sur la miniature suit la projection de la miniature.
  - **Forge ardente** : égalité entre deux défenseurs identiques, bénéficiaire de niveau 2, tous au niveau 3, plateau vide, six défenseurs à la Grotte aux Cristaux ; repère doré sur le seul bénéficiaire. Le choix ne change rien ; la fin de vague fait monter le défenseur montré.
  - **Promotion et Ascension** : cinq défenses chacune (plusieurs niveaux, six défenseurs, aucun bénéficiaire, plateau vide) ; le choix donne les niveaux annoncés, sans or ni prix payé changé. Les statistiques s'atteignent en faisant défiler ; l'aperçu repart du haut à la réouverture.
  - **Zones d'effet** : les trois offres au Gué (une entrée) et à la Grotte aux Cristaux (trois entrées), règles actuelles et anciennes ; boutons, styles, une seule entrée choisie, zone de chaque entrée, entrée gardée tant que la fiche n'est pas refaite. Au clavier, la flèche droite passe à l'entrée suivante et la validation la choisit. Le tracé est dessiné avant le décor.
  - Pour chaque cas, l'aperçu ne change rien à la partie ; seuls les boutons d'entrée captent la souris. La fiche de la Forge est gardée tant que rien ne change, refaite quand la défense change, avec le repère sur le nouveau bénéficiaire.
  - Le test tient en 96 images, sous la limite de 120 de la régression : une première version en demandait 136 et n'aurait pas fini dans la régression ; corrigé avant la campagne de défauts ci-dessous.
- **Défauts introduits exprès** : 154, tous détectés par un contrôle en échec (dix aussi par une erreur de script). Exemples : titre de la Forge sans « gagnée », apostrophe droite dans le titre des zones, Forge hors des aperçus seuls, cadre doré ; repères : losange doré de 8 px, losange ouvert, tous les repères dorés, repère sur l'emplacement suivant, miniature de la faction adverse ou d'une autre carte ; Forge : carte de 440 px, « Offert », deux niveaux gagnés, bénéficiaire du modèle ignoré ; niveaux : pas de 40 px, statistiques à y = 276, tous les défenseurs listés, titre au singulier ; zones : seuil de la règle ignoré, « Avant » et « Après » inversés, boutons même sur une seule entrée, aucune entrée choisie, boutons hors du clavier, tracé mesuré sur la miniature, tracé dessiné sur le décor ; règles : Dernier rempart à 60 %, zones à +20 %, Embuscade de la Horde à 35 %, combat de Dernier rempart ou d'Embuscade codé à part, Forge au plus haut niveau ou au dernier emplacement à égalité, Forge jusqu'au niveau 4, fin de vague sans la règle partagée ; défilement gardé à l'ouverture. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt (19 925 et 38 969).
- **Comparaison aux images de Codex** : ses trois ateliers rejoués avec le jeu branché, dans les deux factions, avec les mêmes contrôles (8, 12 et 30). Les 88 images sont identiques au pixel près à ses maquettes rejouées sur la v0.314 (seul le numéro de version change). Pour Promotion et Ascension, la référence est sa maquette, dessinée par son atelier au-dessus des lignes par défenseur de la v0.313, à y = 278.
- **Lisibilité sur une carte à trois entrées** : Forge et Ascension capturées à la Grotte aux Cristaux, six défenseurs, dans les deux factions ; le repère doré se distingue des repères atténués.
- **Texte de l'aperçu inchangé** : 750 cas (75 offres, deux factions, cinq défenses) donnent le même texte en v0.314 et en v0.315.
- **Combat inchangé** : 268 parties rejouées (2 627 vagues) donnent la même empreinte en v0.314 et en v0.315, dont une variante qui force Dernier rempart, Embuscade, Dernier carré et la Forge ardente (125 niveaux gagnés par la Forge).
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 215 contrôles de sources (un de plus : `offer_maps.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 557 par le seul numéro de version, 5 par des variations d'animation (souverain touché dans les deux factions, compte à rebours et prévision, déjà connues ; un ennemi de l'écran de victoire de l'Alliance, rejoué deux fois : une reprise est identique à la v0.314, l'autre diffère des deux). Aucune capture du paquet ne montre les nouveaux aperçus : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 88 images rejouées et les quatre captures de la Grotte aux Cristaux, réunies en trois planches avant/après dans `design/essais/offres_v0315/`, et les cinq écarts d'animation du paquet.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les titres et libellés des aperçus sont ceux des maquettes. Ils restent des habillages de prototype à confirmer.
- Pendant la phase des bonus, la défense ne peut pas changer en partie. L'aperçu est tout de même refait si elle change, ce que le test vérifie en passant par la phase de préparation.
