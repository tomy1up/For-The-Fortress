# Détail des offres : ennemis visés et ralentissements (v0.319)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, deux maquettes de Codex du détail des offres (branche `art/codex`) :
- **Cibles** : Chasse aux colosses (R-12), Chasseurs de rapides (R-34), Briseurs de hordes (R-35) et Tueur de géants (R-46), commit `479d1833`, fiche `Visuels_Cibles_Fiches_Offres_v0299.md` ;
- **Ralentissement** : Chausse-trappes (R-40) et Temps suspendu (R-60), commit `993e260c`, fiche `Visuels_Ralentissements_Fiches_Offres_v0300.md`.

Branchement demandé le 9 décembre 2026 (« Oui, v0.319 »). Avec cette version, toutes les maquettes acceptées des lots v0.299 et v0.300 sont branchées. Hiver éternel (`16f48775`) attend toujours l'avis du porteur.

**Aucune règle ni valeur de jeu ne change.** Les ennemis visés par Chasse aux colosses, les gains des quatre bonus de cibles et l'allongement des ralentissements de Temps suspendu, jusqu'ici écrits dans le calcul du combat, y sont maintenant nommés (`COLOSSUS_TYPES`, `COLOSSUS_BONUS`, `FASTHUNT_BONUS`, `SMALLHUNT_BONUS`, `GIANTS_BONUS`, `STASIS_SLOW`), avec les mêmes valeurs. Le détail des offres lit ces valeurs.

## Ce qui change dans le détail d'une offre

| Offre | Aperçu | Place | Titre de la zone |
| --- | --- | --- | --- |
| Chasseurs de rapides, Briseurs de hordes, Tueur de géants | gain, puis une carte par ennemi visé prévu dans les vagues restantes, avec la vague où il revient | seule | « Ennemis concernés dans les vagues restantes » |
| Chasse aux colosses | même liste | au-dessus des lignes des défenseurs, sous la légende « Dégâts par défenseur » | « Ennemis concernés dans les vagues restantes » |
| Chausse-trappes, Temps suspendu | vitesse et durée du ralentissement au premier tir direct, sur une ligne de temps de 8 s ; pour Temps suspendu, les défenseurs dont le ralentissement s'allonge | seule | « Premier tir direct reçu · Une fois par ennemi » |

La description complète du bonus reste en tête du détail. Le texte de l'aperçu est gardé, caché sous la fiche.

## Comment les valeurs sont calculées

