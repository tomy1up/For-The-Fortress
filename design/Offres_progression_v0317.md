# Détail des offres : bonus de dégâts qui grandissent (v0.317)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, trois maquettes de Codex du détail des offres (branche `art/codex`, lot v0.299) :
- **Frénésie sanguinaire** (R-56) : commit `c95fe853`, fiche `Visuels_Frenesie_Fiche_Offre_v0299.md` ;
- **Moral montant** (R-33) : commit `97116a3d`, fiche `Visuels_Moral_Fiche_Offre_v0299.md` ;
- **Rage du désespoir** (R-49) : commit `8a40f08c`, fiche `Visuels_Rage_Fiche_Offre_v0299.md`.

Branchement demandé le 8 décembre 2026 (« Oui, v0.317 »). Les maquettes acceptées des lots v0.299 et v0.300 sont branchées par familles. Après les exemples calculés de la v0.316, cette version prend les trois bonus de dégâts qui grandissent pendant la partie. Restent, pour les versions suivantes :
- Placement (`0e146cdd`, R-26 et R-27) et Composition (`743c0097`, R-28, H-08 et H-09) ;
- Cibles (`479d1833`, R-12, R-34, R-35 et R-46) et Ralentissement (`993e260c`, R-40 et R-60).

Hiver éternel attend toujours l'avis du porteur.

**Aucune règle ni valeur de jeu ne change.** Aucun fichier du moteur n'est modifié. Les valeurs sont lues sur la règle du combat, sans rien changer à la partie en cours.

## Ce qui change dans le détail d'une offre

| Offre | Aperçu | Place | Titre de la zone |
| --- | --- | --- | --- |
| Frénésie sanguinaire | éliminations depuis le début de la partie, bonus acquis dès le choix, jauge jusqu'au plafond | au-dessus des lignes des défenseurs | « Avec votre défense actuelle » |
| Moral montant | une tuile par vague restante, de la prochaine à la dixième | seul, à la place des lignes | « Bonus de dégâts dans les vagues restantes » |
| Rage du désespoir | PV de la forteresse et PV manquants, puis bonus qu'ils donnent | au-dessus des lignes des défenseurs | « Avec votre défense actuelle » |

