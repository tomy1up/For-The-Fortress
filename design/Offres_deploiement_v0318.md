# Détail des offres : placement et composition de la défense (v0.318)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, deux maquettes de Codex du détail des offres (branche `art/codex`, lot v0.299) :
- **Placement** : Formation serrée (R-26) et Francs-tireurs (R-27), commit `0e146cdd`, fiche `Visuels_Placement_Fiches_Offres_v0299.md` ;
- **Composition** : Armée variée (R-28), Doctrine unique (H-08) et Supériorité numérique (H-09), commit `743c0097`, fiche `Visuels_Composition_Fiches_Offres_v0299.md`.

Branchement demandé le 9 décembre 2026 (« Oui, v0.318 »). Les maquettes acceptées des lots v0.299 et v0.300 sont branchées par familles. Reste, pour la version suivante : Cibles (`479d1833`, R-12, R-34, R-35 et R-46) et Ralentissement (`993e260c`, R-40 et R-60). Hiver éternel attend toujours l'avis du porteur.

**Aucune règle ni valeur de jeu ne change.** Les distances et les gains de Formation serrée, Francs-tireurs et Armée variée, jusqu'ici écrits dans le calcul du combat, y sont maintenant nommés (`TIGHT_REACH`, `LONE_REACH`, `MIXED_STEP`…), avec les mêmes valeurs. Le détail des offres lit ces valeurs.

## Ce qui change dans le détail d'une offre

| Offre | Aperçu | Place | Titre de la zone |
| --- | --- | --- | --- |
| Formation serrée, Francs-tireurs | miniature de la carte avec les bénéficiaires en doré, voisins reliés pour Formation serrée ; à droite, nombre de bénéficiaires, condition, gain et portraits | seule ; lignes des défenseurs concernés dessous | « Bénéficiaires avec la disposition actuelle » |
| Armée variée, Doctrine unique, Supériorité numérique | ce que le bonus compte (types, familles ou défenseurs), gain obtenu, règle, groupes de portraits | au-dessus des lignes des défenseurs | « Bonus avec la composition actuelle » |

La description complète du bonus reste en tête du détail.
- **Placement** : les lignes des défenseurs concernés (v0.313) suivent sous la légende « Statistiques des défenseurs concernés ». Sans bénéficiaire, la miniature reste seule.
- **Composition** : les lignes des défenseurs suivent sous l'encart, ou le reste du texte s'il n'y a pas de défenseur concerné.

## Comment les valeurs sont calculées

Nouveau script `offer_deployment.gd`, en lecture seule :
- **Bénéficiaires du placement** : `bonus_beneficiaries`, les défenseurs dont le bonus change les statistiques. Pour Formation serrée, deux bénéficiaires sont reliés s'ils sont à 3 de distance ou moins l'un de l'autre.
- **Condition et gain du placement** : valeurs nommées de la règle du combat. Formation serrée donne +15 % si un autre défenseur est à 3 de distance ou moins. Francs-tireurs donne +25 % et +0,5 de portée sans autre défenseur à 4,2 ou moins.
- **Groupes de la composition** :
  - types de défenseurs pour Armée variée (un portrait par type et « ×N ») ;
  - familles pour Doctrine unique, spécialisations comprises (tous les portraits, groupés par famille) ;
  - un groupe par défenseur pour Supériorité numérique.

  Les groupes suivent l'ordre des emplacements.
- **Gain de la composition** : lu sur `_extra_bonus_effects`, la règle que `get_stats` applique, pour le déploiement actuel. Le rappel de la règle vient des valeurs nommées et des taux héroïques en vigueur (`hv`).
- Les valeurs sont calculées à l'ouverture de l'offre, comme les autres aperçus. Elles sont gardées tant que la défense ne change pas.

Valeurs avec les règles actuelles, dans les deux factions :
- **Formation serrée** : +15 % de dégâts. À la Grotte aux Cristaux, avec deux défenseurs voisins et un isolé : « 2 défenseurs en doré », reliés en pointillé.
- **Francs-tireurs** : +25 % de dégâts et +0,5 de portée. Au Gué, avec trois défenseurs éloignés : « 3 défenseurs en doré ».
- **Armée variée** : +5 % par type, +20 % au plus (quatre types). Avec deux archers et une sentinelle : « Types de défenseurs déployés · 2 », +10 %.
- **Doctrine unique** : +80 % si l'armée n'a qu'une famille (+50 % avec les anciens taux héroïques), sinon +0 %. En jeu, l'offre n'est tirée qu'avec une seule famille déployée, ou sans défenseur (règle de tirage inchangée).
- **Supériorité numérique** : +15 % par défenseur (+10 % avec les anciens taux). Avec six défenseurs : +90 %.

