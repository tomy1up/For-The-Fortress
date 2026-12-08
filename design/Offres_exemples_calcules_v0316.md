# Détail des offres : exemples calculés par le jeu (v0.316)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, quatre maquettes de Codex du détail des offres (branche `art/codex`, lot v0.299) :
- **Seuils de PV** de Premier sang et Coup de grâce (R-31, R-32) : commit `b381e1a6`, fiche `Visuels_Seuils_PV_Fiches_Offres_v0299.md` ;
- **Perce-armures** (H-10) : commit `53a1c48c`, fiche `Visuels_Perce_Armures_Fiche_Offre_v0299.md` ;
- **Champions et boss** de Chasseur de champions et Prime des champions (H-01, H-02) : commit `be94bd1c`, fiche `Visuels_Champions_Fiches_Offres_v0299.md` ;
- **Exécution** (R-45) : commit `a365a5fd`, fiche `Visuels_Execution_Fiche_Offre_v0299.md`.

Branchement demandé le 8 décembre 2026 (« Oui, v0.316 »). Les maquettes acceptées des lots v0.299 et v0.300 sont branchées par familles, comme le lot v0.298 l'a été en trois versions. Cette version prend les quatre maquettes qui montrent des **exemples calculés par le jeu**. Restent, pour les versions suivantes :
- Frénésie (`c95fe853`, R-56), Moral (`97116a3d`, R-33) et Rage (`8a40f08c`, R-49) ;
- Placement (`0e146cdd`, R-26 et R-27) et Composition (`743c0097`, R-28, H-08 et H-09) ;
- Cibles (`479d1833`, R-12, R-34, R-35 et R-46) et Ralentissement (`993e260c`, R-40 et R-60).

Hiver éternel attend toujours l'avis du porteur.

**Aucune règle ni valeur de jeu ne change.** Aucun fichier du moteur n'est modifié. Les exemples sont calculés par les fonctions du combat, sans rien changer à la partie en cours. Le texte de l'aperçu reste calculé à l'identique et reste en place, caché, sous les exemples.

## Ce qui change dans le détail d'une offre

| Offre | Exemples | Titre de la zone |
| --- | --- | --- |
| Premier sang, Coup de grâce | deux jauges de part et d'autre du seuil, seul l'état qui donne le bonus est mis en évidence | « Exemples pour un ennemi à 100 PV maximum » |
| Perce-armures | à gauche, un bouclier et un ennemi Blindé ; à droite, un ennemi lourd | « Exemples pour un tir direct de 20 dégâts de base » |
| Chasseur de champions | dégâts contre un champion mutant et contre le boss | « Exemples pour un tir de 20 dégâts de base » |
| Prime des champions | butin d'un champion mutant et du boss | « Exemples de butin à l’élimination » |
| Exécution | quatre cibles : seuil exact, sous le seuil, boss, Revenant | « Exemples pour un coup de 1 PV sur des cibles à 100 PV maximum » |

La description complète du bonus reste en tête du détail. L'ancien texte d'aperçu de Premier sang, désormais caché, était trompeur dans la Horde : il disait « Les autres dégâts sont inchangés », alors que la règle de la Horde (v0.271) donne +40 % à tous les dégâts.

## Comment les exemples sont calculés

Nouveau script `offer_examples.gd` :
- **Seuils de PV** : la règle `_victim_bonus` du combat est lue sur la partie en cours pour un ennemi d'exemple à 100 PV maximum, sur le tir direct, les rebonds et explosions et les malédictions. Le gain et la mention « Tous les dégâts » ou « Dégâts directs » en viennent.
- **Perce-armures, champions et boss, Exécution** : les tirs et les coups sont joués sur un **modèle d'essai**, avec la faction et les versions des règles de la partie, champions actifs, et les seuls bonus de l'exemple. Le jeu passe par les fonctions du combat : `damage_for` pour les dégâts, `_apply_damage` pour les boucliers, l'élimination, le butin, l'exécution et la relève du Revenant. La partie en cours n'est jamais touchée.
- Les valeurs sont calculées une fois à l'ouverture de l'offre, comme les autres aperçus, puis gardées tant que rien ne change.

Valeurs obtenues avec les règles actuelles, dans les deux factions :
- Premier sang : +25 % sur les dégâts directs dans l'Alliance, +40 % sur tous les dégâts dans la Horde, à 100 PV sur 100 seulement ; Coup de grâce : +30 % sur tous les dégâts à 49 PV, rien à 50 PV.
- Perce-armures : bouclier de 20 points, 0 puis 20 PV retirés, et le bouclier reste en place ; ennemi Blindé, 14 puis 20 ; ennemi lourd, 20 puis 30 (+50 %).
- Chasseur de champions : 20 puis 40 dégâts contre le champion mutant et contre le boss (+100 %).
- Prime des champions : +50 or par champion, butin doublé inclus (6 puis 56 or sur un fantassin ou un guerrier devenu champion) ; butin du boss inchangé (40 or).
- Exécution : à 11 PV, le coup laisse 10 PV et l'ennemi survit ; à 10 PV, il passe à 9 et l'ennemi est exécuté ; le boss reste à 9 PV ; le Revenant est exécuté puis se relève à 50 PV.

