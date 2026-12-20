# Audit des fichiers suivis de design/essais · 20 décembre 2026

## Suite du 20 décembre 2026 · Retraits validés par le porteur

Le relevé initial ci-dessous décrit la situation avant nettoyage. Sur les 998 candidats validés, 580 ont été retirés (198 118 526 octets) et 418 conservés. Le dossier suivi contient désormais 4 124 fichiers (1 220 547 980 octets). Aucun changement des ressources du jeu.

| Famille | Retirés | Mio retirés | Gardés | Mio gardés |
|---|---:|---:|---:|---:|
| jeu | 260 | 130.9 | 95 | 54.24 |
| vidéo | 11 | 2.07 | 61 | 137.28 |
| capture | 303 | 44.55 | 260 | 35.35 |
| GIF à vérifier | 6 | 11.42 | 2 | 1.99 |

Contrôles effectués sur les liens Markdown, les chemins dans les scripts et les manifestes, les noms de médias et les contenus Git. Parmi les 2 127 couples fiche et cible valides vers les essais, trois liens vers des dossiers retirés renvoient maintenant aux fichiers du jeu. Les autres cibles restent accessibles. Les 303 captures retirées sont des sorties de jeu de 1 280 pixels de large, dont les 144 images de v0109_game_frames. Les 11 vidéos et six GIF retirés sont des lectures de contrôle sans référence détectée hors inventaire.

Conservation des fichiers cités ou nécessaires à une variante, des ensembles incomplets ou divergents, des témoins des distributions, des deux GIF du Crabe seuls dans leur dossier et des ateliers actifs. Les 251 références de régression visuelle ne faisaient pas partie des candidats. Les scripts temporaires historiques de dist/ peuvent encore attendre leur ancienne arborescence. Pour rejouer un ancien atelier, reconstituer ses entrées depuis b79dd202 dans une copie temporaire. Les anciennes indications de livraison dans les échanges portent sur ces versions historiques.

### Correspondance des copies retirées

Chemins source sous design/essais/ et cible sous prototype/assets/. Les noms de fichiers sont identiques. Pour connaître les chemins individuels, consulter le diff du commit de nettoyage par rapport à b79dd202.

| Ancien dossier | Ressources conservées | Fichiers |
|---|---|---:|
| `paladin_lumiere_v0270/defender.alliance.paladin/` | `animations/defender.alliance.paladin/` | 5 |
| `gestes_combat/archer_double/defender.alliance.doublearcher/` | `animations/defender.alliance.doublearcher/` | 7 |
| `gestes_combat/hache_en_chaine/defender.horde.chainaxe/` | `animations/defender.horde.chainaxe/` | 7 |
| `gestes_combat/lance_epieu_orc/defender.horde.spearman/` | `animations/defender.horde.spearman/` | 9 |
| `gestes_combat/arbalete_lourde/defender.alliance.heavycrossbow/` | `animations/defender.alliance.heavycrossbow/` | 8 |
| `gestes_combat/lance_eclats_gobelin/defender.horde.shardthrower/` | `animations/defender.horde.shardthrower/` | 7 |
| `gestes_combat/lanceur_double_troll/defender.horde.doublethrower/` | `animations/defender.horde.doublethrower/` | 8 |
| `gestes_combat/fronde_elfe/defender.alliance.sling/` | `animations/defender.alliance.sling/` | 7 |
| `gestes_combat/sentinelle_elfe/defender.alliance.sentinel/` | `animations/defender.alliance.sentinel/` | 5 |
| `gestes_combat/veilleur_cendres/defender.horde.watcher/` | `animations/defender.horde.watcher/` | 5 |
| `gestes_combat/bruleur_cendres/defender.horde.cinderburner/` | `animations/defender.horde.cinderburner/` | 5 |
| `eclaireur_gobelin/enemy.horde.scout/` | `animations/enemy.horde.scout/` | 4 |
| `gestes_combat/chaman_incantation/gabarit_constant/defender.horde.shaman/` | `animations/defender.horde.shaman/` | 3 |
| `gestes_combat/pyromancien_incantation/buste_stable/defender.alliance.pyromancer/` | `animations/defender.alliance.pyromancer/` | 5 |
| `gestes_combat/catapulte_gobeline/defender.horde.catapult/` | `animations/defender.horde.catapult/` | 7 |
| `gestes_combat/mage_foudre/defender.alliance.lightning/` | `animations/defender.alliance.lightning/` | 5 |
| `gestes_combat/lanceur_masse_orc/poses_entieres/defender.horde.maceman/` | `animations/defender.horde.maceman/` | 7 |
| `gestes_combat/bombardier_nain/defender.alliance.bombard/` | `animations/defender.alliance.bombard/` | 3 |
| `gestes_combat/pretre_guerrier/defender.alliance.priest/` | `animations/defender.alliance.priest/` | 5 |
| `bouquetin_marche_v0263/` | `animations/enemy.neutral.ibex/` | 3 |
| `bouquetin_charge_v0264/enemy.neutral.ibex.charge_1/` | `animations/enemy.neutral.ibex.charge_1/` | 3 |
| `bouquetin_charge_v0264/enemy.neutral.ibex.charge_2/` | `animations/enemy.neutral.ibex.charge_2/` | 3 |
| `gestes_combat/mage_givre/defender.alliance.frostmage/` | `animations/defender.alliance.frostmage/` | 5 |
| `bouquetin_charge_v0264/enemy.neutral.ibex.charge_3/` | `animations/enemy.neutral.ibex.charge_3/` | 3 |
| `bouquetin_charge_v0264/enemy.neutral.ibex.charge_4/` | `animations/enemy.neutral.ibex.charge_4/` | 3 |
| `golem_appuis_v0264/` | `animations/enemy.neutral.magma_golem/` | 3 |
| `crabe_entree_v0270/` | `animations/enemy.neutral.crab/` | 5 |
| `gestes_combat/observateur/defender.alliance.observer/` | `animations/defender.alliance.observer/` | 3 |
| `gestes_combat/chef_guerre_veteran/defender.horde.warveteran/` | `animations/defender.horde.warveteran/` | 3 |
| `braise_course_v0264/` | `animations/enemy.neutral.ember/` | 3 |
| `gestes_combat/sarbacane_gobeline/defender.horde.blowgun/` | `animations/defender.horde.blowgun/` | 5 |
| `gestes_combat/arquebusiere_naine/defender.alliance.arquebusier/` | `animations/defender.alliance.arquebusier/` | 3 |
| `gestes_combat/ancien_tribus/defender.horde.elder/` | `animations/defender.horde.elder/` | 3 |
| `gestes_combat/piegeur_nain/defender.alliance.trapper/` | `animations/defender.alliance.trapper/` | 3 |
| `gestes_combat/chaman_marais/defender.horde.swampshaman/` | `animations/defender.horde.swampshaman/` | 3 |
| `gestes_combat/marchand_mercenaire/defender.alliance.mercenary/` | `animations/defender.alliance.mercenary/` | 3 |
| `taupe_marche_v0270/` | `animations/enemy.neutral.mole/` | 3 |
| `scorpion_course_v0270/` | `animations/enemy.neutral.scorpion/` | 3 |
| `gestes_combat/alchimiste_gnome/defender.alliance.alchemist/` | `animations/defender.alliance.alchemist/` | 3 |
| `gestes_combat/pillard_gobelin/defender.horde.pillager/` | `animations/defender.horde.pillager/` | 3 |
| `gestes_combat/poseur_mines/defender.horde.minelayer/` | `animations/defender.horde.minelayer/` | 3 |
| `gestes_combat/gobelin_braises/defender.horde.kamikaze/` | `animations/defender.horde.kamikaze/` | 3 |
| `gestes_combat/veteran_royal/defender.alliance.veteran/` | `animations/defender.alliance.veteran/` | 3 |
| `gestes_combat/totem_guerre/defender.horde.wartotem/` | `animations/defender.horde.wartotem/` | 3 |
| `gestes_combat/balliste_royale/defender.alliance.ballista/` | `animations/defender.alliance.ballista/` | 3 |
| `taupe_souterrain_v0270/effect.mole_burrow/` | `animations/effect.mole_burrow/` | 4 |
| `gestes_combat/baliste_guerre/defender.horde.warballista/` | `animations/defender.horde.warballista/` | 3 |
| `golem_eclatement_v0270/effect.magma_golem_burst/` | `animations/effect.magma_golem_burst/` | 2 |
| `crabe_elimination_v0270/effect.crab_elimination/` | `animations/effect.crab_elimination/` | 2 |
| `taupe_elimination_v0270/effect.mole_elimination/` | `animations/effect.mole_elimination/` | 2 |
| `braise_extinction_v0270/effect.ember_extinction/` | `animations/effect.ember_extinction/` | 2 |
| `scorpion_elimination_v0270/effect.scorpion_elimination/` | `animations/effect.scorpion_elimination/` | 2 |
| `bouquetin_elimination_v0264/effect.ibex_elimination/` | `animations/effect.ibex_elimination/` | 2 |
| `icones_interface_lot5/style_5a/` | `ui/icons/` | 16 |
| `effets_boutique/` | `effects/shop/` | 6 |
| `annonces_vague_v0275/` | `ui/combat/waves/` | 3 |
| `bandeau_courants_v0274/` | `ui/combat/affixes/` | 2 |
| `bandeau_tempete_v0274/` | `ui/combat/affixes/` | 2 |
| `bandeau_vapeurs_v0274/` | `ui/combat/affixes/` | 2 |
| `bandeau_crue_v0274/` | `ui/combat/affixes/` | 2 |
| `bandeau_brume_v0274/` | `ui/combat/affixes/` | 2 |
| `bandeau_drain_v0274/` | `ui/combat/affixes/` | 2 |
| `bandeau_eboulement_v0274/` | `ui/combat/affixes/` | 2 |
| `onglets_difficulte_v0272/` | `ui/campaign/` | 4 |
| `bandeau_eruptions_v0274/` | `ui/combat/affixes/` | 2 |

## Inventaire initial avant validation

Inventaire de 704adf67, v0.332. Les 4704 fichiers représentent 1418666506 octets. Aucun retrait autorisé. Les tailles sont en Mio (1 048 576 octets). Les lignes de chaque tableau sont disjointes.

## Critères et possibilité de reprise

Classement dans l’ordre suivant. Les égalités portent sur les objets Git, indépendamment du nom. Les correspondances de noms dans les fiches sont indicatives, un homonyme peut exister.

- **Références**. Conserver les témoins des tests visuels, leur remplacement demande une validation en jeu.
- **Jeu**. Même contenu que dans prototype/assets. Copie exacte possible depuis la v0.332. Avant tout retrait, vérifier les liens et les scripts qui attendent ce chemin.
- **Double**. Même contenu qu’un fichier précédent de design/essais. Recopie possible. Des métadonnées et fichiers de montage identiques peuvent rester indispensables à plusieurs endroits.
- **Vidéo**. Contrôle ou démonstration à sortir des prochains lots. Refaire une capture avec la scène, le bon état et la cadence d’origine si disponibles. Le rendu identique reste incertain.
- **GIF cité / GIF à vérifier**. Nom trouvé ou absent dans les Markdown de design. Examiner durée, utilité et référence explicite. Garder les présentations utiles et les témoins uniques. Une nouvelle boucle suppose les poses et le minutage.
- **Journal**. Trace d’exécution. Relancer le scénario si disponible, les conditions historiques peuvent différer.
- **Capture**. Ancienne image de contrôle. Reproduction conditionnée au jeu et au scénario historiques. Garder les preuves de décision et les entrées de scripts.
- **Image**. Autres images fixes, y compris sources et planches. Aucune régénération présumée. Examiner en priorité les volumes élevés, préserver les originaux.
- **Autre**. Scripts, notes, paramètres et divers à garder. Reproduction non établie.

## Totaux par nature

| Nature | Fichiers | Mio |
|---|---:|---:|
| image | 1401 | 442.94 |
| GIF cité | 295 | 416.39 |
| jeu | 355 | 185.13 |
| vidéo | 72 | 139.35 |
| capture | 563 | 79.9 |
| autre | 1035 | 64.5 |
| GIF à vérifier | 8 | 13.41 |
| références | 251 | 8.43 |
| double | 548 | 2.83 |
| journal | 176 | 0.06 |

## Détail par chemin sous design/essais/

