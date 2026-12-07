# Écran de mission : affixe et rappel en cadres, totaux de la mission et repli du maillon (v0.312)

**Statut.** Le porteur a accepté pour le prototype trois maquettes de Codex (branche `art/codex`) :
- **Affixe et rappel dans l'en-tête de mission** : commit `f55e3c03`, accepté le 4 décembre 2026, fiche `Visuels_Affixes_Entete_Mission.md` ;
- **Totaux de fin de mission** : commit `af76d045`, accepté le 4 décembre 2026, fiche `Visuels_Totaux_Fin_Mission.md` ;
- **Repli du maillon en mission 192** : commit `ebd7c40f`, accepté le 5 décembre 2026, fiche `Visuels_Maillon_Mission_192.md`.

Branchement demandé le 7 décembre 2026 (« Lot des missions »).

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. Les cadres et les totaux lisent la partie sans la modifier ; le maillon ne change de place que dans les deux cas relevés par Codex.

## Affixe du biome et rappel héroïque en deux cadres

![Mission 101 Héroïque, rappel scellé, en combat, Normal et mission 1, en v0.311 et en v0.312](essais/mission_v0312/Affixes_entete.png)

- **Quand.** Dès qu'un rappel héroïque est prévu (Héroïque, à partir des missions qui en ont un). Sans rappel, la ligne de l'affixe et son pictogramme restent ceux de la v0.311.
- **Cadres.** À partir de (34, 96), 22 px de haut, 7 px entre les deux, bord de 1 px et coins de 4 px ; pictogramme de l'affixe 18 × 18 en (5, 2) ; nom en 13 px à x = 27 ; 8 px de marge après le texte.
  - Affixe du biome : fond `25251c`, bord `5e5439`, nom `e5c777` (« Tempête de sable »).
  - Rappel : fond `232637`, bord `555575`, texte `cdc9ee` (« Rappel · Éruptions »).
- **Sceau des anciens.** Le rappel garde son nom ; son icône passe à 62 % ; `sceau_24`, rendu en 16 × 16, suit le nom à 5 px, puis « Scellé » en 12 px (`d4c7e7`) à 25 px du nom.
- **Infobulles.** Une par cadre : la règle de l'affixe du biome ; pour le rappel, « Rappel d'un biome déjà traversé, décalé de 6 s » (ou « permanent » pour les Vents contraires), sa règle et, sous le Sceau, « Sceau des anciens : cet affixe rappelé n'a plus d'effet. ». Ce sont les textes de l'ancienne infobulle, séparés.
- **Inchangé.** Le bandeau de combat, les avertissements sur les unités et les effets du plateau. La ligne d'origine garde son texte pour les relevés du paquet ; elle est seulement cachée.

## Totaux de la mission sous le plateau

![Victoire et défaite dans les deux factions, en v0.311 et en v0.312](essais/mission_v0312/Totaux_fin_mission.png)

- **Quand.** Après une victoire ou une défaite, tant que le bilan est fermé. Le bilan ouvert retrouve la ligne de la v0.311 sous lui.
- **Ligne.** À la place du texte de la ligne d'aide : « Total mission » (13 px, `dce8d8`) sur 94 px, puis trois cadres de 137 × 28 px à x = 98, espacés de 8 px, à y = −2 (fond `172822`, bord `345044`).
  - Pictogramme en (7, 6) : `degats_16` (éliminés), `forteresse_16` (passés), `or_16` (or gagné).
  - Valeur en 16 px à x = 29, sur 31 px au moins (plus si le nombre est plus large) ; libellé « Éliminés », « Passés », « Or gagné » en 12 px (`b8cbc0`), 5 px après la valeur.
  - Passages en corail (`f1b296`) et or en doré (`f0cf86`) seulement quand le total est positif ; sinon `dce8d8`.
- **Survol.** La ligne ne capte pas la souris : l'infobulle des synergies du défenseur sélectionné reste sur la ligne d'aide.
- Valeurs lues dans `total_killed`, `total_escaped` et `total_income`, comme l'ancienne phrase.