## Seuils de PV (b381e1a6)

![Premier sang et Coup de grâce en v0.315 et en v0.316, dans les deux factions](essais/offres_v0316/Seuils_de_PV.png)

Deux cadres de 414 × 125 px au pas de 434 px (fond `1d3028`) :
- en tête, le cœur (24 px), la condition (« PV au maximum », « PV entamés », « À la moitié des PV », « Sous la moitié des PV ») et « 100 / 100 PV » aligné à droite, en 17 px ;
- une jauge de 384 × 9 px (fond `43524a`, remplissage `a4bf81`) ;
- le pictogramme des dégâts, puis « +25 % · Dégâts directs », « +40 % · Tous les dégâts » ou « Bonus inactif » en 17 px.

L'état qui donne le bonus a le bord `809770`, le pictogramme allumé et la lecture en vert `d8e8cc`. L'autre état a le bord `4b6154`, le pictogramme à 63 % d'opacité et la lecture en `b1c5b9`.

## Perce-armures (53a1c48c)

![Perce-armures en v0.315 et en v0.316, dans les deux factions](essais/offres_v0316/Perce_armures.png)

Deux cadres de 482 × 170 px, le second à x = 500 :
- « Protections ignorées », avec le pictogramme Perce-armures : « Bouclier de 20 points » et « Ennemi Blindé », chacun avec « 0  →  20 PV retirés » en vert ; « Le bouclier reste en place. » en 14 px, affiché seulement si le moteur garde le bouclier ;
- « Dégâts contre les lourds », avec le pictogramme des dégâts et la pastille « Lourds » : « +50 % de dégâts » en 22 px, puis « Ennemi lourd sans protection » et « 20  →  30 PV retirés ».

La pastille « Lourds » accompagne aussi l'icône des dégâts dans la bande de l'offre depuis la v0.297 : la demande de Codex est donc satisfaite des deux côtés.

## Champions et boss (be94bd1c)

![Chasseur de champions et Prime des champions en v0.315 et en v0.316](essais/offres_v0316/Champions_et_boss.png)