Chaque ligne regroupe un dossier et ses sous-dossiers. La racine regroupe uniquement ses fichiers directs. Les catégories donnent le nombre de fichiers et le volume en Mio. Le signe < indique un volume inférieur à 0,01 Mio.

| Chemin | Fichiers | Mio | Répartition |
|---|---:|---:|---|
| `gestes_combat/` | 406 | 309.82 | GIF cité (84 · 141.57), jeu (196 · 115.11), image (63 · 43.91), GIF à vérifier (4 · 8.91), vidéo (1 · 0.30), autre (57 · 0.02), double (1 · <0,01) |
| `infanterie_v0326/` | 61 | 96.35 | image (39 · 45.50), vidéo (8 · 27.57), GIF cité (14 · 23.28) |
| `captures/` | 438 | 63.68 | capture (419 · 56.75), GIF cité (3 · 4.33), double (14 · 1.91), vidéo (2 · 0.70) |
| `garnison/` | 77 | 45.26 | image (43 · 26.24), GIF cité (22 · 16.40), jeu (3 · 2.61), autre (8 · <0,01), double (1 · <0,01) |
| `guerrier_iso/` | 36 | 30.09 | image (19 · 22.20), vidéo (3 · 6.57), GIF cité (4 · 1.31), autre (10 · 0.02) |
| `v0109_game_frames/` | 144 | 23.15 | capture (144 · 23.15) |
| `sanglier_peau_continue/` | 53 | 21.62 | autre (33 · 14.68), vidéo (4 · 3.48), image (15 · 3.45), double (1 · <0,01) |
| `crabe_marche_v0270/` | 11 | 19.76 | GIF cité (2 · 13.58), image (6 · 5.53), jeu (3 · 0.65) |
| `silhouettes_v0324/` | 27 | 18.42 | image (16 · 11.74), GIF cité (9 · 6.68), autre (2 · <0,01) |
| `loup_peau_continue/` | 46 | 18.17 | autre (41 · 15.92), jeu (1 · 1.19), image (3 · 1.06), double (1 · <0,01) |
| `golem_marche_v0264/` | 6 | 17.28 | GIF cité (3 · 15.87), jeu (2 · 0.71), image (1 · 0.70) |
| `equilibre_bonus/` | 496 | 16.15 | autre (275 · 15.98), double (146 · 0.12), journal (75 · 0.05) |
| `ours_raccords_v0244/` | 9 | 14.74 | vidéo (4 · 12.74), jeu (3 · 1.21), GIF cité (1 · 0.72), image (1 · 0.07) |
| `ours_appuis_v0244/` | 8 | 14.63 | vidéo (4 · 13.22), image (3 · 1.41), jeu (1 · <0,01) |
| `seigneur_lame_v0274/` | 4 | 14.57 | GIF cité (1 · 7.70), jeu (1 · 5.58), image (2 · 1.29) |
| `tortue_appuis_v0243/` | 7 | 14.11 | vidéo (4 · 12.99), image (2 · 1.12), autre (1 · <0,01) |
| `seigneur_fendre_v0270/` | 7 | 13.79 | image (3 · 9.06), jeu (1 · 3.08), GIF cité (1 · 1.65), autre (2 · <0,01) |
| `seigneur_frappe_v0270/` | 7 | 13.69 | image (3 · 9.18), jeu (1 · 3.08), GIF à vérifier (1 · 1.43), autre (2 · <0,01) |
| `paladin_frappe_v0270/` | 6 | 12.35 | image (3 · 8.54), jeu (1 · 2.73), GIF à vérifier (1 · 1.08), autre (1 · <0,01) |
| `tortue_inclinaison_v0244/` | 4 | 12.07 | vidéo (2 · 11.44), image (2 · 0.63) |
| `paladin_lumiere_v0270/` | 7 | 12.00 | jeu (5 · 10.91), GIF cité (1 · 1.10), autre (1 · <0,01) |
| `golem_virages_v0264/` | 6 | 11.55 | GIF cité (2 · 9.27), image (3 · 2.28), jeu (1 · <0,01) |
| `tortue_ancienne_60_v0243/` | 9 | 11.52 | vidéo (5 · 10.84), jeu (2 · 0.68), autre (2 · <0,01) |
| `seigneur_frappe_sol_v0270/` | 5 | 10.95 | image (3 · 9.31), GIF cité (1 · 1.64), autre (1 · <0,01) |
| `golem_appuis_v0264/` | 6 | 10.82 | GIF cité (2 · 9.40), jeu (3 · 1.30), image (1 · 0.11) |
| `seigneur_raccord_v0272/` | 3 | 10.26 | image (2 · 7.73), GIF cité (1 · 2.53) |
| `ours_patte_angle_v0244/` | 6 | 10.16 | vidéo (2 · 9.02), image (3 · 1.14), double (1 · <0,01) |
| `seigneur_image_par_image_v2_v0270/` | 33 | 10.08 | image (28 · 9.58), GIF cité (1 · 0.36), double (3 · 0.14), autre (1 · <0,01) |
| `crabe_entree_v0270/` | 7 | 10.05 | GIF cité (2 · 8.76), jeu (5 · 1.28) |
| `troll_lancer/` | 11 | 9.64 | GIF cité (5 · 8.25), image (6 · 1.39) |
| `./` | 494 | 9.62 | autre (483 · 7.65), image (8 · 1.34), vidéo (2 · 0.46), double (1 · 0.18) |
| `bouquetin_charge_v0264/` | 15 | 9.24 | jeu (12 · 6.43), GIF cité (2 · 2.64), image (1 · 0.17) |
| `seigneur_cri_raccord_v0272/` | 3 | 8.71 | jeu (1 · 5.86), image (1 · 2.18), GIF cité (1 · 0.66) |
| `seigneur_120_v0270/` | 3 | 8.62 | image (1 · 5.54), GIF cité (2 · 3.08) |
| `loup_transfert_poids/` | 14 | 8.51 | autre (14 · 8.51) |
| `tortue_marche_48_v0243/` | 7 | 8.49 | vidéo (4 · 7.94), image (1 · 0.54), autre (2 · <0,01) |
| `scorpion_course_v0270/` | 6 | 8.45 | GIF cité (2 · 6.52), image (1 · 1.35), jeu (3 · 0.58) |
| `captures_reference/` | 251 | 8.43 | références (251 · 8.43) |
| `seigneur_cri_v0270/` | 3 | 7.87 | image (2 · 7.35), GIF cité (1 · 0.52) |
| `taupe_marche_v0270/` | 6 | 7.70 | GIF cité (2 · 5.73), image (1 · 1.28), jeu (3 · 0.69) |
| `eclaireur_gobelin/` | 6 | 7.22 | jeu (4 · 5.16), GIF cité (1 · 1.96), image (1 · 0.09) |
| `bouquetin_marche_v0263/` | 6 | 6.63 | GIF cité (3 · 4.97), jeu (3 · 1.66) |
| `loup_virages/` | 14 | 6.54 | image (7 · 4.72), vidéo (6 · 1.81), autre (1 · 0.01) |
| `taupe_souterrain_v0270/` | 6 | 6.39 | GIF cité (2 · 6.24), jeu (4 · 0.15) |
| `braise_course_v0264/` | 7 | 6.33 | GIF cité (3 · 4.40), jeu (3 · 1.04), image (1 · 0.89) |
| `seigneur_image_par_image_v0270/` | 22 | 5.98 | image (20 · 5.67), GIF cité (1 · 0.26), double (1 · 0.05) |
| `heros_deux_sens_v0279/` | 4 | 5.93 | GIF cité (3 · 5.77), image (1 · 0.16) |
| `tortue_marche_souple_v0243/` | 6 | 5.84 | GIF cité (4 · 5.43), image (1 · 0.41), autre (1 · <0,01) |
| `boutique_guetteurs/` | 43 | 5.60 | image (43 · 5.60) |
| `gardes_v0325/` | 8 | 5.51 | image (8 · 5.51) |
| `boss_marche/` | 4 | 5.32 | GIF cité (2 · 5.07), image (2 · 0.25) |
| `ours_marche_v0244/` | 8 | 5.16 | vidéo (4 · 4.40), image (3 · 0.76), autre (1 · <0,01) |
| `sanglier_virages/` | 26 | 4.92 | image (4 · 3.39), vidéo (3 · 1.47), autre (18 · 0.06), double (1 · <0,01) |
| `cadrage_v0325/` | 10 | 4.86 | GIF cité (2 · 3.43), image (8 · 1.42) |
| `pieges_filtrage_v0279/` | 6 | 4.41 | GIF cité (4 · 4.16), image (2 · 0.25) |
| `affixes_chapitres_v0247/` | 14 | 4.41 | image (13 · 4.15), GIF cité (1 · 0.26) |
| `gueule_de_vase/` | 9 | 4.24 | GIF cité (1 · 2.76), jeu (1 · 0.78), image (5 · 0.55), vidéo (1 · 0.16), autre (1 · <0,01) |
| `cotes_necropole_refonte/` | 12 | 3.88 | image (12 · 3.88) |
| `pilote_animations/` | 4 | 3.83 | vidéo (2 · 3.52), image (2 · 0.31) |
| `animation_loup_corps/` | 12 | 3.76 | vidéo (1 · 3.73), autre (8 · 0.02), double (3 · <0,01) |
| `seigneur_repos_v0270/` | 3 | 3.50 | jeu (1 · 3.08), GIF cité (1 · 0.42), autre (1 · <0,01) |
| `animation_loup_24_poses/` | 11 | 3.32 | image (2 · 2.23), vidéo (1 · 1.07), autre (8 · 0.02) |
| `animation_loup_appuis/` | 11 | 3.21 | vidéo (1 · 2.34), image (1 · 0.85), autre (9 · 0.02) |
| `siege_v0326/` | 4 | 3.18 | image (4 · 3.18) |
| `orc_appuis/` | 3 | 3.18 | vidéo (1 · 3.03), image (1 · 0.15), autre (1 · <0,01) |
| `paladin_repos_v0270/` | 3 | 3.00 | jeu (1 · 2.73), GIF cité (1 · 0.27), autre (1 · <0,01) |
| `chefs_v0326/` | 4 | 2.97 | image (4 · 2.97) |
| `releve_dessinee_v0243/` | 5 | 2.90 | jeu (1 · 1.74), GIF cité (2 · 0.95), image (1 · 0.21), autre (1 · <0,01) |
| `scorpion_elimination_v0270/` | 4 | 2.87 | GIF cité (2 · 2.84), jeu (2 · 0.03) |
| `arbaletes_filtrage_v0279/` | 6 | 2.72 | GIF cité (4 · 2.54), image (2 · 0.18) |
| `audit_profondeur_v0286/` | 10 | 2.71 | image (9 · 2.71), autre (1 · <0,01) |
| `desert_ch12/` | 4 | 2.70 | GIF cité (1 · 2.18), image (3 · 0.52) |
| `brise_remparts/` | 2 | 2.69 | GIF cité (1 · 2.57), image (1 · 0.12) |
| `golem_eclatement_v0270/` | 4 | 2.66 | GIF cité (2 · 2.58), jeu (2 · 0.07) |
| `necro_ch20/` | 6 | 2.65 | image (4 · 2.30), GIF cité (1 · 0.36), autre (1 · <0,01) |
| `veterans_filtrage_v0279/` | 6 | 2.63 | GIF cité (4 · 2.45), image (2 · 0.17) |
| `colosse/` | 2 | 2.62 | GIF cité (1 · 2.51), image (1 · 0.11) |
| `iles_ch16/` | 3 | 2.60 | GIF cité (1 · 2.24), image (2 · 0.37) |
| `garde_noir/` | 2 | 2.43 | GIF cité (1 · 2.33), image (1 · 0.10) |
| `capitaine_marche/` | 2 | 2.37 | GIF cité (1 · 2.28), image (1 · 0.09) |
| `eclaireurs_v0326/` | 4 | 2.32 | image (4 · 2.32) |
| `volcan_variantes/` | 6 | 2.27 | image (6 · 2.27) |
| `effets_boutique/` | 13 | 2.23 | GIF cité (2 · 1.23), image (5 · 1.00), jeu (6 · <0,01) |
| `lots_codex_v0331/` | 3 | 2.18 | image (3 · 2.18) |
| `seigneur_armé_v0291/` | 3 | 2.14 | GIF cité (2 · 1.98), image (1 · 0.16) |
| `garde_royal/` | 2 | 2.13 | GIF cité (1 · 2.03), image (1 · 0.10) |
| `citadelles_extension/` | 6 | 2.11 | image (5 · 2.11), autre (1 · <0,01) |
| `heroic_impact_v0279/` | 3 | 2.06 | GIF cité (2 · 1.96), image (1 · 0.10) |
| `crabe_elimination_face_v0270/` | 2 | 1.99 | GIF à vérifier (2 · 1.99) |
| `ardoises_21_40/` | 7 | 1.99 | image (6 · 1.99), autre (1 · <0,01) |
| `releve_appuis_v0241/` | 2 | 1.98 | GIF cité (2 · 1.98) |
| `eclaireur_elfe/` | 2 | 1.95 | GIF cité (1 · 1.86), image (1 · 0.09) |
| `boutique_v0325/` | 6 | 1.92 | image (6 · 1.92) |
| `citadelles/` | 14 | 1.86 | jeu (8 · 1.11), image (5 · 0.75), autre (1 · <0,01) |
| `images_interface_v0292/` | 2 | 1.83 | image (2 · 1.83) |
| `paladin_eclat_v0291/` | 3 | 1.79 | GIF cité (2 · 1.65), image (1 · 0.13) |
| `gue_01_20/` | 6 | 1.78 | image (5 · 1.77), autre (1 · <0,01) |
| `paladin_virage_v0279/` | 2 | 1.68 | GIF cité (1 · 1.64), image (1 · 0.04) |
| `fantassin/` | 2 | 1.68 | GIF cité (1 · 1.59), image (1 · 0.09) |
| `crabe_v0270/` | 2 | 1.66 | image (2 · 1.66) |
| `courants_aigles_v0283/` | 2 | 1.64 | GIF cité (1 · 1.46), image (1 · 0.19) |
| `volcan/` | 12 | 1.63 | image (6 · 0.90), jeu (5 · 0.67), autre (1 · 0.06) |
| `machines_filtrage_v0279/` | 3 | 1.59 | GIF cité (2 · 1.48), image (1 · 0.12) |
| `eaux_v0178/` | 5 | 1.59 | image (5 · 1.59) |
| `paladin_v0270/` | 2 | 1.59 | jeu (1 · 1.52), image (1 · 0.07) |
| `tortue_marche_v0243/` | 5 | 1.58 | GIF cité (2 · 1.38), image (2 · 0.20), autre (1 · <0,01) |
| `pillage_filtrage_v0279/` | 3 | 1.57 | GIF cité (2 · 1.46), image (1 · 0.11) |
| `seigneur_v0270/` | 2 | 1.54 | jeu (1 · 1.46), image (1 · 0.07) |
| `totem_ancien_v0279/` | 3 | 1.53 | GIF cité (2 · 1.43), image (1 · 0.10) |
| `marais_51_60/` | 6 | 1.52 | image (5 · 1.52), autre (1 · 0.01) |
| `mage_incantation/` | 2 | 1.51 | GIF cité (1 · 1.32), image (1 · 0.20) |
| `crabe_elimination_v0270/` | 4 | 1.50 | GIF cité (2 · 1.48), jeu (2 · 0.03) |
| `balistes_filtrage_v0279/` | 3 | 1.47 | GIF cité (2 · 1.38), image (1 · 0.09) |
| `cartes_v0325/` | 5 | 1.47 | image (5 · 1.47) |
| `scorpion_v0270/` | 2 | 1.46 | image (2 · 1.46) |
| `taupe_elimination_v0270/` | 4 | 1.44 | GIF cité (2 · 1.41), jeu (2 · 0.03) |
| `audit_lisibilite_v0290/` | 4 | 1.43 | image (4 · 1.43) |
| `garnison_v0325/` | 2 | 1.41 | GIF cité (1 · 1.06), image (1 · 0.35) |
| `equilibre_factions/` | 3 | 1.36 | autre (3 · 1.36) |
| `cumul_fin_vague_v0295/` | 3 | 1.35 | GIF cité (1 · 1.11), image (2 · 0.25) |
| `armes_fines_volcan_v0279/` | 4 | 1.34 | GIF cité (3 · 1.22), image (1 · 0.12) |
| `taupe_v0270/` | 2 | 1.33 | image (2 · 1.33) |
| `soutien_filtrage_v0279/` | 3 | 1.33 | GIF cité (2 · 1.25), image (1 · 0.09) |
| `profondeur_v0287/` | 3 | 1.32 | image (3 · 1.32) |
| `mages_feu_v0279/` | 3 | 1.29 | GIF cité (2 · 1.20), image (1 · 0.08) |
| `courants_v0263/` | 2 | 1.25 | GIF cité (1 · 0.98), image (1 · 0.26) |
| `armes_fines_v0279/` | 4 | 1.24 | GIF cité (3 · 1.13), image (1 · 0.12) |
| `alarme_v0248/` | 2 | 1.24 | GIF cité (1 · 0.97), image (1 · 0.27) |
| `arbaletrier_tir/` | 5 | 1.22 | GIF cité (1 · 0.90), image (2 · 0.32), autre (2 · 0.01) |
| `vents_contraires/` | 4 | 1.21 | GIF cité (1 · 0.70), image (3 · 0.50) |
| `miasma_v0248/` | 2 | 1.18 | GIF cité (1 · 1.00), image (1 · 0.19) |
| `lisibilite_v0291/` | 2 | 1.18 | image (2 · 1.18) |
| `eruption_cendres/` | 2 | 1.18 | GIF cité (1 · 1.03), image (1 · 0.15) |
| `mages_foudre_givre_v0279/` | 3 | 1.17 | GIF cité (2 · 1.09), image (1 · 0.07) |
| `brume_marine_v0283/` | 1 | 1.13 | image (1 · 1.13) |
| `controle_visuel_v0176/` | 4 | 1.13 | image (4 · 1.13) |
| `aigle_revenant_v0241/` | 4 | 1.05 | GIF cité (2 · 0.70), image (2 · 0.35) |
| `eboulement_refonte/` | 6 | 1.03 | image (6 · 1.03) |
| `mines_ch14/` | 4 | 1.03 | GIF cité (1 · 0.64), image (3 · 0.38) |
| `talents_v0301/` | 5 | 1.01 | image (5 · 1.01) |
| `tempete_refonte/` | 6 | 0.97 | image (6 · 0.97) |
| `courants_v0274/` | 2 | 0.93 | GIF cité (1 · 0.61), image (1 · 0.32) |
| `menus_v0299/` | 4 | 0.92 | image (4 · 0.92) |
| `golem_braises_raccord_v0272/` | 2 | 0.91 | GIF cité (2 · 0.91) |
| `courants_v0273/` | 2 | 0.91 | GIF cité (1 · 0.77), image (1 · 0.14) |
| `eaux_inondees/` | 16 | 0.90 | image (5 · 0.78), jeu (10 · 0.10), autre (1 · 0.02) |
| `encart_heroique_v0294/` | 5 | 0.90 | image (5 · 0.90) |
| `aigles_refonte/` | 4 | 0.89 | image (4 · 0.89) |
| `menus_v0300/` | 5 | 0.89 | image (5 · 0.89) |
| `icones_interface_lot5/` | 23 | 0.89 | image (7 · 0.88), jeu (16 · 0.01) |
| `iles_refonte/` | 4 | 0.88 | image (4 · 0.88) |
| `offres_v0313/` | 6 | 0.88 | image (6 · 0.88) |
| `offres_v0316/` | 4 | 0.85 | image (4 · 0.85) |
| `crue_v0247/` | 2 | 0.85 | GIF cité (1 · 0.67), image (1 · 0.17) |
| `offres_v0315/` | 3 | 0.84 | image (3 · 0.84) |
| `desert_refonte/` | 4 | 0.84 | image (4 · 0.84) |
| `cartouches_armes_v0282/` | 4 | 0.80 | image (4 · 0.80) |
| `achatduo_exemple_v0324/` | 5 | 0.80 | image (5 · 0.80) |
| `boutique_cartes_v0330/` | 4 | 0.80 | image (3 · 0.59), double (1 · 0.21) |
| `marais_46_50/` | 5 | 0.77 | image (4 · 0.77), autre (1 · <0,01) |
| `boutique_v0324/` | 6 | 0.77 | image (6 · 0.77) |
| `ecran_mission_v0296/` | 5 | 0.77 | image (5 · 0.77) |
| `mines_refonte/` | 4 | 0.76 | image (4 · 0.76) |
| `recompenses_campagne_v0294/` | 5 | 0.75 | image (5 · 0.75) |
| `braise_extinction_v0270/` | 4 | 0.74 | GIF cité (2 · 0.72), jeu (2 · 0.03) |
| `bandeau_brume_v0274/` | 5 | 0.73 | image (3 · 0.73), jeu (2 · <0,01) |
| `citadelles_refonte/` | 4 | 0.72 | image (4 · 0.72) |
| `bandeau_tempete_v0274/` | 5 | 0.71 | image (3 · 0.70), jeu (2 · <0,01) |
| `prevision_v0311/` | 4 | 0.70 | image (4 · 0.70) |
| `profils_exemple_v0324/` | 4 | 0.68 | image (4 · 0.68) |
| `braises_eruptions_v0284/` | 4 | 0.67 | image (4 · 0.67) |
| `route_exemple_v0324/` | 4 | 0.67 | image (4 · 0.67) |
| `eboulement_transitions/` | 3 | 0.65 | GIF cité (2 · 0.53), image (1 · 0.12) |
| `bandeau_courants_v0274/` | 5 | 0.65 | image (3 · 0.65), jeu (2 · <0,01) |
| `bandeau_vapeurs_v0274/` | 5 | 0.64 | image (3 · 0.64), jeu (2 · <0,01) |
| `silhouettes_siege_v0279/` | 4 | 0.64 | GIF cité (1 · 0.37), image (3 · 0.27) |
| `bonus_detail_heroique_v0294/` | 3 | 0.64 | image (3 · 0.64) |
| `souldrain_v0247/` | 2 | 0.63 | GIF cité (1 · 0.36), image (1 · 0.27) |
| `rencontres_v0294/` | 5 | 0.63 | image (4 · 0.63), autre (1 · <0,01) |
| `garnison_cor_v0284/` | 2 | 0.63 | image (2 · 0.63) |
| `repere_choix_v0322/` | 4 | 0.62 | image (4 · 0.62) |
| `Brume_marine/` | 3 | 0.61 | image (3 · 0.61) |
| `alignement_effets_v0324/` | 3 | 0.61 | image (3 · 0.61) |
| `bandeau_eboulement_v0274/` | 5 | 0.61 | image (3 · 0.61), jeu (2 · <0,01) |
| `bandeau_crue_v0274/` | 5 | 0.60 | image (3 · 0.60), jeu (2 · <0,01) |
| `avantboost_exemple_v0324/` | 3 | 0.60 | image (3 · 0.60) |
| `portee_tempete_v0275/` | 3 | 0.60 | image (3 · 0.60) |
| `bandeau_drain_v0274/` | 5 | 0.59 | image (3 · 0.59), jeu (2 · <0,01) |
| `icone_eruptions_v0287/` | 3 | 0.59 | image (3 · 0.59) |
| `bandeau_eruptions_v0274/` | 5 | 0.59 | image (3 · 0.59), jeu (2 · <0,01) |
| `lisibilite_plateau/` | 6 | 0.59 | image (5 · 0.59), autre (1 · <0,01) |
| `plateau_sans_numeros_v0283/` | 3 | 0.58 | image (3 · 0.58) |
| `offres_v0314/` | 5 | 0.58 | image (5 · 0.58) |
| `touches_degagement_v0294/` | 3 | 0.58 | image (2 · 0.58), autre (1 · <0,01) |
| `bilan_v0298/` | 4 | 0.58 | image (4 · 0.58) |
| `coast_ch17/` | 3 | 0.57 | image (3 · 0.57) |
| `boutique_v0302/` | 3 | 0.57 | image (3 · 0.57) |
| `bandeau_vents_v0274/` | 4 | 0.56 | image (3 · 0.56), jeu (1 · <0,01) |
| `seuilhero_exemple_v0324/` | 3 | 0.55 | image (3 · 0.55) |
| `medaillon_eruptions_v0289/` | 1 | 0.55 | image (1 · 0.55) |
| `marais_41_45/` | 4 | 0.55 | image (3 · 0.54), autre (1 · <0,01) |
| `degats_comparatif_v0323/` | 4 | 0.53 | image (4 · 0.53) |
| `reset_talents_v0294/` | 4 | 0.53 | image (4 · 0.53) |
| `offres_v0317/` | 3 | 0.53 | image (3 · 0.53) |
| `choix_faction_v0294/` | 4 | 0.53 | image (4 · 0.53) |
| `renfort_comparatif_v0322/` | 4 | 0.52 | image (4 · 0.52) |
| `reperes_plateau_v0293/` | 2 | 0.52 | image (2 · 0.52) |
| `necro_ch19/` | 3 | 0.52 | image (3 · 0.52) |
| `entete_talents_v0294/` | 4 | 0.52 | image (4 · 0.52) |
| `iles_ch15/` | 3 | 0.52 | image (3 · 0.52) |
| `reparations_v0295/` | 2 | 0.51 | GIF cité (1 · 0.46), image (1 · 0.05) |
| `archer_tir/` | 8 | 0.51 | image (2 · 0.32), vidéo (4 · 0.18), autre (2 · 0.01) |
| `inspection_complete_v0279/` | 3 | 0.50 | image (2 · 0.34), double (1 · 0.16) |
| `offres_v0318/` | 2 | 0.50 | image (2 · 0.50) |
| `reperes_desert_littoral_v0283/` | 1 | 0.49 | image (1 · 0.49) |
| `gainhero_exemple_v0324/` | 3 | 0.49 | image (3 · 0.49) |
| `bouquetin_elimination_v0264/` | 4 | 0.49 | GIF cité (1 · 0.38), image (1 · 0.09), jeu (2 · 0.02) |
| `etats_v0325/` | 3 | 0.48 | image (3 · 0.48) |
| `voisins_exemple_v0324/` | 3 | 0.48 | image (3 · 0.48) |
| `bonusduo_exemple_v0324/` | 3 | 0.47 | image (3 · 0.47) |
| `reperes_v0322/` | 4 | 0.47 | image (4 · 0.47) |
| `choixfiche_exemple_v0324/` | 3 | 0.46 | image (3 · 0.46) |
| `trajet_boutique_v0322/` | 5 | 0.46 | image (5 · 0.46) |
| `profils_boutique_v0322/` | 5 | 0.46 | image (5 · 0.46) |
| `bandeau_eruptions_v0287/` | 2 | 0.45 | image (2 · 0.45) |
| `synergies_cases_v0287/` | 3 | 0.44 | image (3 · 0.44) |
| `prochain_rang_v0294/` | 4 | 0.44 | image (3 · 0.44), autre (1 · <0,01) |
| `revenants_drain_v0283/` | 2 | 0.44 | image (2 · 0.44) |
| `rappels_heroiques_v0294/` | 3 | 0.44 | image (3 · 0.44) |
| `survol_prevision_v0295/` | 3 | 0.44 | image (3 · 0.44) |
| `reperes_v0320/` | 4 | 0.43 | image (4 · 0.43) |
| `apercu_recrutement_v0294/` | 4 | 0.43 | image (3 · 0.43), autre (1 · <0,01) |
| `progression_faction_v0294/` | 3 | 0.42 | image (3 · 0.42) |
| `bandeau_boss_v0295/` | 3 | 0.41 | image (3 · 0.41) |
| `retrait_renfort_v0324/` | 2 | 0.41 | image (2 · 0.41) |
| `voisins_comparatif_v0323/` | 3 | 0.41 | image (3 · 0.41) |
| `rayon_comparatif_v0323/` | 3 | 0.41 | image (3 · 0.41) |
| `dernier_souffle_v0295/` | 2 | 0.41 | GIF cité (1 · 0.33), image (1 · 0.08) |
| `cibles_comparatif_v0323/` | 3 | 0.41 | image (3 · 0.41) |
| `duree_comparatif_v0323/` | 3 | 0.41 | image (3 · 0.41) |
| `desert_ch11/` | 2 | 0.40 | image (2 · 0.40) |
| `effets_avant_amelioration_v0324/` | 2 | 0.39 | image (2 · 0.39) |
| `retour_survol_v0324/` | 2 | 0.39 | image (2 · 0.39) |
| `familles_cartes_v0324/` | 2 | 0.39 | image (2 · 0.39) |
| `apercu_renfort_v0324/` | 2 | 0.39 | image (2 · 0.39) |
| `priorite_apercus_v0324/` | 2 | 0.38 | image (2 · 0.38) |
| `cadence_comparatif_v0323/` | 3 | 0.38 | image (3 · 0.38) |
| `fiche_heroique_v0272/` | 2 | 0.38 | image (2 · 0.38) |
| `profondeur_nappes_v0287/` | 2 | 0.38 | image (2 · 0.38) |
| `bonus_v0297/` | 3 | 0.38 | image (3 · 0.38) |
| `portraits_defenseurs_v0294/` | 6 | 0.37 | image (4 · 0.37), autre (2 · <0,01) |
| `roles_cartes_v0324/` | 2 | 0.37 | image (2 · 0.37) |
| `apresboost_exemple_v0324/` | 2 | 0.37 | image (2 · 0.37) |
| `portee_comparatif_v0323/` | 3 | 0.36 | image (3 · 0.36) |
| `forge_ardente_v0295/` | 2 | 0.36 | GIF cité (1 · 0.30), image (1 · 0.07) |
| `signaux_fin_vague_v0307/` | 3 | 0.36 | image (3 · 0.36) |
| `deux_forteresses/` | 4 | 0.36 | vidéo (2 · 0.28), image (1 · 0.07), autre (1 · <0,01) |
| `mines_ch13/` | 2 | 0.36 | image (2 · 0.36) |
| `signal_protections_v0295/` | 2 | 0.36 | GIF cité (1 · 0.31), image (1 · 0.05) |
| `icones_talents_v0294/` | 4 | 0.36 | image (3 · 0.36), autre (1 · <0,01) |
| `navigation_comparatif_v0322/` | 3 | 0.36 | image (3 · 0.36) |
| `boutique_v0328/` | 2 | 0.35 | image (2 · 0.35) |
| `touches_cases_v0291/` | 2 | 0.35 | image (2 · 0.35) |
| `refonte_cartes/` | 3 | 0.35 | image (3 · 0.35) |
| `prevision_entrees_v0275/` | 2 | 0.35 | image (2 · 0.35) |
| `avertissement_eruptions/` | 4 | 0.35 | image (3 · 0.27), vidéo (1 · 0.08) |
| `offres_v0319/` | 2 | 0.35 | image (2 · 0.35) |
| `degats_forteresses/` | 2 | 0.35 | image (2 · 0.35) |
| `ecarts_boutique_v0322/` | 4 | 0.34 | image (4 · 0.34) |
| `chronologie_prevision_v0295/` | 2 | 0.33 | image (2 · 0.33) |
| `chapitres_biomes_v0294/` | 4 | 0.33 | image (3 · 0.32), autre (1 · 0.01) |
| `crabe_inspection_v0295/` | 2 | 0.33 | image (2 · 0.33) |
| `capacites_prevision_v0295/` | 3 | 0.33 | image (3 · 0.33) |
| `delai_exemple_v0324/` | 2 | 0.33 | image (2 · 0.33) |
| `promotions_v0296/` | 2 | 0.33 | GIF cité (1 · 0.27), image (1 · 0.06) |
| `fiche_inspection_v0309/` | 3 | 0.33 | image (3 · 0.33) |
| `aura_exemple_v0324/` | 2 | 0.33 | image (2 · 0.33) |
| `pistes_entrees_v0320/` | 2 | 0.33 | image (2 · 0.33) |
| `duree_boutique_v0322/` | 4 | 0.32 | image (4 · 0.32) |
| `marque_exemple_v0324/` | 2 | 0.32 | image (2 · 0.32) |
| `butin_exemple_v0324/` | 2 | 0.32 | image (2 · 0.32) |
| `experience_exemple_v0324/` | 2 | 0.31 | image (2 · 0.31) |
| `profondeur_statique_v0284/` | 3 | 0.31 | image (3 · 0.31) |
| `miniatures_littoral_v0275/` | 2 | 0.31 | image (2 · 0.31) |
| `blessure_exemple_v0324/` | 2 | 0.31 | image (2 · 0.31) |
| `familles_exemple_v0324/` | 2 | 0.31 | image (2 · 0.31) |
| `roles_exemple_v0324/` | 2 | 0.31 | image (2 · 0.31) |
| `scorpion_inspection_v0295/` | 2 | 0.30 | image (2 · 0.30) |
| `reperes_ensemble_v0291/` | 2 | 0.30 | image (2 · 0.30) |
| `reperes_v0323/` | 6 | 0.30 | image (6 · 0.30) |
| `affixes_entete_v0295/` | 2 | 0.30 | image (2 · 0.30) |
| `portraits_ennemis_v0294/` | 5 | 0.30 | image (4 · 0.29), autre (1 · <0,01) |
| `crabe_elimination_v0272/` | 1 | 0.29 | GIF cité (1 · 0.29) |
| `signal_breche_v0275/` | 2 | 0.29 | image (2 · 0.29) |
| `panneau_boss_v0275/` | 2 | 0.29 | image (2 · 0.29) |
| `maillon_synergies_v0290/` | 1 | 0.29 | image (1 · 0.29) |
| `jauge_forteresse_v0291/` | 2 | 0.29 | image (2 · 0.29) |
| `cumul_forteresse_v0295/` | 2 | 0.29 | GIF cité (1 · 0.23), image (1 · 0.07) |
| `decompte_vague_v0295/` | 2 | 0.29 | image (2 · 0.29) |
| `synergies_portraits_v0295/` | 2 | 0.28 | image (2 · 0.28) |
| `maillon_liseres_v0291/` | 2 | 0.28 | image (2 · 0.28) |
| `ennemi_survole_v0275/` | 2 | 0.28 | image (2 · 0.28) |
| `boutique_v0326/` | 2 | 0.27 | image (2 · 0.27) |
| `pastilles_niveau_v0287/` | 2 | 0.27 | image (2 · 0.27) |
| `trajet_comparatif_v0323/` | 2 | 0.27 | image (2 · 0.27) |
| `pause_vague_v0295/` | 3 | 0.27 | image (3 · 0.27) |
| `aura_boutique_v0322/` | 3 | 0.27 | image (3 · 0.27) |
| `releve_fiche_v0295/` | 2 | 0.27 | image (2 · 0.27) |
| `champions_v0263/` | 2 | 0.27 | image (2 · 0.27) |
| `liens_synergies_v0275/` | 2 | 0.27 | image (2 · 0.27) |
| `paladin_aura_v0272/` | 3 | 0.27 | image (1 · 0.26), jeu (2 · <0,01) |
| `ecran_mission_v0295/` | 3 | 0.27 | image (3 · 0.27) |
| `etat_comparatif_v0322/` | 4 | 0.27 | image (4 · 0.27) |
| `veterans_boutique_v0322/` | 3 | 0.27 | image (3 · 0.27) |
| `prix_comparatif_v0323/` | 2 | 0.26 | image (2 · 0.26) |
| `miniatures_campagne_ensemble_v0275/` | 2 | 0.26 | image (2 · 0.26) |
| `cartouches_mine_v0282/` | 2 | 0.26 | image (2 · 0.26) |
| `crabe_vol_v0272/` | 3 | 0.26 | GIF cité (1 · 0.13), image (1 · 0.13), jeu (1 · 0.01) |
| `ralenti_boutique_v0322/` | 3 | 0.26 | image (3 · 0.26) |
| `maillon_192_v0296/` | 2 | 0.26 | image (2 · 0.26) |
| `pages_boutique_v0322/` | 2 | 0.26 | image (2 · 0.26) |
| `portee_tir_ellipse_v0275/` | 3 | 0.26 | image (3 · 0.26) |
| `portee_tir_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `signaux_porte_v0308/` | 3 | 0.25 | image (3 · 0.25) |
| `encart_heroique_v0272/` | 2 | 0.25 | image (2 · 0.25) |
| `gardienne_survol_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `marque_boutique_v0322/` | 3 | 0.25 | image (3 · 0.25) |
| `explosion_boutique_v0322/` | 3 | 0.25 | image (3 · 0.25) |
| `portee_tir_anneau_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `butin_boutique_v0322/` | 3 | 0.25 | image (3 · 0.25) |
| `portee_tir_contour_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `mission_v0312/` | 5 | 0.25 | image (5 · 0.25) |
| `portee_tir_contour_ferme_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `miniatures_volcan_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `entree_ennemi_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `cor_icones_v0321/` | 2 | 0.25 | image (2 · 0.25) |
| `reperes_emplacements_v0275/` | 2 | 0.25 | image (2 · 0.25) |
| `blessure_boutique_v0322/` | 3 | 0.24 | image (3 · 0.24) |
| `fiche_attaquants_v0310/` | 2 | 0.24 | image (2 · 0.24) |
| `fiche_defenseur_v0294/` | 3 | 0.24 | image (2 · 0.23), autre (1 · 0.01) |
| `miniatures_mines_v0275/` | 2 | 0.24 | image (2 · 0.24) |
| `miniatures_decors_marais_v0275/` | 2 | 0.23 | image (2 · 0.23) |
| `bouclier_fiche_v0295/` | 2 | 0.23 | image (2 · 0.23) |
| `capacites_biomes_v0295/` | 2 | 0.23 | image (2 · 0.23) |
| `miniatures_desert_v0275/` | 2 | 0.23 | image (2 · 0.23) |
| `etats_v0332/` | 3 | 0.23 | image (3 · 0.23) |
| `gardienne_fiche_v0295/` | 2 | 0.23 | image (2 · 0.23) |
| `reperes_routes_v0291/` | 2 | 0.23 | image (2 · 0.23) |
| `pv_ennemis_v0294/` | 3 | 0.22 | image (2 · 0.22), autre (1 · <0,01) |
| `taupe_inspection_v0295/` | 2 | 0.22 | image (2 · 0.22) |
| `miniatures_marais_v0275/` | 2 | 0.22 | image (2 · 0.22) |
| `resultat_plateau_v0295/` | 2 | 0.22 | image (2 · 0.22) |
| `miniatures_citadelles_v0275/` | 2 | 0.22 | image (2 · 0.22) |
| `onglets_v0274/` | 2 | 0.22 | image (2 · 0.22) |
| `miniatures_iles_v0275/` | 2 | 0.22 | image (2 · 0.22) |
| `annonces_vague_v0275/` | 5 | 0.22 | image (2 · 0.21), jeu (3 · <0,01) |
| `miniatures_necropole_v0275/` | 2 | 0.21 | image (2 · 0.21) |
| `perte_pv_compacte_v0291/` | 2 | 0.21 | image (2 · 0.21) |
| `gueule_soins_v0295/` | 2 | 0.21 | image (2 · 0.21) |
| `miniatures_ardoises_v0275/` | 2 | 0.21 | image (2 · 0.21) |
| `miniatures_entrees_v0275/` | 2 | 0.21 | image (2 · 0.21) |
| `silhouettes_tir_v0279/` | 2 | 0.21 | image (2 · 0.21) |
| `pv_entiers_v0303/` | 4 | 0.21 | image (4 · 0.21) |
| `jauges_ennemis_v0291/` | 2 | 0.21 | image (2 · 0.21) |
| `touches_cases_v0294/` | 2 | 0.21 | image (1 · 0.21), autre (1 · <0,01) |
| `miniatures_forteresses_v0275/` | 2 | 0.21 | image (2 · 0.21) |
| `bouquetin_inspection_v0295/` | 2 | 0.21 | image (2 · 0.21) |
| `golem_inspection_v0295/` | 2 | 0.20 | image (2 · 0.20) |
| `chevrons_eruptions_v0321/` | 1 | 0.20 | image (1 · 0.20) |
| `prerequis_talents_v0295/` | 2 | 0.20 | image (2 · 0.20) |
| `bilan_essentiel_v0294/` | 4 | 0.20 | image (3 · 0.19), autre (1 · 0.01) |
| `miniatures_decors_gue_v0275/` | 2 | 0.20 | image (2 · 0.20) |
| `effets_temporaires_v0295/` | 2 | 0.20 | image (2 · 0.20) |
| `bulle_barre_degagée_v0291/` | 2 | 0.20 | image (2 · 0.20) |
| `bonus_acquis_v0294/` | 3 | 0.20 | image (2 · 0.19), autre (1 · <0,01) |
| `traits_inspection_v0295/` | 2 | 0.19 | image (2 · 0.19) |
| `magma_v0264/` | 1 | 0.19 | image (1 · 0.19) |
| `offres_bonus_v0294/` | 4 | 0.19 | image (3 · 0.19), autre (1 · <0,01) |
| `repere_vitesse_v0275/` | 2 | 0.19 | image (2 · 0.19) |
| `choix_boutique_v0322/` | 2 | 0.19 | image (2 · 0.19) |
| `onglets_difficulte_v0272/` | 6 | 0.19 | image (2 · 0.18), jeu (4 · <0,01) |
| `choix_bonus_v0306/` | 3 | 0.19 | image (3 · 0.19) |
| `bilan_defenseurs_v0294/` | 3 | 0.18 | image (2 · 0.16), autre (1 · 0.02) |
| `stats_boutique_v0322/` | 2 | 0.18 | image (2 · 0.18) |
| `bonus_niveaux_offre_v0298/` | 2 | 0.18 | image (2 · 0.18) |
| `bonus_etats_v0298/` | 2 | 0.17 | image (2 · 0.17) |
| `reperes_v0321/` | 4 | 0.17 | image (4 · 0.17) |
| `bonus_placement_offre_v0299/` | 2 | 0.17 | image (2 · 0.17) |
| `passages_denses_v0321/` | 1 | 0.17 | image (1 · 0.17) |
| `protections_forteresse_v0295/` | 2 | 0.17 | image (2 · 0.17) |
| `maillon_v0294/` | 2 | 0.17 | image (1 · 0.17), autre (1 · <0,01) |
| `paliers_talents_v0294/` | 2 | 0.17 | image (2 · 0.17) |
| `apercu_amelioration_v0294/` | 3 | 0.17 | image (2 · 0.17), autre (1 · <0,01) |
| `bonus_sceau_offre_v0320/` | 2 | 0.17 | image (2 · 0.17) |
| `bouton_talents_v0321/` | 2 | 0.17 | image (2 · 0.17) |
| `miniature_gue_v0275/` | 2 | 0.17 | image (2 · 0.17) |
| `seuils_boutique_v0322/` | 2 | 0.17 | image (2 · 0.17) |
| `reperes_campagne_v0322/` | 2 | 0.17 | image (2 · 0.17) |
| `bonus_boutique_v0322/` | 2 | 0.17 | image (2 · 0.17) |
| `bonus_cibles_offre_v0299/` | 2 | 0.16 | image (2 · 0.16) |
| `carte_bonus_heroique_v0272/` | 3 | 0.16 | image (2 · 0.16), jeu (1 · <0,01) |
| `prevision_v0294/` | 1 | 0.16 | image (1 · 0.16) |
| `bonus_prix_v0298/` | 2 | 0.16 | image (2 · 0.16) |
| `xp_bilan_v0322/` | 2 | 0.16 | image (2 · 0.16) |
| `alarme_compact_v0274/` | 1 | 0.16 | image (1 · 0.16) |
| `bonus_or_offres_v0298/` | 2 | 0.16 | image (2 · 0.16) |
| `bonus_zones_offre_v0298/` | 2 | 0.16 | image (2 · 0.16) |
| `bonus_composition_offre_v0299/` | 2 | 0.15 | image (2 · 0.15) |
| `solde_boutique_v0322/` | 2 | 0.15 | image (2 · 0.15) |
| `fleche_entree_v0291/` | 2 | 0.15 | image (2 · 0.15) |
| `bonus_impact_v0298/` | 2 | 0.15 | image (2 · 0.15) |
| `bouquetin_v0263/` | 1 | 0.15 | image (1 · 0.15) |
| `cartouches_campagne_v0282/` | 1 | 0.15 | image (1 · 0.15) |
| `bonus_acquis_v0305/` | 2 | 0.14 | image (2 · 0.14) |
| `bilan_pv_v0294/` | 3 | 0.14 | image (2 · 0.14), autre (1 · <0,01) |
| `bonus_champions_offre_v0299/` | 2 | 0.14 | image (2 · 0.14) |
| `bonus_pacte_offre_v0298/` | 2 | 0.14 | image (2 · 0.14) |
| `capitaine_rendu/` | 1 | 0.14 | image (1 · 0.14) |
| `interets_v0295/` | 2 | 0.14 | GIF cité (1 · 0.12), image (1 · 0.02) |
| `bonus_execution_offre_v0299/` | 2 | 0.14 | image (2 · 0.14) |
| `option_campagne_v0294/` | 2 | 0.14 | image (1 · 0.14), autre (1 · <0,01) |
| `presence_defenseurs_v0296/` | 2 | 0.14 | image (2 · 0.14) |
| `bonus_rage_offre_v0299/` | 2 | 0.14 | image (2 · 0.14) |
| `boss_bilan_v0296/` | 2 | 0.13 | image (2 · 0.13) |
| `recrutement_v0294/` | 2 | 0.13 | image (1 · 0.13), autre (1 · <0,01) |
| `protections_acquises_v0296/` | 2 | 0.13 | image (2 · 0.13) |
| `bonus_forge_offre_v0298/` | 2 | 0.13 | image (2 · 0.13) |
| `etat_export_v0298/` | 2 | 0.13 | image (2 · 0.13) |
| `comparatif_boutique_v0294/` | 3 | 0.13 | image (2 · 0.12), autre (1 · <0,01) |
| `bonus_perce_offre_v0299/` | 2 | 0.12 | image (2 · 0.12) |
| `bonus_frenesie_offre_v0299/` | 2 | 0.12 | image (2 · 0.12) |
| `bonus_seuils_pv_v0299/` | 2 | 0.12 | image (2 · 0.12) |
| `focus_transition_heroique_v0296/` | 2 | 0.12 | image (2 · 0.12) |
| `degats_soin_v0295/` | 1 | 0.12 | image (1 · 0.12) |
| `statuts_cumules_v0329/` | 1 | 0.11 | image (1 · 0.11) |
| `arrivees_bilan_v0296/` | 2 | 0.11 | image (2 · 0.11) |
| `bilan_resultat_v0275/` | 2 | 0.11 | image (2 · 0.11) |
| `remous_contraste/` | 1 | 0.11 | image (1 · 0.11) |
| `passages_v0295/` | 1 | 0.11 | image (1 · 0.11) |
| `bandeaux_ensemble_v0275/` | 1 | 0.11 | image (1 · 0.11) |
| `double_choix_v0296/` | 2 | 0.11 | image (2 · 0.11) |
| `col_montagne/` | 5 | 0.11 | image (2 · 0.11), autre (3 · <0,01) |
| `bonus_ralentissement_offre_v0300/` | 2 | 0.11 | image (2 · 0.11) |
| `bonus_forteresse_v0296/` | 2 | 0.11 | GIF cité (1 · 0.09), image (1 · 0.02) |
| `etats_boutique_v0294/` | 3 | 0.11 | image (2 · 0.10), autre (1 · 0.01) |
| `focus_bonus_v0296/` | 2 | 0.11 | image (2 · 0.11) |
| `bonus_protections_offre_v0298/` | 2 | 0.10 | image (2 · 0.10) |
| `bonus_hiver_offre_v0300/` | 2 | 0.10 | image (2 · 0.10) |
| `versements_acquis_v0296/` | 2 | 0.10 | image (2 · 0.10) |
| `bonus_reparations_offre_v0298/` | 2 | 0.10 | image (2 · 0.10) |
| `bonus_souffle_offre_v0298/` | 2 | 0.10 | image (2 · 0.10) |
| `compteurs_mission_v0294/` | 3 | 0.10 | image (2 · 0.10), autre (1 · <0,01) |
| `relance_choix_v0296/` | 2 | 0.10 | image (2 · 0.10) |
| `sceau_32_v0322/` | 2 | 0.10 | image (2 · 0.10) |
| `statuts_cumules_v0320/` | 1 | 0.10 | image (1 · 0.10) |
| `bonus_pv_offres_v0298/` | 2 | 0.10 | image (2 · 0.10) |
| `libelles_v0288/` | 1 | 0.10 | image (1 · 0.10) |
| `frise_pertes_v0296/` | 2 | 0.10 | image (2 · 0.10) |
| `bonus_interets_offre_v0298/` | 2 | 0.10 | image (2 · 0.10) |
| `profondeur_vegetation_v0287/` | 2 | 0.10 | image (2 · 0.10) |
| `sceau_boss_v0320/` | 1 | 0.09 | image (1 · 0.09) |
| `bonus_moral_offre_v0299/` | 2 | 0.09 | image (2 · 0.09) |
| `pacte_sang_v0295/` | 2 | 0.09 | GIF cité (1 · 0.08), image (1 · 0.02) |
| `resultats_vagues_v0296/` | 2 | 0.09 | image (2 · 0.09) |
| `bonus_fiches_etat_v0298/` | 2 | 0.09 | image (2 · 0.09) |
| `profondeur_marques_sol_v0287/` | 2 | 0.09 | image (2 · 0.09) |
| `bilan_v0304/` | 2 | 0.08 | image (2 · 0.08) |
| `bonus_fiches_offres_v0298/` | 2 | 0.08 | image (2 · 0.08) |
| `offres_noms_v0320/` | 1 | 0.08 | image (1 · 0.08) |
| `portrait_ennemi_v0275/` | 1 | 0.07 | image (1 · 0.07) |
| `etat_dernier_souffle_v0295/` | 2 | 0.07 | image (2 · 0.07) |
| `profondeur_impacts_v0287/` | 1 | 0.06 | image (1 · 0.06) |
| `profondeur_chutes_v0287/` | 1 | 0.06 | image (1 · 0.06) |
| `profondeur_cendres_v0284/` | 1 | 0.06 | image (1 · 0.06) |
| `veterans_fiche_v0275/` | 1 | 0.06 | image (1 · 0.06) |
| `profondeur_amas_v0287/` | 1 | 0.05 | image (1 · 0.05) |
| `profondeur_tirs_v0287/` | 1 | 0.05 | image (1 · 0.05) |
| `laurier_heroique_v0270/` | 4 | 0.05 | image (2 · 0.04), jeu (2 · <0,01) |
| `orientation_defenseurs/` | 1 | 0.04 | image (1 · 0.04) |
| `v0112_regression_logs/` | 96 | 0.01 | double (94 · 0.01), journal (2 · <0,01) |
| `v0111_regression_logs/` | 95 | 0.01 | double (93 · 0.01), journal (2 · <0,01) |
| `v0110_regression_logs/` | 94 | 0.01 | double (92 · 0.01), journal (2 · <0,01) |
| `v0109_regression_logs/` | 93 | 0.01 | double (91 · 0.01), journal (2 · <0,01) |
| `v0108_regression_logs/` | 93 | 0.01 | journal (91 · 0.01), double (2 · <0,01) |
| `v0108_chapter_retry_logs/` | 2 | <0,01 | journal (2 · <0,01) |

## Vidéos, GIF sans mention détectée et fichiers de 5 Mio ou plus

Sous-ensemble du tableau précédent, chemins relatifs à design/essais/.

| Fichier | Nature | Mio |
|---|---|---:|
| `seigneur_lame_v0274/Seigneur_lame_en_combat.gif` | GIF cité | 7.70 |
| `sanglier_peau_continue/smooth_walk_far.json` | autre | 7.29 |
| `sanglier_peau_continue/smooth_walk.json` | autre | 7.29 |
| `crabe_marche_v0270/Crabe_marche_alliance.gif` | GIF cité | 6.79 |
| `crabe_marche_v0270/Crabe_marche_horde.gif` | GIF cité | 6.79 |
| `golem_marche_v0264/Golem_marche_alliance_x1.gif` | GIF cité | 6.27 |
| `golem_marche_v0264/Golem_marche_horde_x1.gif` | GIF cité | 6.25 |
| `tortue_inclinaison_v0244/Tortue_horde_angles.mp4` | vidéo | 5.87 |
| `seigneur_cri_raccord_v0272/cri_120.png` | jeu | 5.86 |
| `seigneur_lame_v0274/attack.png` | jeu | 5.58 |
| `seigneur_raccord_v0272/attack.png` | image | 5.57 |
| `tortue_inclinaison_v0244/Tortue_alliance_angles.mp4` | vidéo | 5.57 |
| `seigneur_120_v0270/attaque_120.png` | image | 5.54 |
| `seigneur_frappe_sol_v0270/attaque_120.png` | image | 5.47 |
| `seigneur_cri_v0270/cri_120.png` | image | 5.34 |
| `silhouettes_v0324/defender.horde.stalker/attack.png` | image | 5.20 |
| `infanterie_v0326/Guerrier_60.mp4` | vidéo | 4.73 |
| `infanterie_v0326/Guerrier_raccords.mp4` | vidéo | 4.68 |
| `infanterie_v0326/Guerrier_liaisons.mp4` | vidéo | 4.56 |
| `ours_patte_angle_v0244/Ours_horde_patte_et_angle.mp4` | vidéo | 4.51 |
| `ours_patte_angle_v0244/Ours_alliance_patte_et_angle.mp4` | vidéo | 4.51 |
| `infanterie_v0326/Guerrier_30.mp4` | vidéo | 4.34 |
| `gestes_combat/catapulte_gobeline/Catapulte_gobeline_sens_du_lancer.gif` | GIF à vérifier | 4.14 |
| `tortue_appuis_v0243/Tortue_horde_x1_appuis.mp4` | vidéo | 4.12 |
| `ours_appuis_v0244/Ours_alliance_x1_appuis.mp4` | vidéo | 4.02 |
| `ours_appuis_v0244/Ours_horde_x1_appuis.mp4` | vidéo | 4.02 |
| `infanterie_v0326/Guerrier_24.mp4` | vidéo | 3.93 |
| `tortue_appuis_v0243/Tortue_alliance_x1_appuis.mp4` | vidéo | 3.89 |
| `ours_raccords_v0244/Ours_horde_x1_raccords.mp4` | vidéo | 3.89 |
| `ours_raccords_v0244/Ours_alliance_x1_raccords.mp4` | vidéo | 3.89 |
| `animation_loup_corps/Loup_corps_essai.mp4` | vidéo | 3.73 |
| `orc_appuis/Marche_orc_x1_pause_x2.mp4` | vidéo | 3.03 |
| `tortue_ancienne_60_v0243/Tortue_alliance_x1_48_vs_60_120ips.mp4` | vidéo | 2.95 |
| `guerrier_iso/Marche30.mp4` | vidéo | 2.90 |
| `guerrier_iso/Marche.mp4` | vidéo | 2.74 |
| `infanterie_v0326/Guerrier_reference.mp4` | vidéo | 2.70 |
| `ours_appuis_v0244/Ours_alliance_x2_appuis.mp4` | vidéo | 2.59 |
| `ours_appuis_v0244/Ours_horde_x2_appuis.mp4` | vidéo | 2.59 |
| `tortue_appuis_v0243/Tortue_horde_x2_appuis.mp4` | vidéo | 2.55 |
| `ours_raccords_v0244/Ours_horde_x2_raccords.mp4` | vidéo | 2.48 |
| `ours_raccords_v0244/Ours_alliance_x2_raccords.mp4` | vidéo | 2.48 |
| `tortue_marche_48_v0243/Tortue_horde_x1_36_vs_48.mp4` | vidéo | 2.44 |
| `tortue_marche_48_v0243/Tortue_alliance_x1_36_vs_48.mp4` | vidéo | 2.43 |
| `tortue_appuis_v0243/Tortue_alliance_x2_appuis.mp4` | vidéo | 2.43 |
| `tortue_ancienne_60_v0243/Tortue_horde_x1_48_vs_60.mp4` | vidéo | 2.42 |
| `tortue_ancienne_60_v0243/Tortue_alliance_x1_48_vs_60.mp4` | vidéo | 2.41 |
| `infanterie_v0326/Guerrier_cadence.mp4` | vidéo | 2.36 |
| `animation_loup_appuis/Loup_appuis_essai.mp4` | vidéo | 2.34 |
| `gestes_combat/observateur/Observateur_en_jeu.gif` | GIF à vérifier | 2.13 |
| `pilote_animations/Guerrier_et_archer_au_Gue.mp4` | vidéo | 1.91 |
| `pilote_animations/Archer_sous_les_cendres.mp4` | vidéo | 1.61 |
| `tortue_marche_48_v0243/Tortue_horde_x2_36_vs_48.mp4` | vidéo | 1.54 |
| `tortue_marche_48_v0243/Tortue_alliance_x2_36_vs_48.mp4` | vidéo | 1.53 |
| `tortue_ancienne_60_v0243/Tortue_horde_x2_48_vs_60.mp4` | vidéo | 1.53 |
| `tortue_ancienne_60_v0243/Tortue_alliance_x2_48_vs_60.mp4` | vidéo | 1.53 |
| `seigneur_frappe_v0270/Seigneur_balaye_en_jeu.gif` | GIF à vérifier | 1.43 |
| `sanglier_peau_continue/sanglier_sur_le_gue_alliance.mp4` | vidéo | 1.41 |
| `sanglier_peau_continue/sanglier_sur_le_gue_horde.mp4` | vidéo | 1.40 |
| `ours_marche_v0244/Ours_alliance_x1.mp4` | vidéo | 1.33 |
| `gestes_combat/chaman_marais/Chaman_marais_14_poses_en_jeu.gif` | GIF à vérifier | 1.33 |
| `ours_marche_v0244/Ours_horde_x1.mp4` | vidéo | 1.33 |
| `gestes_combat/chaman_marais/Chaman_marais_en_jeu.gif` | GIF à vérifier | 1.31 |
| `paladin_frappe_v0270/Paladin_frappe_en_jeu.gif` | GIF à vérifier | 1.08 |
| `sanglier_virages/traversee_complete.mp4` | vidéo | 1.07 |
| `animation_loup_24_poses/Loup_24_poses_essai.mp4` | vidéo | 1.07 |
| `crabe_elimination_face_v0270/Crabe_face_horde.gif` | GIF à vérifier | 1.00 |
| `crabe_elimination_face_v0270/Crabe_face_alliance.gif` | GIF à vérifier | 0.99 |
| `guerrier_iso/Montee_comparaison.mp4` | vidéo | 0.93 |
| `ours_marche_v0244/Ours_alliance_x2.mp4` | vidéo | 0.87 |
| `ours_marche_v0244/Ours_horde_x2.mp4` | vidéo | 0.87 |
| `sanglier_peau_continue/sanglier_routes_essai.mp4` | vidéo | 0.44 |
| `captures/loup_pivot_comparatif.mp4` | vidéo | 0.43 |
| `loup_virages/comparatif_horde_impact.mp4` | vidéo | 0.38 |
| `loup_virages/comparatif_translation.mp4` | vidéo | 0.37 |
| `loup_virages/comparatif_trois_quarts.mp4` | vidéo | 0.34 |
| `gestes_combat/chef_guerre_veteran/Chef_guerre_veteran_60ips.mp4` | vidéo | 0.30 |
| `infanterie_v0326/Guerrier_liaisons_lent.mp4` | vidéo | 0.27 |
| `loup_virages/recul_diagonales.mp4` | vidéo | 0.27 |
| `captures/loup_diagonales_v0112.mp4` | vidéo | 0.26 |
| `v0109_loups_sans_cisaillement.mp4` | vidéo | 0.24 |
| `sanglier_virages/premier_virage.mp4` | vidéo | 0.24 |
| `sanglier_peau_continue/sanglier_allure_rapide_essai.mp4` | vidéo | 0.23 |
| `loup_virages/six_virages.mp4` | vidéo | 0.22 |
| `loup_virages/six_virages_animes.mp4` | vidéo | 0.22 |
| `v0108_loups_en_jeu.mp4` | vidéo | 0.22 |
| `sanglier_virages/cycle_trois_quarts_avant.mp4` | vidéo | 0.16 |
| `gueule_de_vase/Regeneration_x1_x2.mp4` | vidéo | 0.16 |
| `deux_forteresses/arrivees.mp4` | vidéo | 0.14 |
| `deux_forteresses/traversee.mp4` | vidéo | 0.14 |
| `archer_tir/tirs_repetes_x2.mp4` | vidéo | 0.12 |
| `avertissement_eruptions/Avertissement_x1_x2.mp4` | vidéo | 0.08 |
| `archer_tir/cycle_tir_complet.mp4` | vidéo | 0.02 |
| `archer_tir/cycle_tir_rearmement.mp4` | vidéo | 0.02 |
| `archer_tir/lacher_plateau.mp4` | vidéo | 0.02 |

## Annexe · Nettoyage local de dist/

Les 351 entrées de premier niveau sont incluses. Volumes en octets, hors fichiers de mesure. Chaque lettre indique une catégorie retirée. Les dossiers ont été traités fichier par fichier. Les trois dossiers sans reste ont disparu.

- E · captures de jeu 1280 × 800 des anciens contrôles. F · séquences numérotées de captures aux deux vitesses.
- G · contenu retrouvé dans Git, en tenant compte des fins de ligne. T · archives TAR dont tous les contenus ont été retrouvés dans Git.
- P · installations locales de bibliothèques. R · outil RIFE et téléchargement incomplet. C · caches et journaux de contrôle identifiés.
- Conservation intégrale des ateliers iso, iso_lab, iso_route30, isoenv et lecture324 pour le Guerrier et les études de fluidité. rencontres-v0294 conserve les mesures citées par test_menus_v299.gd. Ailleurs, les restes comprennent les images sans équivalent établi, les variantes, scripts, mesures et traces dont la reprise est incertaine. Les copies partielles du jeu ne sont plus exécutables telles quelles.

| Chemin sous dist/ | Retiré | Conservé | Catégories retirées |
|---|---:|---:|---|
| `boutique-guetteurs` | 983151254 | 15252567 | C E G T |
| `chef-guerre-v0237` | 766423686 | 30297472 | C F G P R |
| `tortue-marche-v0243` | 343682657 | 8741206 | C E G P |
| `capitaine-orc-v0208` | 219430656 | 45747550 | C E F G P |
| `golem-virage` | 199291641 | 1086998 | E G P |
| `crabe-entree` | 198857776 | 831984 | E G P |
| `slot-v0283` | 187556718 | 5130534 | C E G |
| `sentinelle-v0220` | 156794049 | 7483729 | C F G |
| `affix-suite-v0275` | 122200578 | 11204248 | C E G |
| `arbalete-lourde-v0226` | 79714520 | 30736086 | C F G |
| `tempete-v0182` | 77403024 | 90492 | E G |
| `desert-ch12` | 77401353 | 94267 | E |
| `lance-epieu-v0223` | 74283570 | 25297369 | C F G |
| `mines-ch14` | 67037657 | 81513 | E |
| `troll-v2` | 65416791 | 209868 | E G |
| `courants-v0274` | 57369504 | 967382 | C E G |
| `eclaireur-elfe` | 52670497 | 362165 | C E G |
| `ours-marche-v0244` | 52453793 | 7772372 | C E G |
| `eclaireur-gobelin` | 52328444 | 488306 | C E G |
| `fantassin` | 51750170 | 885407 | C E G |
| `eruption-cendres` | 51066974 | 80318 | E G |
| `chef-de-guerre` | 49434849 | 19324919 | C E |
| `marechal` | 48439549 | 18619193 | C E |
| `colosse` | 47687078 | 17223377 | C E |
| `brise-remparts` | 47280231 | 12150081 | C E |
| `garde-noir` | 46863761 | 11247705 | C E |
| `garde-royal` | 46100234 | 13445171 | C E |
| `coast-ch18` | 42009935 | 565926 | C E G |
| `troll-raccords` | 41796498 | 900791 | E G |
| `capitaine-marche` | 38532160 | 14479606 | C E |
| `troll-synchro` | 37167590 | 2321 | E G |
| `capitaine-mort-v0216` | 36676569 | 4937847 | C F G |
| `iles-ch16` | 35650232 | 857017 | E |
| `affixes-5-chapitres-v0244` | 34995730 | 1633096 | C E G |
| `lanceur-masse-v0233` | 34421834 | 46946012 | C F G |
| `cotes-necropole-refonte-v0238` | 34309840 | 727835 | C E G |
| `onglets-v0274` | 29836876 | 1471793 | C E G |
| `signaux-garnison-v0241` | 29828265 | 26958835 | C E G |
| `vase-marche` | 29742736 | 334539 | E |
| `bonus-forteresse-v0296` | 28367496 | 236248 | E |
| `observateur-v0233` | 28108035 | 587570 | F G |
| `pyromancien-v0219` | 24695336 | 3231420 | C F G |
| `armes-fines-v0279` | 24471724 | 2336356 | C E G |
| `troll-prise` | 23244471 | 1512594 | E G |
| `ancien-v0235` | 23235674 | 542884 | C F G |
| `crabe-marche` | 22265644 | 993510 | E G |
| `pretre-v0234` | 21311183 | 367593 | C F G |
| `chaman-marais-v0235` | 20251790 | 4121156 | C F G |
| `pistes-entrees-v0320` | 19861557 | 239829 | C E |
| `slot-v0282` | 19487170 | 879231 | C E G |
| `marchand-v0235` | 19243288 | 1064485 | C F G |
| `golem-marche-v0264` | 19108285 | 726535 | E G |
| `promotions-v0296` | 18714047 | 236622 | E |
| `balliste-royale-v0235` | 18380137 | 1966888 | C F G |
| `seigneur-120` | 18184479 | 1197774 | E G |
| `troll-lancer` | 17853151 | 44435 | E |
| `veteran-royal-v0235` | 17550348 | 1845801 | C F G |
| `piegeur-v0235` | 17494548 | 1127548 | C F G |
| `tortue-inclinaison-v0244` | 17111970 | 926455 | C E G |
| `pillard-gobelin-v0235` | 17075386 | 1784138 | C F G |
| `arbaletrier` | 16491263 | 83806 | E |
| `alchimiste-v0235` | 16445981 | 2406310 | C F G |
| `mage` | 16138225 | 45308 | E |
| `totem-v0235` | 16074067 | 525339 | C F G |
| `mage-givre-v0233` | 16048940 | 16735174 | F G |
| `baliste-guerre-v0236` | 16030988 | 775273 | C F G |
| `sarbacane-v0233` | 15629628 | 13414897 | F G |
| `poseur-mines-v0236` | 15604548 | 1610908 | C F G |
| `seigneur-frappe` | 15189003 | 2419292 | E G |
| `seigneur-fendre` | 14464011 | 2550221 | G |
| `portraits-familles-v0294` | 14322729 | 32778540 | E G |
| `marais-51-60` | 13894784 | 820203 | C E G |
| `gobelin-braises-v0236` | 13672007 | 1556717 | C F G |
| `paladin-frappe` | 13365357 | 3462037 | E G |
| `ardoises-21-30` | 13218356 | 2336261 | C E G |
| `paladin-lumiere` | 12586888 | 2053206 | G |
| `volcan-variantes` | 12568614 | 54243 | E |
| `gue-01-20-v0241` | 12297224 | 2064054 | C E G |
| `affixes-5-chapitres-v0247` | 11887077 | 945422 | C E G |
| `golem-appuis` | 11834961 | 798118 | E G |
| `seigneur-stable` | 11782966 | 5375036 | G |
| `seigneur-sol` | 11481887 | 2851028 | G |
| `pacte-sang-v0295` | 11471672 | 236432 | E |
| `vents-art` | 11231898 | 570067 | C E G |
| `seigneur-raccord` | 10994154 | 2673931 | C G |
| `seigneur-cri-raccord` | 10733513 | 1497610 | C E G |
| `reparations-v0295` | 10712511 | 235656 | E |
| `interets-v0295` | 10644380 | 236168 | E |
| `ibex-charge-v0264` | 10575983 | 622182 | E G |
| `inspection-v0279` | 10256959 | 608253 | C E G |
| `tempete-refonte-v0238` | 10231332 | 194288 | C E G |
| `aigles-refonte-v0238` | 10106295 | 199002 | C E G |
| `scorpion-course` | 10012983 | 2616322 | E G |
| `neutres-v0241` | 9900757 | 455990 | C E G |
| `iles-refonte-v0238` | 9864473 | 248609 | C E G |
| `eboulement-refonte-v0238` | 9675233 | 205501 | C E G |
| `effets-boutique-v0241` | 9596639 | 549361 | C E G |
| `necro-ch20` | 9516574 | 1057829 | E G |
| `taupe-marche` | 9098196 | 1320895 | E G |
| `coast-ch17` | 8943638 | 2542831 | E G |
| `mines-refonte-v0238` | 8939104 | 189801 | C E G |
| `desert-refonte-v0238` | 8785818 | 228916 | C E G |
| `silhouettes-v0279` | 8613067 | 338702 | C E G |
| `crabe-v0270` | 8491758 | 6378252 | C E G |
| `ibex-v0263` | 8401794 | 842200 | E G |
| `seigneur-lame-v0274` | 8307618 | 2238303 | C E G |
| `siege-v0279` | 8304551 | 337024 | C E G |
| `updraft-v0263` | 8280285 | 1023391 | C E G |
| `seigneur-cri` | 8253316 | 1844813 | G |
| `cumul-fin-vague-v0295` | 8173400 | 14242 | E |
| `citadelles-refonte-v0238` | 8080618 | 197936 | C E G |
| `eaux-v0178` | 8071080 | 67106 | E |
| `marais-46-50` | 8010059 | 324531 | C E G |
| `marais-41-45` | 7722829 | 320397 | C E G |
| `chevrons-v0321` | 7714467 | 239689 | C E |
| `taupe-souterrain` | 7699955 | 1638680 | E G |
| `forge-ardente-v0295` | 7688642 | 235845 | E |
| `braise-course` | 7613687 | 772154 | E G |
| `crabe-inspection-v0295` | 7459764 | 12691 | E |
| `signal-protections-v0295` | 7441230 | 235626 | E |
| `cumul-forteresse-v0295` | 7319685 | 1070799 | E |
| `controle-visuel-v0176` | 7261761 | 42268 | E |
| `scorpion-v0270` | 7255677 | 700593 | C E G |
| `golem-eclatement` | 7248833 | 1032286 | C E G |
| `taupe-v0270` | 7174643 | 724590 | C E G |
| `necro-ch19` | 7000216 | 2117937 | E |
| `citadelles` | 6951339 | 119671 | E G |
| `iles-ch15` | 6922022 | 2205056 | E |
| `portraits-defenseurs-v0294` | 6566780 | 5807870 | C E G |
| `capacites-biomes-v0295` | 6527352 | 11711 | E |
| `pv-entiers-v0295` | 6359691 | 16863 | E |
| `seigneur-sprites` | 6340251 | 6959582 | E G |
| `releve-appuis-v0241` | 6305152 | 2114060 | C E G |
| `survol-prevision-v0295` | 5970162 | 9803 | E |
| `recrutement-v0294` | 5938267 | 22213 | E |
| `mines-ch13` | 5932817 | 100383 | E |
| `apercu-recrutement-v0294` | 5802636 | 58244 | E |
| `dernier-souffle-v0295` | 5794403 | 235427 | E |
| `degats-forteresses` | 5711251 | 1657262 | C E G |
| `fiche-defenseur-v0294` | 5680929 | 22138 | E |
| `scorpion-inspection-v0295` | 5657505 | 13000 | E |
| `passages-denses-v0321` | 5626668 | 240962 | C E |
| `pretre-v0235` | 5425150 | 30416783 | C G |
| `releve-fiche-v0295` | 5382676 | 12887 | E |
| `etat-export-v0298` | 5067156 | 401815 | E |
| `bonus-boutique-322` | 4996977 | 237190 | C E |
| `courants-v0273` | 4965966 | 1204536 | C E G |
| `capitaine-rendu` | 4742663 | 92997 | E |
| `protections-acquises-v0296` | 4636398 | 238330 | E |
| `releve-dessinee-v0243` | 4629923 | 5169843 | C G |
| `reperes-campagne` | 4574608 | 237374 | C E |
| `capacites-prevision-v0295` | 4444934 | 118491 | E |
| `taupe-inspection-v0295` | 4344901 | 12694 | E |
| `statuts-cumules-v0320` | 4328963 | 240240 | C E |
| `bouton-talents-v0321` | 4323127 | 237549 | C E |
| `bonus-heroique` | 4276854 | 12774575 | C E G |
| `double-choix-v0296` | 4241553 | 236562 | E |
| `synergies-portraits-v0295` | 4238243 | 8513 | E |
| `compteurs-mission-v0294` | 4237511 | 13290 | E |
| `desert-ch11` | 4231970 | 11383 | E |
| `scorpion-elimination` | 4170281 | 523641 | E G |
| `pv-ennemis-v0294` | 4142194 | 14080 | E |
| `remous` | 4116339 | 3747739 | E G |
| `portraits-extension-v0294` | 4108796 | 5236354 | E G |
| `champion-icons-v0263` | 4055891 | 194455 | E G |
| `protections-forteresse-v0295` | 4019130 | 123915 | E |
| `rappels-heroiques-v0294` | 3959528 | 9321 | E |
| `cor-icones-v0321` | 3940746 | 236868 | C E |
| `paladin-v0270` | 3824069 | 9434 | E G |
| `seigneur-v0270` | 3776088 | 8549 | E G |
| `recompenses-campagne-v0294` | 3774115 | 9330 | E |
| `affixes-entete-v0295` | 3733822 | 8495 | E |
| `touches-degagement-v0294` | 3706986 | 82598 | E G |
| `seigneur-repos` | 3669822 | 436106 | G |
| `crabe-face` | 3607460 | 716173 | E G |
| `chronologie-prevision-v0295` | 3605830 | 8423 | E |
| `xp-bilan-v0322` | 3592405 | 348113 | C E |
| `bouclier-fiche-v0295` | 3562455 | 10501 | E |
| `bouquetin-inspection-v0295` | 3550134 | 13799 | E |
| `arrivees-bilan-v0296` | 3509630 | 237288 | E |
| `degats-soin-v0295` | 3466619 | 236374 | E |
| `alarm-v0248` | 3401282 | 741818 | E G |
| `bonus-zones-offre-v0298` | 3376415 | 6854 | E |
| `miasma-v0248` | 3330780 | 383086 | E G |
| `boutique-etats-v0294` | 3311450 | 16166 | E |
| `bonus-composition-offre-v0299` | 3301954 | 5945 | E |
| `paladin-aura` | 3164247 | 178310 | C E |
| `paladin-repos` | 3147841 | 467918 | G |
| `crabe-elimination` | 3121647 | 519918 | E G |
| `laurier-heroique` | 3082329 | 8811 | C E |
| `entete-talents-v0294` | 3038001 | 10008 | E |
| `synergies-v0294` | 2970396 | 1023021 | E |
| `gueule-soins-v0295` | 2932260 | 8930 | E |
| `golem-inspection-v0295` | 2928420 | 13306 | E |
| `apercu-amelioration-v0294` | 2910364 | 96942 | E |
| `effets-temporaires-v0295` | 2909368 | 9106 | E |
| `sceau-boss-v0320` | 2813591 | 237692 | C E |
| `focus-bonus-v0296` | 2788150 | 236197 | E |
| `flood-v0247` | 2771767 | 204758 | E G |
| `crabe-elimination-v0272` | 2740304 | 530305 | E |
| `passages-v0295` | 2732307 | 236364 | E |
| `touches-v0294` | 2710320 | 565933 | C E |
| `relance-choix-v0296` | 2629256 | 235909 | E |
| `option-campagne-v0294` | 2595461 | 15122 | E |
| `encart-heroique-v0294` | 2573053 | 11924 | E |
| `bonus-acquis-v0294` | 2563781 | 13741 | E |
| `gardienne-fiche-v0295` | 2502380 | 9922 | E |
| `taupe-elimination` | 2496255 | 420002 | E G |
| `souldrain-v0247` | 2457682 | 357060 | E G |
| `chapitres-biomes-v0294` | 2394337 | 14257 | E |
| `sceau-32` | 2391242 | 239060 | C E |
| `boss-bilan-v0296` | 2349145 | 236614 | E |
| `traits-inspection-v0295` | 2341800 | 8802 | E |
| `resultat-plateau-v0295` | 2278892 | 8294 | E |
| `offres-noms-v0320` | 2272549 | 238252 | C E |
| `bilan-essentiel-v0294` | 2171726 | 21337 | E |
| `bonus-cibles-offre-v0299` | 2165865 | 4955 | E |
| `etat-dernier-souffle-v0295` | 2087478 | 236049 | E |
| `bonus-niveaux-offre-v0298` | 2004046 | 6145 | E |
| `maillon-192-v0296` | 1992089 | 237157 | E |
| `renfort-comparatif-322` | 1980580 | 268844 | C E |
| `bilan-pv-v0294` | 1850629 | 14050 | E |
| `pause-vague-v0295` | 1845190 | 157118 | E |
| `bonus-prix-v0298` | 1817904 | 5207 | E |
| `bonus-fiches-etat-v0298` | 1817388 | 240575 | E |
| `encart-heroique` | 1754505 | 55347 | C E |
| `prochain-rang-v0294` | 1753053 | 8996 | E G |
| `braise-extinction` | 1734532 | 297932 | E G |
| `bonus-placement-offre-v0299` | 1706808 | 6834 | E |
| `bonus-interets-offre-v0298` | 1701765 | 3894 | E |
| `bandeau-boss-v0295` | 1677358 | 7704 | E |
| `icones-talents-v0294` | 1662443 | 17940 | E |
| `frise-pertes-v0296` | 1648414 | 238276 | E |
| `bonus-or-offres-v0298` | 1638575 | 6561 | E |
| `bonus-etats-v0298` | 1572817 | 238961 | E |
| `bonus-rage-offre-v0299` | 1571983 | 4658 | E |
| `decompte-vague-v0295` | 1532091 | 8835 | E |
| `versements-acquis-v0296` | 1517096 | 235004 | E |
| `bonus-detail-heroique-v0294` | 1483186 | 7393 | E |
| `bonus-frenesie-offre-v0299` | 1482511 | 4164 | E |
| `reset-talents-v0294` | 1439921 | 9921 | E |
| `rockfall-transitions-v0247` | 1430842 | 467086 | E G |
| `progression-faction-v0294` | 1423287 | 10579 | E |
| `ibex-death-v0264` | 1387029 | 272537 | E G |
| `bilan-defenseurs-v0294` | 1377738 | 27432 | E |
| `onglets-difficulte` | 1321459 | 16932 | C E |
| `bonus-reparations-offre-v0298` | 1301130 | 4251 | E |
| `focus-transition-heroique-v0296` | 1273205 | 235746 | E |
| `offres-bonus-v0294` | 1254219 | 11345 | E |
| `bonus-impact-v0298` | 1230488 | 4474 | E |
| `bonus-sceau-offre-v0300` | 1227460 | 312392 | E |
| `bonus-pacte-offre-v0298` | 1212743 | 4162 | E |
| `golem-braises-v0272` | 1195857 | 217700 | E |
| `resultats-vagues-v0296` | 1194772 | 236613 | E |
| `prerequis-talents-v0295` | 1169863 | 8638 | E |
| `bonus-fiches-offres-v0298` | 1156555 | 2679 | E |
| `magma-v0264` | 1155615 | 64448 | E G |
| `fiche-heroique` | 1117198 | 10327 | C E |
| `comparatif-boutique-v0294` | 1110050 | 23112 | E |
| `presence-defenseurs-v0296` | 1066868 | 237578 | E |
| `bonus-champions-offre-v0299` | 1057172 | 5454 | E |
| `bonus-protections-offre-v0298` | 1054852 | 5267 | E |
| `bonus-pv-offres-v0298` | 1053766 | 4441 | E |
| `gainhero-comparatif-324` | 1026867 | 60561 | C |
| `cadence-comparatif-323` | 1019144 | 271373 | C |
| `delai-comparatif-324` | 1003388 | 51671 | C |
| `roles-comparatif-324` | 1002092 | 53204 | C |
| `trajet-boutique-322` | 1000804 | 473183 | C |
| `familles-comparatif-324` | 1000033 | 54025 | C |
| `achatduo-comparatif-324` | 999490 | 55984 | C |
| `veterans-comparatif-324` | 999362 | 50919 | C |
| `navigation-comparatif-322` | 998392 | 266200 | C |
| `bonusduo-comparatif-324` | 997776 | 57784 | C |
| `voisins-comparatif-324` | 996950 | 112081 | C |
| `trajet-comparatif-323` | 996538 | 61837 | C |
| `duree-comparatif-323` | 996520 | 42734 | C |
| `cibles-comparatif-323` | 996454 | 39527 | C |
| `degats-comparatif-323` | 996434 | 38265 | C |
| `portee-comparatif-323` | 996358 | 428754 | C |
| `route-comparatif-324` | 995899 | 49715 | C |
| `profils-comparatif-324` | 995891 | 49040 | C |
| `stats-boutique-322` | 995684 | 238101 | C |
| `choixfixe-comparatif-324` | 995071 | 56726 | C |
| `blessure-comparatif-324` | 994641 | 48642 | C |
| `aura-comparatif-324` | 994632 | 47495 | C |
| `butin-comparatif-324` | 994516 | 46562 | C |
| `marque-comparatif-324` | 994507 | 45442 | C |
| `voisins-comparatif-323` | 994481 | 42119 | C |
| `rayon-comparatif-323` | 994467 | 41365 | C |
| `blessure-boutique-322` | 994457 | 321652 | C |
| `prix-comparatif-323` | 994433 | 37273 | C |
| `profils-boutique-322` | 993962 | 473249 | C |
| `etat-comparatif-322` | 993565 | 264778 | C |
| `veterans-boutique-322` | 993554 | 339794 | C |
| `avantboost-comparatif-324` | 993543 | 56245 | C |
| `carteslots-comparatif-324` | 993478 | 473476 | C |
| `repere-choix-322` | 993316 | 246129 | C |
| `apresboost-comparatif-324` | 992995 | 55717 | C |
| `aura-boutique-322` | 992925 | 318730 | C |
| `duree-boutique-322` | 992858 | 241191 | C |
| `pages-boutique-322` | 992818 | 237436 | C |
| `solde-boutique-322` | 992818 | 237656 | C |
| `choix-boutique-322` | 992787 | 237126 | C |
| `butin-boutique-322` | 992685 | 316577 | C |
| `marque-boutique-322` | 992676 | 316211 | C |
| `ralenti-boutique-322` | 992667 | 242755 | C |
| `explosion-boutique-322` | 992650 | 239217 | C |
| `ecarts-boutique-322` | 992639 | 237530 | C |
| `seuilhero-comparatif-324` | 992638 | 3107 | C |
| `seuils-boutique-322` | 992637 | 237399 | C |
| `bonus-forge-offre-v0298` | 958291 | 5597 | E |
| `paliers-talents-v0294` | 938390 | 9133 | E |
| `bonus-souffle-offre-v0298` | 917343 | 4607 | E |
| `bonus-moral-offre-v0299` | 910408 | 3704 | E |
| `bonus-seuils-pv-v0299` | 596350 | 4324 | E |
| `bonus-perce-offre-v0299` | 575901 | 4781 | E |
| `choix-faction-v0294` | 552216 | 7486 | E |
| `bonus-ralentissement-offre-v0300` | 479449 | 5221 | E |
| `bonus-hiver-offre-v0300` | 445525 | 4595 | E |
| `bonus-execution-offre-v0299` | 283590 | 4638 | E |
| `imports-locaux-v0297` | 50920 | 0 | G |
| `crabe-vol` | 29756 | 1754038 | C |
| `imports-locaux-v0300-20261205-223230823` | 15328 | 0 | G |
| `imports-locaux-v0320-20261210-195923981` | 1888 | 0 | G |
| `blocked_rock_preview.jpg` | 0 | 6018 | — |
| `controle_lot_5a.png` | 0 | 73320 | — |
| `controle_lot_5b.png` | 0 | 54344 | — |
| `controle_lot_5c.png` | 0 | 81563 | — |
| `eaux-passage` | 0 | 6292 | — |
| `essai_icones_5a.py` | 0 | 7154 | — |
| `icones_style_controle.png` | 0 | 27212 | — |
| `iso` | 0 | 12325618 | — |
| `iso_lab` | 0 | 14773547 | — |
| `iso_route30` | 0 | 1724551 | — |
| `isoenv` | 0 | 219559293 | — |
| `lecture324` | 0 | 669313794 | — |
| `lot_5b_fichiers.txt` | 0 | 1145 | — |
| `lot_5c_fichiers.txt` | 0 | 2381 | — |
| `maquette_lot_5a.py` | 0 | 4969 | — |
| `maquette_lot_5b.py` | 0 | 5116 | — |
| `maquette_lot_5c.py` | 0 | 6189 | — |
| `passation_lot_5a.py` | 0 | 3141 | — |
| `passation_lot_5b.py` | 0 | 4857 | — |
| `passation_lot_5c.py` | 0 | 5713 | — |
| `portraits-v0294` | 0 | 3828492 | — |
| `production_icones_5a.py` | 0 | 4529 | — |
| `production_icones_5b.py` | 0 | 9361 | — |
| `production_icones_5c.py` | 0 | 11787 | — |
| `rencontres-v0294` | 0 | 1837962 | — |
| `verification_icones_5a.py` | 0 | 4662 | — |
| `warning_rock_preview.jpg` | 0 | 4700 | — |