Nouveau script `offer_enemies.gd`, en lecture seule :
- **Ennemis visés** : la prévision des vagues restantes (`forecast_for_routes`, celle de l'écran de prévision), de la vague qui suit l'offre jusqu'à la dixième. Le filtre est celui de la règle du combat :
  - Chasse aux colosses : ours, unités lourdes, gardes d'élite et boss (les types de sa règle) ;
  - Chasseurs de rapides : les ennemis rapides ;
  - Briseurs de hordes : les petits ennemis ;
  - Tueur de géants : les ennemis lourds et le boss.

  Un ennemi par type, avec la première vague restante où il revient, dans l'ordre d'arrivée. Noms et portraits sont ceux des ennemis que la faction jouée affronte.
- **Gain** : valeur nommée de la règle du combat. Chasse aux colosses +20 %, Chasseurs de rapides +30 %, Briseurs de hordes +25 %, Tueur de géants +40 %.
- **Durée au premier tir direct** : 3 s pour Chausse-trappes, 8 s pour Temps suspendu, à vitesse ×0,6. C'est la durée que donne la règle du combat (`_trap_on_first_hit`). Si Temps suspendu est déjà acquis, Chausse-trappes affiche 8 s : Temps suspendu l'emporte en combat.
- **Défenseurs de Temps suspendu** : ceux dont `bonus_preview` change la durée de ralentissement. Avec les règles actuelles, le Mage de givre et le Chaman des marais passent de 3 à 4,5 s, le Paladin du Rempart de 1,5 à 2,25 s (×1,5).
- **Rapports d'avant la v0.254** (ennemis ralentis à leur apparition) : les deux offres de ralentissement gardent leur présentation de la v0.318.
- Les valeurs sont calculées à l'ouverture de l'offre, comme les autres aperçus. Elles sont gardées tant que la vague et la défense ne changent pas.

Sur les 200 missions, une offre vise au plus cinq ennemis (deux rangées de cartes). Chasseurs de rapides et Briseurs de hordes n'en visent aucun dans quelques missions sans petits ennemis ni ennemis rapides à venir.

## Cibles (479d1833)

![Tueur de géants, Chasse aux colosses, Chasseurs de rapides et Briseurs de hordes en v0.318 et en v0.319, dans les deux factions](essais/offres_v0319/Ennemis_vises.png)

- **En-tête** : « Dégâts +N % » en 20 px (`d8e8cc`), puis le pictogramme des dégâts (24 px) à x = 154.
- **Cartes** : 315 × 55 px (fond `1d3028`, sans bord), trois colonnes au pas de 331 px, rangées au pas de 61 px à partir de y = 39. Chaque carte porte :
  - le portrait de l'ennemi (42 × 39 px) ;
  - son nom en 16 px (`e0dbbf`) ;
  - « Dès la vague N » en 13 px (`b1c5b9`).
- **Sans ennemi prévu** : « Aucun ennemi prévu ne correspond à ce bonus. » en 16 px.
- **Chasse aux colosses** : « Dégâts par défenseur » en 14 px (`d4c195`) 8 px sous la liste, puis les lignes des défenseurs (v0.313) 40 px sous la liste. Sans défenseur, le reste du texte de l'aperçu.

## Ralentissement (993e260c)

![Chausse-trappes et Temps suspendu en v0.318 et en v0.319, dans les deux factions](essais/offres_v0319/Ralentissements.png)

- **Cadre** de 652 × 116 px (fond `1d3028`, bord `506e68`) :
  - le pictogramme du ralentissement (24 px) avec le repère du premier tir (16 px) ;
  - « Vitesse de l’ennemi ×0,6 » en 18 px (`d8e8cc`) ;
  - « N s de ralentissement » en 18 px (`a7e4f0`), aligné à droite.
- **Ligne de temps** de 605 × 9 px (`42564d`) pour 8 s. Elle est remplie en `95d4e4` sur la durée (227 px pour 3 s, toute la ligne pour 8 s) et se termine par un trait de 3 × 17 px (`c9f3f8`). Dessous, « Impact » et « Fin de cet effet » en 14 px.
- **Temps suspendu** : sous le cadre, une ligne par défenseur qui ralentit, au pas de 50 px. Chaque ligne porte le portrait du défenseur (40 × 44 px) et « Nom · 3 → 4,5 s » en 17 px. Suit « +50 % à la durée des ralentissements de vos défenseurs » en 14 px. Sans défenseur qui ralentit, cette phrase reste seule.

## Code

- **Nouveau `offer_enemies.gd`**, déclaré dans les trois listes d'export :
  - les valeurs des deux maquettes ;
  - `facts`, qui lit les ennemis visés, les gains, les durées et les défenseurs concernés ;
  - le dessin des deux aperçus.
- **`valley_model.gd`** : valeurs nommées `B_COLOSSUS`, `COLOSSUS_TYPES`, `COLOSSUS_BONUS`, `FASTHUNT_BONUS`, `SMALLHUNT_BONUS`, `GIANTS_BONUS` et `STASIS_SLOW`. Elles sont lues par le calcul du combat à la place des nombres écrits. Les valeurs ne changent pas.
- **`offer_cartouches.gd`** : passe les six offres à `offer_enemies.gd`.
- **`offer_sheet.gd`** :
  - les cibles et les ralentissements forment la fiche, comme les cartouches seuls (v0.314) ;
  - Chasse aux colosses se place au-dessus des lignes des défenseurs, comme le Pacte de sang (v0.314).
- **Tests** : nouveau `test_offer_sheet_v319.gd`. `test_offer_sheet_v313.gd` attend désormais les deux aperçus.

## Écarts avec les maquettes

- **Valeurs lues sur le jeu** : les ateliers de Codex écrivaient les gains, les durées et le ×1,5. Le jeu les lit sur la règle du combat, avec les mêmes résultats.
- **Chasse aux colosses sans ennemi visé** : l'atelier s'arrêtait à la liste vide. Le jeu garde « Dégâts par défenseur » et les lignes des défenseurs, ou le reste du texte.
- **Temps suspendu** : la maquette montrait un seul défenseur. Avec plusieurs défenseurs qui ralentissent, chacun a sa ligne, au pas de 50 px, et la phrase sur les +50 % passe sous la dernière. Sans défenseur qui ralentit, la phrase reste seule sous le cadre, alignée à gauche.
- **Chausse-trappes avec Temps suspendu acquis** : la frise montre les 8 s qui s'appliquent en combat (cas absent des ateliers).
- **Rapports d'avant la v0.254** : la présentation de la v0.318 est gardée, comme le demandait la fiche de Codex.
- **Non représentés**, comme dans les maquettes : les ennemis produits pendant le combat, le mode infini et la résistance des champions Insensibles.

## Contrôles

- Régression complète : 203 suites sur 203, 2 054 454 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v319.gd` (32 974 contrôles, 4 images), qui écrit telles quelles les couleurs, tailles, places et textes des deux maquettes, dans les deux factions. `test_offer_sheet_v313.gd` (38 907 contrôles) attend désormais les ennemis visés et les frises de ralentissement.
  - **Ennemis visés égaux au combat sur les 200 missions** : après les vagues 2, 4, 6 et 8 de chaque mission, pour les quatre offres, factions alternées (3 200 cas). Chaque liste est celle des ennemis que le jeu fait entrer dans les vagues restantes (programme préparé au début de chaque vague), filtrés par la règle du bonus, un par type, avec la première vague où il revient, dans l'ordre d'arrivée, et le nom que la faction jouée affronte. Vingt cas sans ennemi visé (Chasseurs de rapides et Briseurs de hordes). Les noms des 18 types d'ennemis présents dans ces vagues tiennent dans leur carte, dans les deux factions. Une sonde ponctuelle, après chacune des neuf premières vagues des 200 missions, trouve cinq ennemis au plus par offre.
  - **Gains égaux au combat** : contre chacun des 19 types d'ennemis, pour les coups directs, les explosions ou rebonds et les malédictions, dans les deux factions (456 évaluations) ; après le choix, les dégâts directs augmentent exactement du gain affiché contre les ennemis visés, et pas contre les autres.
  - **Ralentissements égaux au combat** : 44 cas dans les deux factions (sans défenseur, un ou deux défenseurs qui ralentissent, défenseur de base, Paladin du Rempart, avec ou sans l'autre bonus déjà acquis). Après le choix, le premier tir direct ralentit l'ennemi pendant la durée affichée, un second tir ne renouvelle pas l'effet, l'effet se termine à l'heure prévue et un champion Insensible y résiste. Les défenseurs listés pour Temps suspendu sont exactement ceux dont le ralentissement passe à ×1,5. Pour les rapports d'avant la v0.254, aucun aperçu : le détail garde sa présentation de la v0.318.
  - **Dessin** : vingt-deux cas d'ennemis visés (Cratère Fumant après la vague 4, Gué après la vague 8, missions sans ennemi visé, Chasse aux colosses avec et sans défenseur) et douze de ralentissement (Chausse-trappes, Temps suspendu avec aucun, un ou deux défenseurs dont un Mage de givre spécialisé au niveau 4, Chausse-trappes avec Temps suspendu acquis), plus des durées courtes dessinées directement. Chaque cadre, carte, portrait, insigne, bande de la ligne de temps et libellé à sa place, à sa taille, avec son encre ; « Dégâts par défenseur » 8 px et lignes 40 px sous la liste ; rien ne capte la souris. La fiche est gardée tant que rien ne change, refaite à une autre vague et après un achat.
  - Pour chaque cas, l'aperçu ne change rien à la partie (or, PV, bonus, défenseurs, ennemis, vague, journal, programme des vagues, tirage aléatoire).
  - Le test tient en 4 images, sous la limite de 120 de la régression.
- **Défauts introduits exprès** : 119, tous détectés par un contrôle en échec. Exemples : une des six offres hors de son aperçu ou à la mauvaise place ; titres changés ; encres, tailles et places des cartes, portraits, libellés, bandes et traits décalées d'un ou deux pixels ; deux colonnes ; ennemis de toutes les vagues ou de la vague terminée, dixième vague oubliée, doublons, dernière vague gardée, filtre d'un autre bonus ; portraits de l'autre faction ; gain tronqué ; Temps suspendu acquis ignoré ; tous les défenseurs listés ; « 4.5 » à l'anglaise ou « 3,00 » ; anciennes règles avec frise ; portrait sans spécialisation ; règles du combat changées (types de Chasse aux colosses, gains de 20 à 50 %, Temps suspendu ×2). Trois défauts d'un premier passage n'étaient pas vus ; le test les détecte désormais (durées courtes dessinées directement, Mage de givre de première spécialisation), et une hauteur toujours remplacée ensuite a été retirée du code. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt (32 974 et 38 907).
- **Comparaison aux images de Codex** : ses deux ateliers rejoués avec le jeu branché, dans les deux factions. Les 40 images (32 de cibles, 8 de ralentissement) sont identiques au pixel près à ses maquettes rejouées sur la v0.318, seul le numéro de version masqué. Ses 912 évaluations de dégâts et ses quatre choix passent sur le jeu branché.
- **Règles inchangées** : `valley_model.gd` nomme les types de Chasse aux colosses, les gains des quatre bonus de cibles et l'allongement de Temps suspendu, avec les mêmes valeurs, lues par le combat. Toutes les suites d'équilibrage et de rejeu passent sans changement.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 219 contrôles de sources (un de plus : `offer_enemies.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 559 par le seul numéro de version, 3 par des variations d'animation de quelques dizaines de pixels déjà vues aux versions précédentes (prévision du boss, souverain touché, compte à rebours). Aucune capture du paquet ne montre les nouveaux aperçus : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 40 images rejouées, réunies en deux planches avant/après dans `design/essais/offres_v0319/`, et les trois écarts d'animation du paquet.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés, couleurs et tailles sont ceux des maquettes. Ils restent des habillages de prototype à confirmer.
- Les aperçus isolent l'effet du bonus proposé. Ils ne tiennent pas compte des autres bonus du joueur, dont les dégâts s'ajoutent.
- Pour Chasse aux colosses avec plusieurs défenseurs, les lignes des défenseurs passent sous la liste et demandent souvent de faire défiler la zone.
