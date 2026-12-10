# Hiver éternel, capacités dans la prévision, dégâts de passage groupés et prochain rang d'un talent (v0.320)

**Statut.** Le porteur a accepté pour le prototype, le 9 décembre 2026, quatre maquettes de Codex (branche `art/codex`) et en a demandé le branchement dans la v0.320 :
- **Hiver éternel** (H-05) dans le détail de l'offre : commit `16f48775`, fiche `Visuels_Hiver_Fiche_Offre_v0300.md` ;
- **Capacités des attaquants dans la prévision** (Gardienne, Gueule-de-Vase, Revenant) : commit `89d760cc`, fiche `Visuels_Capacites_Prevision.md` ;
- **Dégâts de passage groupés** : commit `e9b3406f`, fiche `Visuels_Degats_Passages_Groupes.md` ;
- **Aperçu du prochain rang d'un talent** : commit `261cc9d7`, fiche `Visuels_Prochain_Rang_Talents.md`.

Avec cette version, toutes les maquettes de Codex soumises au porteur et acceptées sont branchées.

**Aucune règle ni valeur de jeu ne change.** Les quatre repères lisent les valeurs du jeu : facteur de vitesse d'Hiver éternel et ralentissement de la règle du combat, groupes de la prévision, arrivées et perte réelle de PV de la bulle (v0.293, v0.307), gains du prochain rang (`_rank_gain`, v0.301). Les libellés, couleurs et tailles sont ceux des maquettes : habillage de prototype à confirmer.

## Hiver éternel dans le détail de l'offre (16f48775)

![Hiver éternel en v0.319 et en v0.320, avec les règles actuelles (Alliance) et celles d'avant la v0.261 (Horde)](essais/reperes_v0320/Hiver_eternel.png)

L'offre H-05 montre, à la place du texte de l'aperçu, la distance parcourue en 5 s par le même ennemi (titre « Distance parcourue en 5 s · Même ennemi ») :

| Bande | Vitesse (règles actuelles) | Règles d'avant la v0.261 | Couleur |
| --- | --- | --- | --- |
| Vitesse de base | ×1 | ×1 | `b1c5b9` |
| Hiver éternel dès l’entrée | ×0,7 | ×0,8 | `a7e4f0` |
| Hiver éternel + ralentissement | ×0,42 | ×0,48 | `94b6e2` |

- **Valeurs** : facteur d'Hiver éternel des règles de la partie (`hv("winter")` : 0,70, ou 0,80 pour les rapports d'avant la v0.261), multiplié par le ralentissement du combat (`SLOW_FACTOR`, ×0,6) pour la troisième bande. L'illustration suppose le ralentissement actif pendant les 5 s.
- **Bandes** de 929 × 49 px (fond `1d3028`, bord `4b6154`) au pas de 59 px : libellé en 17 px, piste de 492 px (`42564d`) remplie sur la distance (492, 344 et 207 px ; 394 et 236 px avec les anciennes règles), portrait du même ennemi au bout du remplissage, « Vitesse ×N » en 16 px aligné à droite.
- **Note** sous les bandes, en 15 px : « Hiver éternel s’applique aussi aux champions Insensibles. »
- La fiche fait 223 px et tient sans défilement. La description du bonus reste en tête du détail.

## Capacités dans la prévision (89d760cc)

![Gardienne (mission 11), Gueule-de-Vase (mission 51) et Revenant (mission 197 Héroïque, forteresse à 1 PV) en v0.319 et en v0.320](essais/reperes_v0320/Capacites_prevision.png)

Même cadre que les capacités des attaquants des biomes (v0.311) : 18 px de haut à y = 20, au bord droit de la ligne, au moins 6 px après la menace ; pictogramme seul dans 20 px si la place manque ; règle complète au survol de la ligne.

| Attaquant | Texte | Pictogramme | Teinte |
| --- | --- | --- | --- |
| Gardienne (Tortue des berges) | « Protège » | bouclier dessiné, celui du plateau et de la fiche d'inspection | `bde4e9` |
| Gueule-de-Vase | « Soin · eau » | `soin_24` | `c4e6ad` |
| Revenant | « Relève » | case `revenant` de la planche des traits des champions | `d3afe4` |

Le bouclier est un polygone de sept points (remplissage `bde4e9`, contour `172b33` de 1,5 px lissé, filet central `467482` de 1 px), affiché seulement pour la Gardienne.

## Dégâts de passage groupés (e9b3406f)