La description complète du bonus reste en tête du détail. Pour Frénésie et Rage, les lignes des défenseurs (v0.313) restent sous l'encart, ou le reste du texte s'il n'y a pas de défenseur concerné. Pour Moral, la frise remplace ces lignes : l'ancien aperçu, désormais caché, se fondait sur la vague qui vient de se terminer. À la fin de la vague 4, il montrait +6 % (8 → 8,48 pour l'archer elfe), alors que la vague 5 se joue à +8 %.

## Comment les valeurs sont calculées

Nouveau script `offer_growth.gd`. Les gains viennent de `_extra_bonus_effects`, la règle du combat que `get_stats` applique aux défenseurs :
- **État actuel** : la règle est lue sur la partie en cours (éliminations de Frénésie, PV de la forteresse pour Rage), sans la modifier.
- **Autres états** : la règle est lue sur un modèle d'essai de même faction et de mêmes règles, placé dans l'état voulu. Ce sont les vagues restantes de Moral, le plafond et le pas de chaque bonus, et la première élimination où Frénésie atteint son plafond.
- La dernière vague est celle de la campagne (`Campaign.WAVES`, dix vagues).
- Les valeurs sont calculées à l'ouverture de l'offre, comme les autres aperçus, puis gardées tant que rien ne change. Le nombre d'éliminations de la partie rejoint les données qui font refaire l'aperçu (`main.gd`). En jeu, il ne change pas pendant un choix.

Valeurs obtenues avec les règles actuelles, dans les deux factions :
- **Frénésie** : +1 % par élimination depuis le début de la partie, +50 % au plus. À 17 éliminations : +17 % dès le choix, encore 33 éliminations. À 49 : +49 %, encore une. À partir de 50 : « Plafond atteint », le compteur gardant le total réel (73 ennemis éliminés, +50 %).
- **Moral** : +2 % par vague déjà jouée. Choisi à la fin de la vague 4 : +8 % en vague 5, puis +10, +12, +14, +16 et +18 % en vague 10. Choisi à la fin de la vague 2 : huit tuiles, de +4 à +18 %.
- **Rage** : +3 % par PV de forteresse manquant, +45 % au plus. À 12 PV sur 20 : 8 PV manquants, +24 %. À 5 PV sur 20 : 15 PV manquants, « Plafond atteint ». Forteresse intacte : +0 %.

## Frénésie sanguinaire (c95fe853)

![Frénésie sanguinaire en v0.316 et en v0.317, dans les deux factions](essais/offres_v0317/Frenesie_sanguinaire.png)

Un cadre de 640 × 110 px (fond `1f3128`, bord `6b825e`) en tête de la fiche, 124 px réservés :
- le pictogramme des dégâts (24 px) et le repère « par élimination » (16 px) ;
- « N ennemis éliminés » en 17 px, et « +N % aux dégâts dès le choix » en 18 px, aligné à droite (`d8e8cc`) ;
- une jauge de 608 × 8 px (`46554b`, remplissage `bfdca2`) sur l'échelle du plafond ;
- « Encore N éliminations pour atteindre le plafond » ou « Plafond atteint » en 14 px, et « +50 % max. » à droite (`d4c195`).

## Moral montant (97116a3d)

![Moral montant en v0.316 et en v0.317, dans les deux factions](essais/offres_v0317/Moral_montant.png)

Une tuile de 110 × 153 px par vague restante, au pas de 120 px (198 px en tout) :
- la prochaine vague est mise en évidence : fond `26372a`, bord `809770`, nom en `d4c195`, barre `d2e7b6` ;
- les suivantes ont le fond `1d3028`, le bord `496153`, le nom en `b1c5b9` et la barre `94ad80` ;
- « Vague N » en 15 px et « +N % » en 19 px, centrés ;
- une barre de 22 × 59 px (`46554b`), remplie depuis le bas sur l'échelle de la dixième vague ;
- sous la frise, le pictogramme des dégâts et « +2 points de bonus par vague jouée » en 15 px.

Les offres arrivent après les vagues 2, 4, 6 et 8 (3, 6 et 9 avec les anciennes règles) : huit tuiles au plus, qui tiennent dans la zone.

## Rage du désespoir (8a40f08c)

![Rage du désespoir en v0.316 et en v0.317, dans les deux factions](essais/offres_v0317/Rage_du_desespoir.png)

Deux cadres de 446 × 110 px (fond `1f3128`, bord `647e59`), séparés par une flèche en 21 px, 155 px réservés :
- « PV de la forteresse » : pictogramme de la forteresse, « N / M PV » en 18 px (`acd08c`), jauge de 414 × 8 px sur fond `654f48`, « N PV manquants » ou « Forteresse intacte » ;
- « Bonus de dégâts » : pictogramme des dégâts, « +N % » en 18 px (`f1cd88`), jauge sur fond `505442` à l'échelle du plafond, « +3 % par PV manquant · +45 % maximum » ou « Plafond atteint · +45 % maximum » ;
- dessous, « Les soins peuvent réduire le bonus. » en 14 px.

## Code

- **Nouveau `offer_growth.gd`**, déclaré dans les trois listes d'export : valeurs des trois maquettes, `facts` (lecture de la règle du combat), le modèle d'essai et le dessin de chaque famille.
- **`offer_cartouches.gd`** : passe les trois offres à `offer_growth.gd`.
- **`offer_sheet.gd`** : Moral forme une fiche seule, avec le titre de sa frise ; Frénésie et Rage se placent au-dessus des lignes des défenseurs, comme le Pacte de sang (v0.314).
- **`main.gd`** : le nombre d'éliminations de la partie rejoint la clé qui fait refaire l'aperçu.
- **Tests** : nouveau `test_offer_sheet_v317.gd`. `test_offer_sheet_v313.gd` attend désormais la frise de Moral et l'encart de Frénésie et de Rage ; `test_pictures_v292.gd` n'attend plus de lignes par défenseur sous Moral.

## Écarts avec les maquettes

- **Valeurs lues sur le jeu** : les ateliers de Codex écrivaient le plafond (+50 %, +45 %), le pas (+3 % par PV, +2 points par vague) et la dernière vague. Le jeu les lit sur la règle du combat, avec les mêmes résultats.
- **Lignes des défenseurs** : les maquettes datent d'avant les lignes par défenseur de la v0.313. L'encart de Frénésie et celui de Rage se placent au-dessus de ces lignes, à 124 et 155 px, comme le texte et les portraits des maquettes.
- Les textes reprennent ceux des maquettes, y compris « 0 ennemis éliminés » et le rappel des soins, toujours affiché.

## Contrôles

- Régression complète : 201 suites sur 201, 1 993 598 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v317.gd` (1 511 contrôles, 60 images), qui écrit telles quelles les couleurs, tailles, places et textes des trois maquettes, dans les deux factions. `test_offer_sheet_v313.gd` (38 641 contrôles) attend désormais la frise de Moral et l'encart de Frénésie et de Rage ; `test_pictures_v292.gd` (28 091 contrôles) n'attend plus de lignes par défenseur sous Moral.
  - **Valeurs égales au combat**, dans les deux factions, avec les règles actuelles et celles d'avant la v0.271, sur une vraie partie de campagne en Héroïque avec un défenseur posé. Pour chaque état, le bonus de dégâts directs du défenseur change, après le choix, exactement du gain affiché.
  - **Frénésie** : 0, 1, 17, 29, 49, 50 et 73 éliminations. Une élimination jouée ajoute 1 point ; le plafond est atteint après le nombre d'éliminations annoncé, et pas une élimination plus tôt.
  - **Moral** : choix en fin de vague 2, 4, 6 et 8. Chaque vague préparée ensuite donne le gain de sa tuile ; la vague 10 est la dernière et ne laisse aucune tuile. Les vagues d'offre des règles actuelles (2, 4, 6, 8) et anciennes (3, 6, 9) donnent huit tuiles au plus, qui tiennent dans la zone.
  - **Rage** : neuf états de forteresse (intacte, 8 et 14 PV manquants, plafond à 15 PV manquants et au-delà, 8 PV maximum, 24 PV maximum de part et d'autre du plafond). Après les réparations de fin de vague, l'aperçu et le bonus du combat suivent les PV soignés.
  - **Dessin** : quinze cas dans les deux factions ; chaque cadre, jauge, pictogramme et libellé à sa place, à sa taille, avec son encre et son alignement ; lignes des défenseurs ou texte placés sous l'encart, à 124 ou 155 px ; aucune barre de défilement, rien ne capte la souris. La fiche est gardée tant que rien ne change, refaite après une élimination ou une perte de PV.
  - Pour chaque cas, l'aperçu ne change rien à la partie (or, PV, bonus, défenseurs, ennemis, vague, éliminations, journal, tirage aléatoire).
  - Le test tient en 60 images, sous la limite de 120 de la régression.
- **Défauts introduits exprès** : 127, dont 126 détectés par un contrôle en échec. Exemples : Moral, Frénésie ou Rage hors des offres ou à la mauvaise place ; titre de la frise au singulier ; 120 ou 150 px réservés ; encres des libellés, gains, explications ou légendes changées ; gain tronqué ou lu sur les malédictions ; Frénésie : éliminations de la vague seulement, chemin compté depuis zéro, « 0 ennemi éliminé », jauge sur 100 %, « +50 % maximum » ; Moral : frise depuis la vague terminée ou jusqu'à la vague 9, échelle de la prochaine vague, barre depuis le haut, toutes les tuiles en évidence ; Rage : plafond lu à 10 PV manquants, pas lu à 2 PV, gain lu sur l'essai, jauges sur 20 PV ou 50 %, « Aucun PV manquant », sans rappel des soins ; éliminations hors de la clé de l'aperçu. Le défaut restant (valeur de Rage de 24 px de haut au lieu de 25) ne change rien à l'écran : le libellé garde sa hauteur minimale de 26 px. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt (1 511 et 38 641).
- **Comparaison aux images de Codex** : ses trois ateliers rejoués avec le jeu branché, dans les deux factions. Les 64 images (24 pour Frénésie, 16 pour Moral, 24 pour Rage) sont identiques au pixel près à ses maquettes rejouées sur la v0.316, seul le numéro de version masqué. Pour Frénésie et Rage, la référence dessine son encart en tête des lignes par défenseur de la v0.313, décalées de 124 et 155 px comme son texte ; pour Moral, sa frise remplace ces lignes.
- **Moteur inchangé** : aucun fichier du moteur n'est modifié ; `main.gd` ajoute seulement le nombre d'éliminations à la clé de l'aperçu. Le combat et le texte de l'aperçu sont donc ceux de la v0.316.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 217 contrôles de sources (un de plus : `offer_growth.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 556 par le seul numéro de version, 6 par des variations d'animation déjà vues à la v0.316, aux mêmes endroits (souverain touché dans les deux factions, compte à rebours, prévision de vague et du boss, écran de victoire de l'Alliance). Aucune capture du paquet ne montre les nouveaux aperçus : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 64 images rejouées, réunies en trois planches avant/après dans `design/essais/offres_v0317/`, et les six écarts d'animation du paquet.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés, couleurs et tailles sont ceux des maquettes. Ils restent des habillages de prototype à confirmer.
- Les aperçus isolent l'effet du bonus proposé. Ils ne tiennent pas compte des autres bonus du joueur, dont les dégâts s'ajoutent.