Deux cadres de 460 × 112 px au pas de 480 px :
- le portrait de l'ennemi (62 × 70 px) avec sa pastille : champions pour le champion mutant, vague finale pour le boss ;
- le nom en 18 px : « Champion mutant », puis le boss de la faction adverse (« Chef de guerre orc » contre l'Alliance, « Maréchal de l’Alliance » contre la Horde) ;
- le résultat en 19 px, puis le détail en 14 px : « +100 % de dégâts » et « 20 → 40 dégâts », ou « +50 or par champion » et « 6 → 56 or · butin doublé inclus ».

Le cadre où le bonus agit a le bord `738e68` et le résultat en vert. Pour la Prime des champions, le boss affiche « Butin inchangé » et « 40 or dans cet exemple ».

## Exécution (a365a5fd)

![Exécution en v0.315 et en v0.316, dans les deux factions](essais/offres_v0316/Execution.png)

Quatre cadres de 473 × 86 px sur deux colonnes (x = 0 et 492, y = 0 et 101) :
- le portrait de l'ennemi (47 × 63 px) ;
- l'intitulé (« Seuil exact », « Sous le seuil », le nom du boss, « Revenant ») et « 11 → 10 PV » en 17 px ;
- le pictogramme d'exécution ou le cœur, puis le résultat en 16 px : « Survit à 10 % de ses PV », « Exécuté », « Le boss est immunisé à l’exécution », « Exécuté, puis se relève à 50 PV ».

Les flèches montrent les PV après le coup, avant l'exécution. Un cadre exécuté a le bord `738e68` et le résultat en vert.

## Code

- **Nouveau `offer_examples.gd`**, déclaré dans les trois listes d'export : valeurs des quatre maquettes, `facts` (exemples calculés par le jeu), le modèle d'essai et le dessin de chaque famille.
- **`offer_cartouches.gd`** : passe les six offres à `offer_examples.gd`.
- **`offer_sheet.gd`** : les exemples forment une fiche seule, avec le titre de leur zone.
- **Tests** : nouveau `test_offer_sheet_v316.gd`. `test_offer_sheet_v313.gd` attend désormais les exemples pour ces six offres.

## Écarts avec les maquettes

- **Règles historiques** : les fiches de Codex demandent d'aligner la description sur les anciens taux quand ils sont présentés. Les anciennes règles ne servent qu'à rejouer d'anciens rapports, sans interface : la description garde donc ses valeurs actuelles, comme en v0.315. Les exemples lisent les règles de la partie ; leurs images avec les anciennes règles sont identiques à celles de Codex.
- **« Le bouclier reste en place. »** : la maquette l'écrit toujours ; le jeu ne l'écrit que si le tir joué laisse le bouclier intact, ce qui est le cas avec les règles actuelles et anciennes.
- **Butin du boss** : la maquette écrivait « Butin inchangé » d'office ; le jeu compare les butins joués avec et sans le bonus, et écrirait le gain s'il en existait un.

## Contrôles

- Régression complète : 200 suites sur 200, 1 992 481 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v316.gd` (849 contrôles), qui écrit telles quelles les couleurs, tailles, places et textes des quatre maquettes, dans les deux factions. `test_offer_sheet_v313.gd` (39 042 contrôles) attend désormais les exemples pour les six offres concernées.
  - **Exemples égaux à la partie jouée**, dans les deux factions, avec les règles actuelles et les anciennes : chaque tir et chaque coup des exemples est rejoué sur une vraie partie de campagne en Héroïque (champions actifs, défenseur posé, tir de 20 dégâts de base comme dans les ateliers de Codex), sans et avec le bonus ; dégâts, PV retirés, butin et exécution sont les mêmes.
  - **Seuils de PV** : le gain affiché multiplie bien les dégâts du combat sur le tir direct, les rebonds et explosions et les malédictions ; la condition est vérifiée de part et d'autre des seuils (100 % et 99,9 % des PV maximum ; 50 %, 49,9 % et 49 %), avec des PV maximum entiers ou fractionnaires (13,68, 100 et 225), soit 360 évaluations de la règle du combat.
  - **Exécution** : les quatre coups des exemples, joués dans une partie qui a choisi le bonus, donnent les cas montrés ; sans le bonus, rien n'est achevé. Cas limites du moteur : Revenant déjà relevé, coup absorbé par un bouclier, coup sans dégâts et coup fatal ne comptent pas comme exécution ; un coup de 1,01 PV depuis 11 PV exécute.
  - **Dessin** : les six offres dans les deux factions ; cadres, bords, pictogrammes, portraits des ennemis de la faction adverse, jauges, opacité du pictogramme éteint, tailles et encres des libellés, titre de la zone, aucune barre de défilement, rien ne capte la souris. Le texte de l'aperçu reste calculé à l'identique sous les exemples. La fiche est gardée tant que rien ne change.
  - Pour chaque cas, les exemples ne changent rien à la partie (or, PV, bonus, défenseurs, ennemis, journal, tirage aléatoire).
  - Le test tient en 24 images, sous la limite de 120 de la régression.
- **Défauts introduits exprès** : 145, tous détectés par un contrôle en échec (un aussi par une erreur de script). Exemples : titres au singulier ou sans « direct », apostrophe droite, exécution hors des aperçus seuls, Coup de grâce ou Prime des champions hors des offres ; ennemis d'exemple à 120 PV, tir de 25, bouclier de 15, coup de 2 PV, boss remplacé par un lourd, faction de l'exemple fixe ; seuils : jauge de 8 px, PV entamés à 98, gain lu sur les rebonds, toujours « Tous les dégâts », PV alignés à gauche, pictogramme toujours allumé ; Perce-armures : second tir sans le bonus, lourd remplacé par un ennemi ordinaire, gain du Chasseur, bouclier non posé, modèle d'essai sans champions ou aux règles actuelles, note jamais montrée ; champions : exemple sans champion, ennemi non éliminé, champion Blindé, portrait de l'autre faction, boss au portrait ordinaire ; Exécution : seuil exact à 12 PV, sans Revenant, journal mal lu, coups sans le bonus, boss jamais immunisé, noms de l'autre faction ; exemples non raccordés ou placés sous le texte. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt (849 et 39 042).
- **Comparaison aux images de Codex** : ses quatre ateliers rejoués avec le jeu branché, dans les deux factions, avec les règles actuelles et anciennes. Les 38 images sont identiques au pixel près à ses maquettes rejouées sur la v0.315 (seul le numéro de version change).
- **Moteur inchangé** : aucun fichier du moteur ni de `main.gd` n'est modifié ; le combat et le texte de l'aperçu sont donc ceux de la v0.315.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 216 contrôles de sources (un de plus : `offer_examples.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 556 par le seul numéro de version, 6 par des variations d'animation (souverain touché dans les deux factions, compte à rebours et prévision, déjà connues ; un ennemi qui disparaît dans la prévision du boss et dans l'écran de victoire de l'Alliance : rejoués une fois, ces deux cas diffèrent encore, dans la même zone, des deux versions). Aucune capture du paquet ne montre les nouveaux exemples : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 38 images rejouées, réunies en quatre planches avant/après dans `design/essais/offres_v0316/`, et les six écarts d'animation du paquet.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les titres, libellés et valeurs d'exemple (100 PV, tir de 20, coup de 1 PV) sont ceux des maquettes. Ils restent des habillages de prototype à confirmer.
- Les exemples ne tiennent pas compte des améliorations, des talents ni des autres bonus du joueur : ils isolent l'effet du bonus proposé, comme le disent leurs titres.