## Repli du maillon en mission 192

![Mission 192, Archer elfe et Mage humain en case 3, maillon de la case 6, en v0.311 et en v0.312](essais/mission_v0312/Maillon_192.png)

- Un maillon resté au centre de sa case, caché et sans côté lisible, faute de place parmi les vingt essais, essaie une place de repli à (−52, 0).
- Mêmes contrôles que les vingt essais (réserve sur le plateau, hors des autres losanges, des défenseurs, de la forteresse et des autres maillons), trait orienté vers le maillon et dégagé sur ses 6 px près du maillon.
- Sur les 13 248 maillons relevés (200 missions, deux factions, six cases, trois défenseurs de base), seuls les deux cas de Codex changent : mission 192, Alliance, Archer elfe ou Mage humain en case 3, maillon de la case 6.

## Code

- **Nouveau `mission_marks.gd`**, déclaré dans les trois listes d'export : valeurs des deux maquettes, `affix_key`, `affix_tooltips`, `affix_cards` (cadres), `totals` et `mission_totals` (ligne des totaux). Les libellés sont construits dans l'ordre de `_label` de `main.gd`, comme dans les maquettes.
- **`main.gd`** : `_refresh_affix_cards` et `_refresh_mission_totals`, appelés par `_update_interface`. Cadres et totaux sont refaits seulement quand ce qu'ils montrent change (affixes et Sceau ; totaux).
- **`valley_view.gd`** : `LINK_FALLBACK`, `LINK_FALLBACK_NEAR` et `_link_fallback`, second passage de `open_link_spots`.
- **Tests** : nouveau `test_mission_marks_v312.gd` ; `test_heroic_recalls.gd`, `test_pictures_v292.gd`, `test_boss_status.gd` et `test_mission_screen_v296.gd` lisent les cadres et la place de repli.

## Écarts avec les maquettes

- **Panneau du boss** (habillage de prototype à confirmer, hors maquette). Le panneau du boss commence à x = 460, à la hauteur des cadres. En Héroïque, des missions 141 à 160 (« Courants ascendants » et un rappel long), le cadre du rappel scellé finirait entre x = 460 et 468, sous le panneau pendant la vague du boss. Comme l'ancienne ligne, les cadres s'arrêtent 8 px avant le panneau : dans ces huit cas, le rappel garde son sceau sans le mot « Scellé » ; l'infobulle explique toujours l'annulation.

![Mission 145 Héroïque et mission 101 Héroïque, rappel scellé, boss en jeu](essais/mission_v0312/Affixes_panneau_boss.png)

- **Plan des cadres.** Les cadres prennent la place de la ligne qu'ils remplacent dans l'ordre d'affichage (la maquette les posait au-dessus de tout l'écran) : un panneau ouvert par-dessus l'en-tête les recouvre, comme il recouvrait la ligne.
- **Rappel sans affixe du biome.** Aucune mission de la campagne n'a de rappel sans affixe du biome ; le cas reste prévu (un seul cadre à x = 34) et vérifié par le test.

## Contrôles