![Bulle des dégâts de passage en v0.319 et en v0.320 : une arrivée, trois arrivées, trois arrivées dont une bloquée, arrivées fatales](essais/reperes_v0320/Degats_passage_groupes.png)

- **Une arrivée** : bulle inchangée (« −N PV »).
- **Plusieurs arrivées** : la perte reste à gauche. Un filet 8 px après la perte, le pictogramme des ennemis (`ennemis_24` en 18 × 18 px, `e1dbcd`) et « ×N » en 14 px (`eddfd6`) remplacent « · N passés ». N compte les arrivées, bloquées comprises, comme avant.
- **Largeur** : 36 px + perte + 31 px + nombre + 10 px. La place de la bulle au-dessus des barres ennemies (v0.293) est choisie avec cette largeur ; la pointe vise toujours la forteresse.

## Prochain rang d'un talent (261cc9d7)

![Fiche d'un talent en v0.319 et en v0.320 : rang disponible, XP à gagner, Postes de garde](essais/reperes_v0320/Prochain_rang.png)

La fiche du talent consulté garde son titre et ses portraits. Dans la place de son texte (75 px de haut, largeur laissée par les portraits) :
1. la description, en `e0dbbf` ;
2. un bandeau (bord `4a6b55`, coins de 4 px) avec « Prochain rang » (108 px, `e7d19c`) à gauche et les gains du rang suivant à x = 118, « et ses alternatives » abrégé (la description les nomme déjà). Fond `1e382b` et gains `d5ebc7` pour un rang disponible, sinon `1b322b` et `c3d6c6` ;
3. le coût ou ce qui bloque l'investissement (`bccfc1` pour un rang disponible, sinon `e8d0a6`).

Taille 14 px, réduite à 13, 12 ou 11 px seulement si les trois parties ne tiennent pas dans les 75 px ; coût en 13 px au plus. Écarts de 3 px entre les parties, bandeau de 6 px plus haut que ses lignes. Sans gain à venir (rang maximum, sauvegarde à vérifier), la fiche d'origine reste. Le texte d'origine reste dans la fiche, transparent sous le bandeau. Portraits, prérequis, survol et investissement par clic ne changent pas.

Sur les 882 fiches de l'atelier (deux factions, sept profils, huit états), 100 portent le bandeau : 95 en 14 px, 2 en 13 px et 3 en 11 px.

## Code

- **`offer_enemies.gd`** : Hiver éternel (`WINTER`, valeurs de la maquette, `winter_facts`, dessin `winter`) ; H-05 rejoint les offres de ce script, en aperçu seul.
- **`forecast_marks.gd`** : trois capacités de plus dans `ability()` et `ABILITY_TINTS` ; bouclier de la Gardienne dans le cadre `Ability` ; `trait_glyph` découpe un pictogramme de la planche des traits.
- **`valley_view.gd`** : `breach_text` donne la perte seule, `breach_group` le « ×N », `breach_width` la largeur, `breach_group_layout` la place du filet, du pictogramme et du nombre.
- **`meta_screen.gd`** : `_show_next_rank`, appelé à la fin de `_inspect`.
- Commentaires mis à jour dans `offer_sheet.gd` et `offer_cartouches.gd`. Aucun nouveau fichier d'exécution.
- **Tests** : nouveaux `test_offer_sheet_v320.gd` (Hiver éternel) et `test_marks_v320.gd` (capacités, bulle, prochain rang). `test_forecast_marks_v311.gd` balaye aussi les trois nouvelles capacités sur les 200 missions. `test_offer_sheet_v313.gd`, `test_offer_sheet_v319.gd`, `test_board_markers_v293.gd` et `test_breach_feedback.gd` attendent le nouveau comportement.

## Écarts avec les maquettes et limites

- **Hiver éternel avec les règles d'avant la v0.261** : la fiche montre ×0,8 et ×0,48, mais la description du bonus dit toujours « 30 % moins vite ». La fiche de Codex demandait d'harmoniser la description ; les descriptions des bonus ne sont adaptées aux anciennes règles pour aucun bonus héroïque. Décision du porteur, 10 décembre 2026 : garder en l'état (O-032).
- **Hiver éternel** : la fiche illustre un ennemi ordinaire. Les attaquants qui accélèrent (Charge du Bouquetin, Tempête de sable) ou s'enfouissent ne sont pas représentés ; le facteur s'applique à leur vitesse de base, comme pour tous les ennemis.
- **Bulle de groupe** : Codex demandait de vérifier, après branchement, le recouvrement par les barres ennemies sur carte dense et le passage au bilan en cas de défaite. La place est choisie avec la nouvelle largeur et le cas fatal de l'atelier est identique au pixel ; aucun essai en partie réelle sur carte dense à ce stade.
- **Prochain rang** : un texte qui ne tiendrait pas même en 11 px garderait la fiche d'origine ; aucun cas parmi les 882 fiches.
- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.

## Contrôles

- Régression complète : 205 suites sur 205, 2 073 631 contrôles Godot, 17 tests Python. Deux nouveaux tests écrivent telles quelles les valeurs des quatre maquettes, dans les deux factions :
  - `test_offer_sheet_v320.gd` (335 contrôles) : Hiver éternel ;
  - `test_marks_v320.gd` (2 386 contrôles) : capacités, bulle de groupe, prochain rang.
- Suites adaptées au nouveau comportement :
  - `test_forecast_marks_v311.gd` (402 565 contrôles) balaye désormais aussi la Gardienne, Gueule-de-Vase et le Revenant dans les prévisions des 200 missions, en Normal et en Héroïque ;
  - `test_offer_sheet_v313.gd` (38 919) et `test_offer_sheet_v319.gd` (32 974) attendent l'aperçu d'Hiver éternel ;
  - `test_board_markers_v293.gd` et `test_breach_feedback.gd` attendent « ×N ».
- **Hiver éternel égal au combat** : pour chacun des 19 types d'ennemis, dans les deux factions, avec les règles actuelles et celles d'avant la v0.261 (76 cas), les distances que le combat fait parcourir en 5 s donnent exactement les rapports affichés (×0,7 et ×0,42 ; ×0,8 et ×0,48). Le ralentissement seul donne ×0,6. Un champion Insensible n'est ralenti que par l'hiver. Les 28 distances de l'atelier de Codex passent sur le jeu branché.
- **Prévision** : missions 11 (Gardienne), 51 (Gueule-de-Vase) et 197 en Héroïque (Revenant), dans les deux factions. Repère entier, puis pictogramme seul avec la forteresse à 1 PV (6 cas). Le bouclier n'apparaît que pour la Gardienne, y compris sur un cadre réutilisé d'une ligne à l'autre.
- **Bulle** : texte, largeur et place du filet, du pictogramme et du nombre pour une ou plusieurs arrivées (5 groupes de 2 à 12 arrivées). Les 10 scénarios de l'atelier de Codex (arrivée isolée, groupe, groupe avec arrivée bloquée, arrivée bloquée, arrivées fatales) passent sur le jeu branché.
- **Prochain rang** : les 882 fiches de l'atelier (deux factions, sept profils, huit états). 100 bandeaux, dont 95 en 14 px, 2 en 13 px et 3 en 11 px ; chaque taille est la plus grande qui tient, calculée indépendamment. Fiche d'origine pour les rangs maximum et la sauvegarde à vérifier. Bandeau retiré en passant à un rang maximum, mis à jour après un investissement. Fiche d'origine quand rien ne tient, même en 11 px (cas construit). Le profil n'est jamais modifié par la lecture.
- **Défauts introduits exprès** : 89. 87 sont détectés. Les deux autres ne peuvent rien changer à l'écran : le titre « Prochain rang » tient toujours sur une ligne, plus basse que celle des gains, et un libellé ignore déjà la souris par défaut.
- **Comparaison aux maquettes** : les quatre ateliers de Codex, rejoués avec le jeu branché dans les deux factions, donnent 64 images identiques au pixel près à ses maquettes rejouées sur la v0.319 (8 d'Hiver éternel, 24 de capacités, 20 de passages, 12 de talents).
- **Paquet Windows** : 1 050 cas sans erreur, 1 219 contrôles de sources. Sur 1 049 captures comparées à la v0.319 :
  - 475 sont identiques ;
  - 555 ne changent que par le numéro de version ;
  - 12 écrans des talents montrent le bandeau ;
  - 4 bulles de passage montrent « ×N » ;
  - 3 diffèrent par une image d'animation d'un ennemi ; deux d'entre elles variaient déjà entre la v0.318 et la v0.319.
- **Régression visuelle du combat sur le jeu exporté** : 251 captures. Seuls les deux écrans des talents changent, par le bandeau du prochain rang : leurs références sont mises à jour, puis confirmées par une nouvelle capture. Aucune fenêtre du jeu n'est apparue sur le bureau du porteur.
