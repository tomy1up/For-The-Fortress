# Détail d'une offre de bonus : pictogrammes, lignes par défenseur, prix, PV et or de combat (v0.313)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, cinq maquettes de Codex du détail des offres (branche `art/codex`, lot v0.298) :
- **Pictogrammes dans le détail** : commit `e7e3fd30`, fiche `Visuels_Pictogrammes_Fiches_Offres_v0298.md` ;
- **Effets d'une offre par défenseur** : commit `d6132c0b`, fiche `Visuels_Impact_Offres_Bonus_v0298.md` ;
- **Prix des prochains achats** : commit `6abb1d1b`, fiche `Visuels_Prix_Offres_Bonus_v0298.md` ;
- **PV de la forteresse** : commit `c4c22ce5`, fiche `Visuels_PV_Fiches_Offres_v0298.md` ;
- **Or de combat versé au choix** : commit `1d671b4d`, fiche `Visuels_Or_Fiches_Offres_v0298.md`.

Branchement demandé le 7 décembre 2026 (« Détail des offres »). Les autres maquettes acceptées du détail des offres (v0.298 à v0.300 : intérêts, réparations, Pacte, protections, Dernier souffle, Forge, niveaux, zones, seuils, perce, cibles, champions, exécution, frénésie, moral, rage, placement, composition, ralentissement) suivront dans les prochaines versions. Hiver éternel attend toujours l'avis du porteur.

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. La fiche lit l'aperçu du modèle (`bonus_preview`) sans le modifier ; le texte de l'aperçu reste calculé à l'identique (750 cas comparés à la v0.312) et reste en place, caché, quand une fiche le remplace.

## Ce qui change dans le détail d'une offre

Le détail s'ouvre depuis une carte du choix des bonus (« Détail »). Selon l'offre, la zone « Avec votre défense actuelle » montre :

| Offre | Zone d'aperçu | Titre de la zone |
| --- | --- | --- |
| Or versé (Trésor de guerre, Fortune royale) | cartouche de l'or, puis les prix pour Fortune royale | « Or de combat » |
| Prix qui changent (Marché noir, Levée en masse, Arsenal royal…) | deux colonnes de prix | « Prix des prochains achats » |
| PV ou maximum de la forteresse qui changent | deux jauges, puis les lignes des défenseurs ou le reste du texte | « Avec votre défense actuelle » |
| Défenseurs concernés | une ligne par défenseur | « Avec votre défense actuelle » |
| Autres (ennemis, Herse…) | le texte, comme en v0.312 | « Avec votre défense actuelle » |

Dans toutes les offres, la bande des pictogrammes de la carte suit le titre du détail.

## Pictogrammes à côté du titre (e7e3fd30)

![Détail d'une offre ordinaire et d'une offre héroïque, en v0.312 et en v0.313](essais/offres_v0313/Pictogrammes_offres.png)

- La bande de pictogrammes de la carte (effets, conditions, contreparties ; cases de 32 px), 20 px après la largeur mesurée du titre, 2 px plus bas.
- Seulement pendant le choix ; la fiche d'un bonus acquis garde son repère d'état de la v0.305.

## Une ligne par défenseur (d6132c0b)

![Cadence effrénée dans la Horde en v0.312 et en v0.313 ; défenseurs aux noms longs dans les deux factions](essais/offres_v0313/Lignes_defenseurs.png)

- Lignes de 988 × 58 px au pas de 64 px, fonds alternés `172e27` et `142920`, coins de 4 px. Une rangée de 48 px de plus par groupe de cinq valeurs au-delà de la première rangée.
- Portrait 40 × 44 en (7, 7), avec l'insigne de niveau et de spécialisation ; nom court en 15 px (`e0dbbf`) dans un cadre de 149 × 42 en (56, 8).
- Valeurs à partir de x = 211, au pas de 154 px, cinq par rangée : libellé en 13 px (`d4c195`), puis « avant  →  » en 16 px (`b1c5b9`) et la nouvelle valeur juste après, en vert (`c1dba3`) si elle avantage le défenseur, en corail (`f5b09f`) sinon. Un intervalle de tir plus court est un avantage.
- La Promotion et l'Ascension mettent « Niveau » en première valeur.
- Les paragraphes du texte qui précèdent les défenseurs (conditions, cibles) restent au-dessus des lignes, en 15 px (`bbcbbf`), 14 px entre eux.
- La zone défile à la molette, au-dessus des lignes comme ailleurs.