## Placement (0e146cdd)

![Formation serrée et Francs-tireurs en v0.317 et en v0.318, dans les deux factions](essais/offres_v0318/Formation_serree_et_Francs_tireurs.png)

Une fiche de 994 × 234 px :
- **Miniature** de 539 × 230 px. Chaque défenseur posé a un losange. Celui d'un bénéficiaire est doré (`f5cb70`, 9 × 5,2 px, trait de 3 px), les autres sont atténués (`83ac9d`, 6 × 3,2 px).
- **Voisins de Formation serrée** : pointillé de 4,5 px foncé (`172722`) puis 2,5 px doré, tirets de 6 px, sous le décor et les repères.
- **À droite** :
  - « N défenseurs en doré » en 21 px doré, ou « Aucun défenseur concerné » en `b1c5b9` ;
  - la condition (« Voisin à 3 ou moins », « Aucun voisin à 4,2 ou moins ») et le gain en 17 px ;
  - un portrait de 48 × 52 px par bénéficiaire, au pas de 61 px.
- **Dessous** : « Statistiques des défenseurs concernés » en 14 px à y = 248, puis les lignes à y = 278.

## Composition (743c0097)

![Armée variée, Doctrine unique et Supériorité numérique en v0.317 et en v0.318, dans les deux factions](essais/offres_v0318/Composition_de_la_defense.png)

Un encart en tête de la fiche, 157 px réservés :
- **En-tête** : le pictogramme des dégâts (24 px) avec le repère du bonus (16 px : types, famille unique, nombre), puis :
  - « Types de défenseurs déployés · N », « Familles déployées · N » ou « Défenseurs déployés · N » en 20 px ;
  - « +N % aux dégâts » en 20 px, gris s'il est nul ;
  - la règle en 15 px (« +5 % par type · +20 % maximum », « Une seule famille requise », « +15 % par défenseur »).
- **Groupes** : cadres de 70 px de haut à y = 72 (fond `1f3128`, bord `536b55`), 14 px plus 48 px par portrait de large (103 px au moins), 11 px entre eux. Portraits de 42 × 49 px. Pour Armée variée, un portrait de niveau 1 par type et « ×N » en 16 px.
- **Sans défenseur** : « Aucun défenseur déployé » en 16 px.

Six défenseurs au plus par carte (vérifié sur les 181 cartes) : les portraits et les groupes tiennent toujours dans la zone.

## Code

- **Nouveau `offer_deployment.gd`**, déclaré dans les trois listes d'export :
  - les valeurs des deux maquettes ;
  - `facts`, qui lit les bénéficiaires, les groupes et les gains ;
  - la miniature à liens `LinkMap`, qui dessine dans l'accroche `_draw_route_marks` de la v0.315 ;
  - le dessin des deux aperçus.
- **`valley_model.gd`** : valeurs nommées `TIGHT_REACH`, `TIGHT_BONUS`, `LONE_REACH`, `LONE_BONUS`, `LONE_RANGE`, `MIXED_STEP` et `MIXED_TYPES`. Elles sont lues par le calcul du combat et par le tirage des offres, à la place des nombres écrits. Les valeurs ne changent pas.
- **`offer_cartouches.gd`** : passe les cinq offres à `offer_deployment.gd`.
- **`offer_sheet.gd`** :
  - le placement forme la fiche avec sa miniature et les lignes des bénéficiaires, comme Promotion et Ascension (v0.315) ;
  - la composition se place au-dessus des lignes des défenseurs, comme le Pacte de sang (v0.314).
- **Tests** : nouveau `test_offer_sheet_v318.gd`. `test_offer_sheet_v313.gd` attend désormais les deux aperçus.

## Écarts avec les maquettes

- **Valeurs lues sur le jeu** : les ateliers de Codex écrivaient les distances (3 et 4,2), les gains (+15 %, +25 %, +0,5, +5 % par type, +20 %) et le gain de la composition. Le jeu les lit sur la règle du combat, avec les mêmes résultats.
- **Lignes des défenseurs** : les maquettes datent d'avant les lignes par défenseur de la v0.313.
  - Pour le placement, ces lignes prennent la place du texte sous la légende des statistiques.
  - Pour la composition, elles se placent sous l'encart, à 157 px, comme le texte de la maquette.
- **Unité héroïque** : le Paladin du Rempart et le Seigneur de guerre n'appartiennent à aucune famille de base. La règle du combat les compte comme un type et une famille à part ; l'aperçu fait de même (cas absent des ateliers).

## Contrôles