- Régression complète : 196 suites sur 196, 1 928 083 contrôles Godot, 17 tests Python. Nouveau test `test_mission_marks_v312.gd` (10 051 contrôles), qui écrit tels quels les couleurs, tailles, places et textes des maquettes, dans les deux factions.
  - **Cadres d'affixe** : mission 101 Normal (ligne inchangée), Héroïque (deux cadres), sous le Sceau des anciens, en combat, Sceau retiré puis remis, rappel seul, mission 1 sans affixe, écran du choix de faction ; cadres gardés tant que rien ne change, refaits et anciens retirés quand un affixe ou le Sceau change ; infobulle de chaque cadre ; limite du panneau du boss (« Scellé » gardé à 8 px, retiré à 7 px) ; les 200 missions en Héroïque, avec et sans Sceau, puis sans rappel : 90 couples d'affixes, cadres dans l'en-tête, loin du panneau du boss et des cartouches d'entrée, rapport inchangé.
  - **Totaux** : partie de référence jusqu'à la victoire dans chaque faction (aucun total entre les vagues), défaite sans défenseur, bilan ouvert puis refermé, total changé, nouvel essai ; infobulle des synergies gardée ; totaux de 0 à 9 999 (libellés entiers) ; rapport inchangé.
  - **Maillon** : le relevé de Codex refait (13 248 maillons, seuls les deux cas de la mission 192 changent, sur une place recalculée indépendamment) ; mission 192, Archer elfe et Mage humain ; place de repli refusée quand un autre maillon, un défenseur, un autre losange, la forteresse, le bord du plateau ou un trait caché à 4 px la gêne ; maillon déjà placé et centre visible laissés tels quels.
  - `test_heroic_recalls.gd`, `test_pictures_v292.gd`, `test_boss_status.gd` et `test_mission_screen_v296.gd` lisent désormais les cadres et la place de repli.
- **Défauts introduits exprès** : 83, tous détectés. Exemples : cadres à y = 97 ou à x = 36, de 24 px, 6 px entre eux, nom en 14 px, « Rappel : », sceau à 6 px du nom, « (scellé) », rappel scellé à 40 %, couleurs échangées, 4 px avant le panneau du boss, « Scellé » jamais ou toujours retiré, cadres sans rappel, Sceau absent de la clé, infobulle du rappel sans délai ou sans le Sceau, cadre sans survol, ligne gardée sous les cadres, cadres au premier plan, anciens cadres laissés, cadres refaits à chaque image, cadres sur l'écran du choix de faction ; titre « Total », cadres à x = 100 ou de 133 px, valeur en 18 px, libellé à 4 px, épée et tour échangées, total nul teinté, passages et or échangés, totaux en préparation ou sous le bilan, texte d'aide gardé, totaux jamais refaits ; repli à (−50, 0) ou à droite, 2 px du trait vérifiés, repli absent, repli sur un défenseur, un autre losange, la forteresse ou un autre maillon, hors du plateau, pour un centre visible. Un premier passage en a laissé trois sans effet sur le test (marge de 4 px avant le panneau du boss, repli sur un défenseur, repli pour un centre visible) : les cas d'essai ne les isolaient pas ; le test a été renforcé (limite du panneau déplacée, défenseur dans la réserve loin du trait, côtés du losange cachés avec un centre visible) et les trois sont détectés. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses trois ateliers rejoués avec le jeu branché, dans les deux factions. Les 23 images sont identiques au pixel près à ses maquettes rejouées sur la v0.311 (seul le numéro de version change). Par rapport à ses images « après » de la v0.295, 17 sont identiques à l'écran entier ; les 6 autres (totaux) le sont sur la ligne des totaux, leurs écarts venant de la fiche du défenseur et du bilan, changés depuis.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.311 et en v0.312.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 212 contrôles de sources (un de plus : `mission_marks.gd`), sur bureau caché. Sur 1 049 captures, 496 changent : 486 par le seul numéro de version, 6 par la ligne des totaux (victoire, forteresse détruite et défaite du souverain dans les deux factions ; la victoire de l'Alliance montre aussi une variation d'animation déjà connue), 4 par des variations d'animation déjà connues (poussière aux pieds, souverain touché). Aucune capture du paquet ne montre de rappel héroïque ni le maillon déplacé de la mission 192 : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures comparées aux références, 247 inchangées ; les 4 de la mission 171 en Héroïque (seule mission des références avec un rappel) changent uniquement dans la ligne de l'affixe, devenue les deux cadres. Elles ont été regardées, puis les références mises à jour ; le contrôle suivant les trouve identiques.
- **Captures regardées** : les 23 images rejouées, le cas du panneau du boss (missions 145 et 101 en Héroïque, rappel scellé, boss en jeu) et les 10 captures du paquet qui changent au-delà du numéro de version. Planches dans `design/essais/mission_v0312/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés sont ceux des maquettes (habillage de prototype à confirmer).