## Prix des prochains achats (6abb1d1b)

![Marché noir dans l'Alliance et Fortune royale dans la Horde, en v0.312 et en v0.313](essais/offres_v0313/Prix_offres.png)

- Titre de la zone « Prix des prochains achats » ; à droite, « Achats déjà payés inchangés. » en 14 px (`a8bdb0`), aligné à droite dans (636, 202, 416, 24).
- Une colonne « Recrutement » (`prix_recrue_24`) et une colonne « Améliorations » (`prix_amelioration_24`), celles dont un prix change ; au pas de 501 px, une seule colonne part de x = 0. En-tête : pictogramme de 24 px, titre en 17 px à x = 34.
- Une rangée de 476 × 34 px par prix, au pas de 37 px (35 px sous l'or versé) : portrait 28 × 30 pour une recrue, nom en 15 px, prix actuel aligné à droite, « → », puis le nouveau prix en 16 px, vert s'il baisse, corail s'il monte.
- La zone de prix remplace tout le texte de l'aperçu, qui ne faisait que les répéter.

## PV de la forteresse (c4c22ce5)

![Maçonnerie renforcée dans l'Alliance et Forteresse blindée dans la Horde, en v0.312 et en v0.313](essais/offres_v0313/PV_forteresse.png)

- Deux cadres de 307 × 65 px (« Actuel » à x = 0, « Après le choix » à x = 365) et une flèche en 21 px entre eux : cœur de 24 px, légende en 15 px, compte « 12 / 20 PV » en 18 px aligné à droite.
- Une barre de 282 × 7 px sur une échelle commune, celle du plus grand des deux maximums : fond `4a5c50` jusqu'au maximum, remplissage jusqu'aux PV (`a7bf81` pour l'actuel, vert ou corail après le choix selon que les PV montent ou baissent).
- 82 px réservés, puis les lignes des défenseurs ou le reste du texte ; le paragraphe « PV actuels » disparaît, les jauges le disent.

## Or de combat (1d671b4d)

![Trésor de guerre avec 85 or dans l'Alliance et Fortune royale avec 1 234 567 or dans la Horde, en v0.312 et en v0.313](essais/offres_v0313/Or_de_combat.png)

- Titre de la zone « Or de combat » ; cartouche de 36 px (fond `252e24`, bord `70613e`) : pièces de 24 px, « 85 or en réserve », « + », le versement en doré (`f5d490`), « → », « 185 or après le choix », en 16 px ; largeur mesurée sur les textes.
- Le paragraphe « Or : » disparaît. Pour Fortune royale, les prix suivent 7 px sous le cartouche, avec le rappel « Achats déjà payés inchangés. ».

## Code

- **Nouveau `offer_sheet.gd`**, déclaré dans les trois listes d'export : valeurs des cinq maquettes, `strip_position`, `build` (choix de la présentation et fiche), `unit_rows`, `wrapped_label`, `metric`, `price_columns`, `price_header`, `price_row`, `gold_receipt`, `hp_gauges` et `gauge`. Les libellés sont construits comme dans les ateliers de Codex.
- **`main.gd`** : `_bonus_impact_text` garde, à côté du texte inchangé, l'aperçu (`impact_preview`) et les défenseurs avec leurs valeurs (`impact_units`, via `_impact_change`) ; `_set_offer_sheet` pose la fiche dans la zone qui défile et cache le texte ; `_update_bonus_panel` place la bande des pictogrammes (`bonus_detail_strip`), le titre propre de la zone et le rappel des achats payés (`bonus_paid_note`). Les anciens portraits devant le texte (`_place_unit_portraits`, `_align_unit_portraits`) sont retirés : les lignes les remplacent.
- La fiche est refaite seulement quand l'aperçu change (même clé que le texte) ; l'ancienne est retirée.
- **Tests** : nouveau `test_offer_sheet_v313.gd` ; `test_pictures_v292.gd` lit désormais les portraits dans les lignes.

## Écarts avec les maquettes

- **Noms longs** (habillage de prototype à confirmer). Sept défenseurs sur 50 ont un nom court plus large que le cadre de 149 px (Pyromancien humain, Mage de la foudre humain, Éclaireur-observateur, Marchand mercenaire, Lanceur de javeline troll, Lanceur de masse orc, Chef de guerre vétéran). Ils passent sur deux lignes ; le cadre du nom descend de 42 à 47 px, toujours dans la ligne de 58 px, sans toucher les valeurs. Planche `essais/offres_v0313/Lignes_defenseurs.png`.
- **Maquettes combinées.** Chaque maquette montrait sa partie avec le texte de la v0.298 autour. Quand une offre en réunit plusieurs, le jeu les assemble :
  - Fortune royale : le cartouche de l'or (1d671b4d) remplace l'en-tête « +150 or » de la maquette des prix (6abb1d1b) ; c'est la présentation de la maquette de l'or ;
  - Pari risqué et Forteresse blindée : les jauges (c4c22ce5), puis une ligne par défenseur (d6132c0b) au lieu des lignes de texte ;
  - pictogrammes (e7e3fd30) : sous le titre, la zone d'aperçu montre les nouvelles lignes au lieu du texte de la maquette.
- **Texte de plusieurs lignes sous les jauges** : la hauteur à faire défiler compte l'interligne de 3 px (sans effet visible : ces textes tiennent dans la zone).

## Dans le paquet Windows

![Détail d'Armes affûtées dans le paquet, Alliance et Horde, en v0.312 et en v0.313](essais/offres_v0313/Paquet_detail_offre.png)

## Contrôles

- Régression complète : 197 suites sur 197, 1 966 433 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v313.gd` (38 799 contrôles), qui écrit tels quels les couleurs, tailles, places et textes des cinq maquettes, dans les deux factions.
  - **Toutes les offres** : les 75 bonus dans chaque faction, sans défenseur, avec trois défenseurs de niveau 1 et avec six défenseurs de niveaux 1 à 4, à 2 et 12 PV de forteresse : présentation attendue (texte seul, lignes, prix, or, jauges), titre de la zone, rappel des achats, texte de l'aperçu gardé et caché, chaque ligne relue contre le texte (mêmes valeurs, même ordre), vert ou corail selon le sens favorable (intervalle plus court en vert), valeurs dans leur case, « Niveau » en tête, hauteur de la fiche, souris laissée au défilement ; l'aperçu ne change rien à la partie.
  - **Pictogrammes** : la bande de chacune des 75 offres, mêmes pictogrammes que sa carte, 20 px après le titre, dans la fiche, cachée au retour (focus rendu à la carte) et sur les bonus acquis.
  - **Noms** : les 50 défenseurs dans leur cadre : 43 sur une ligne, 7 sur deux lignes, jamais sur les valeurs.
  - **Prix** : les six offres de prix avec chaque unité de boutique de la faction et l'unité héroïque (cinq recrues) ; prix appliqués après le choix égaux à ceux de la fiche ; cas fabriqués d'un prix inchangé (encre neutre) et d'une colonne qui ne fait que monter.
  - **Or** : Trésor de guerre et Fortune royale avec 0, 85, 1 234 567 et 999 999 999 or ; solde après le choix égal à celui du cartouche.
  - **PV** : les offres qui changent les PV ou le maximum, à 1, 2, 12 et 20 PV, sans défenseur et avec deux ; PV après le choix égaux à ceux des jauges ; texte de plusieurs lignes sous les jauges.
  - **Fiche gardée, refaite, retirée** : gardée tant que rien ne change, refaite quand les PV changent ou après une relance (l'ancienne retirée et libérée), retirée sur les bonus acquis ; la molette au-dessus d'une ligne fait défiler la zone.
  - `test_pictures_v292.gd` lit désormais les portraits dans les lignes de la fiche.
- **Texte de l'aperçu inchangé** : 750 cas (75 offres, deux factions, cinq défenses) donnent le même texte en v0.312 et en v0.313.
- **Défauts introduits exprès** : 169. 167 sont détectés. Exemples : bande à 18 px du titre ou au niveau du titre, titre « Or », rappel en 15 px, lignes de 60 px, fonds non alternés, portrait 44 × 44, nom de 160 px ou sans retour à la ligne, six valeurs par rangée, flèche sans espaces doubles, vert et corail inversés, intervalle plus long en vert, « Niveau » en dernier ; colonnes au pas de 497 px, prix au pas de 36 px, pictogrammes des colonnes échangés, « Spécialité », prix inchangé en corail, hausses de prix ignorées, recrues sans portrait ; cartouche de 34 px, versement égal au nouveau solde, « = » au lieu de « → » ; jauges de 63 px, échelle du maximum d'après, perte de PV en vert, « 10/20 PV » ; fiche jamais construite, texte gardé sous la fiche, ancienne fiche laissée ou jamais libérée, fiche gardée sur un bonus acquis, rappel sur toutes les offres, bande de la première offre ou sur les bonus acquis, défenseurs de l'aperçu précédent gardés ; tout élément de la fiche qui capterait la souris.
  - Un premier passage en a laissé huit sans effet sur le test. Six n'étaient pas isolés par les cas d'essai : le test a été renforcé (paragraphe de deux lignes, prix inchangé dans une colonne qui change, colonne qui ne fait que monter, largeur de la nouvelle valeur, « Niveau » en tête, fiches d'offre retirées sur les bonus acquis) et les six sont détectés.
  - Les deux derniers n'ont aucun effet observable : arrondir la largeur du titre au pixel supérieur ne change rien (le moteur mesure des largeurs entières), et poser la police du nom avant ou après sa taille donne le même cadre.
  - L'outil de mutation applique désormais la règle de la régression : une erreur de script compte comme une détection. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses cinq ateliers rejoués avec le jeu branché, dans les deux factions, avec les mêmes contrôles (150, 76, 70, 8 et 48). Sur 50 images, 36 sont identiques au pixel près à ses maquettes rejouées sur la v0.312 (seul le numéro de version change). Les 14 autres réunissent deux maquettes, zone du titre identique :
  - 8 détails à pictogrammes montrent les lignes par défenseur au lieu du texte ;
  - Fortune royale (2) montre le cartouche de l'or au lieu de l'en-tête « +150 or » de la maquette des prix, comme dans la maquette de l'or ;
  - Pari risqué et Forteresse blindée (4) montrent les jauges, puis les lignes par défenseur.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.312 et en v0.313.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 213 contrôles de sources (un de plus : `offer_sheet.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 556 par le seul numéro de version, 2 par le détail de l'offre (Armes affûtées dans les deux factions : pictogramme à côté du titre, une ligne par défenseur), 4 par des variations d'animation déjà connues (poussière aux pieds, souverain touché). Aucune capture du paquet ne montre les prix, l'or ou les jauges : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 50 images rejouées, avec la bande des pictogrammes visible, et les deux défenses aux noms longs. Dans le paquet, les deux détails d'Armes affûtées et les quatre petits écarts d'animation ont été regardés. Planches dans `design/essais/offres_v0313/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés et le passage des noms longs sur deux lignes sont des habillages de prototype à confirmer.