- Régression complète : 202 suites sur 202, 2 021 385 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v318.gd` (27 644 contrôles, 32 images), qui écrit telles quelles les couleurs, tailles, places et textes des deux maquettes, dans les deux factions. `test_offer_sheet_v313.gd` (38 813 contrôles) attend désormais la miniature du placement et l'encart de la composition.
  - **Placement égal au combat sur les 181 cartes de la campagne** : quatre déploiements par carte (tous les emplacements, un sur deux, un défenseur seul, le premier et le dernier), factions alternées, 1 448 cas. Les bénéficiaires sont ceux que donnent les distances au plus proche voisin (3 ou moins, plus de 4,2). Les liens relient exactement les bénéficiaires à 3 ou moins, et chaque bénéficiaire de Formation serrée a un lien. Après le choix, les dégâts directs des bénéficiaires augmentent de 15 % ou 25 %, la portée de 0,5 pour Francs-tireurs, et rien ne change pour les autres.
  - **Composition égale au combat**, dans les deux factions, avec les taux héroïques actuels et anciens : neuf déploiements (aucun défenseur, une seule famille, deux ou trois familles, cinq types avec l'unité héroïque, unité héroïque seule), 108 cas. Groupes, gain et règle sont ceux attendus ; après le choix, les dégâts directs de chaque défenseur augmentent exactement du gain affiché.
  - **Dessin** : seize cas de placement (défenseur seul, trois isolés, déploiement mixte de la Grotte aux Cristaux, carte pleine) et vingt-quatre de composition (aucun défenseur, trois défenseurs de deux types, six défenseurs dont un spécialisé, deux familles). Chaque miniature, losange, pointillé, portrait, cadre et libellé à sa place, à sa taille, avec son encre ; lignes des bénéficiaires à y = 278, lignes des défenseurs ou texte à y = 157 ; barre de défilement seulement quand des lignes suivent ; rien ne capte la souris. La fiche est gardée tant que rien ne change et refaite après un achat.
  - Pour chaque cas, l'aperçu ne change rien à la partie (or, PV, bonus, défenseurs, ennemis, vague, journal, tirage aléatoire).
  - Le test tient en 32 images, sous la limite de 120 de la régression.
- **Défauts introduits exprès** : 113, dont 112 détectés par un contrôle en échec. Exemples : une des cinq offres hors de son aperçu ou à la mauvaise place ; titres changés ; encres, tailles et places des libellés, portraits, cadres et légendes décalées d'un ou deux pixels ; tous les défenseurs en doré ; voisins reliés jusqu'à 4,2 ; pointillé doré seul ou sous le foncé ; condition ou gain de Formation serrée pour Francs-tireurs ; portée oubliée ; « 4.2 » à l'anglaise ; Doctrine comptée par types, Supériorité par types ; gain lu sur les malédictions ; plafond de cinq types ; « ×1 » ; règles du combat changées (Formation serrée à 3,5 ou +20 %, Francs-tireurs à 4 ou +0,6 de portée, cinq types d'Armée variée). Le défaut restant (portrait d'un type d'Armée variée avec la spécialisation du défenseur) ne change rien à l'écran : un portrait de niveau 1 n'a pas d'insigne. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt (27 644 et 38 813).
- **Comparaison aux images de Codex** : ses deux ateliers rejoués avec le jeu branché, dans les deux factions. Les 68 images (24 de placement, 44 de composition) sont identiques au pixel près à ses maquettes rejouées sur la v0.317, seul le numéro de version masqué. Pour le placement, la référence est sa fiche à la place du détail ; pour la composition, son encart dessiné en tête des lignes par défenseur de la v0.313, décalées de 157 px comme son texte.
- **Règles inchangées** : `valley_model.gd` nomme les distances et les gains de Formation serrée, Francs-tireurs et Armée variée, avec les mêmes valeurs, lues par le combat et le tirage des offres. Toutes les suites d'équilibrage et de rejeu passent sans changement.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 218 contrôles de sources (un de plus : `offer_deployment.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 557 par le seul numéro de version, 5 par des variations d'animation déjà vues à la v0.317, aux mêmes endroits (souverain touché dans les deux factions, compte à rebours, prévision de vague et du boss). Aucune capture du paquet ne montre les nouveaux aperçus : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 68 images rejouées, réunies en deux planches avant/après dans `design/essais/offres_v0318/`, et les cinq écarts d'animation du paquet.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés, couleurs et tailles sont ceux des maquettes. Ils restent des habillages de prototype à confirmer.
- Les aperçus isolent l'effet du bonus proposé. Ils ne tiennent pas compte des autres bonus du joueur, dont les dégâts s'ajoutent.
- Le pointillé des voisins est vérifié par les traits que le jeu calcule et par la comparaison des images ; les tests, sans rendu, ne lisent pas les pixels.
