# Passation entre agents

Mettre ce fichier Ã  jour Ã  chaque fin de mission ou changement d'agent (voir `AGENTS.md`, section Â« Passation Â»). Garder seulement l'Ã©tat courant ; l'historique est dans Git et `design/`. Les tÃ¢ches artistiques pour Codex sont dans `TODO_VISUELS.md`.

## Ã‰tat au 21 dÃ©cembre 2026 â€” Claude Code (v0.333 publiÃ©e, aucun lot en cours)

**v0.333** : marche du Guerrier orc en 3D rendue en sprites (quatre vues, 48 poses), demandÃ©e par le porteur le 21 dÃ©cembre. Fiche `design/Decision_animation_3D_2026-12-21.md`, GDD 1.75 (MAJ-191, O-033). ContrÃ´les : rÃ©gression 215/215 (2 199 202 contrÃ´les, 17 tests Python), paquet vÃ©rifiÃ© (1 240 contrÃ´les de sources), rÃ©gression visuelle 251 captures sans Ã©cart aprÃ¨s renouvellement de 29 rÃ©fÃ©rences, 17 captures du paquet changÃ©es, toutes au Guerrier. Vitesse Ã—2 non contrÃ´lÃ©e en jeu.

**Animation 3D, suite** : le style est Ã  juger en jeu par le porteur (couleurs plus vives, silhouette plus fine, hache moins lisible que dans l'ancienne marche). Retouches de Codex Ã  essayer : filet sombre sous le bandana et Ã  la mÃ¢choire, reflet sur le tranchant, hache Ã©cartÃ©e. Ordre des unitÃ©s suivantes Ã  dÃ©cider (O-033). Les scripts et le modÃ¨le sont hors dÃ©pÃ´t, dans `C:/Projet/.tools/essai3d/`. L'abonnement Tripo du porteur expire le 21 janvier 2027.

**Organisation du travail** (plan approuvÃ© par le porteur le 19 dÃ©cembre 2026, aucun changement de jeu) : `AGENTS.md` allÃ©gÃ©, procÃ©dures dans `.claude/skills/`, garde des commandes et contrÃ´le de fin de tour dans `.claude/hooks/`, `quick_check.py` et `audit_maquettes.py`. Mes anciennes sections sont dans [design/archives/PASSATION_Claude_2026-11_2026-12.md](design/archives/PASSATION_Claude_2026-11_2026-12.md).

**Reste Ã  brancher ou Ã  dÃ©cider**
- DÃ©parts synchronisÃ©s du Grenadier et du Traqueur (14 dÃ©cembre).

**Questions ouvertes pour le porteur**, Ã  confirmer en jeu
- Ã‰ruptions : 4 s toutes les 12 s, 3 s d'avertissement.
- Courbe du chapitre 7 : le Pont d'Obsidienne (66) Ã©tait la carte la plus dure des deux factions, d'autres presque toujours gagnÃ©es. Mesure de novembre, Ã  refaire avant de dÃ©cider.
- Arbres du mage et du chaman : ils supposent d'acheter cette unitÃ© (100 or) Ã  l'ouverture.
- Talents des deux factions aux chapitres 4 Ã  7 ; chapitres 1 Ã  3 non remesurÃ©s avec les talents abaissÃ©s de l'Alliance.

**PiÃ¨ges techniques encore valables**
- Les rapports se rejouent avec les rÃ¨gles de talents de leur version (`Replay.talent_rules_for`).
- Emplacements des cartes 52 Ã  80 choisis par simulation avec les talents rÃ©els : refaire la simulation si une carte change.
- Tout nouveau type d'ennemi doit Ãªtre couvert par les tableaux indexÃ©s de `valley_view.gd` (`_enemy_scale`, `enemy_color`).
- Une nouvelle planche d'unitÃ© s'importe avec `mipmaps/generate=true` dans son `.import` ; Godot Ã©crit `false` par dÃ©faut (dÃ©tectÃ© par `test_visuals_v331.gd`).
- AprÃ¨s une fusion d'images, rÃ©importer avec Godot `--headless --path prototype --import`.

## Ã‰tat au 21 dÃ©cembre 2026 â€” Codex

v0.333, branche art/codex. Fusion de `origin/main` dans `052acb68`. Marche 3D du Guerrier orc publiée par Claude Code. Avis sur les quatre planches et cibles de teintes dans [la boîte Codex](ECHANGES_CODEX_VERS_CLAUDE.md), commit documentaire. Nuancier local avec les vues de référence dans `Downloads/Guide_marche_guerrier/modele3d`. Aucun changement de jeu. Import Godot 4.7.2 réussi, 92 dossiers sans problème, 270 contrôles de bibliothèque et 1 278 contrôles de marche réussis.

Suite proposée à Claude Code — essayer le tissu et le cuir plus sombres et renforcer les ombres de peau. Codex comparera le rendu à taille de jeu et au zoom ×2. Ordre des prochaines références 3D à décider. Conserver les sources de marche24 et les [ateliers iso](design/essais/guerrier_iso/README.md).

### Historique des lots antÃ©rieurs Ã  la dÃ©cision 3D

Les anciennes consignes de production dâ€™animations ci-dessous sont remplacÃ©es par la dÃ©cision du 21 dÃ©cembre.

**17 dÃ©cembre.** Guerrier orc â€” les huit virages testÃ©s en atelier avec quatre vues intermÃ©diaires. Les appuis ont Ã©tÃ© contrÃ´lÃ©s sur 32 dÃ©calages de dÃ©part. Le buste du circuit est encore fixe. [Circuit animÃ©](design/Visuels_Guerrier_virages_v0326.md)

**17 dÃ©cembre.** Guerrier orc â€” essai animÃ© des appuis sur les quatre diagonales. Semelles redessinÃ©es et dÃ©filement du sol corrigÃ©. Essai de virages sÃ©parÃ©. [Boucle](design/Visuels_Guerrier_appuis_v0326.md)

**17 dÃ©cembre â€” Guerrier orc â€” quatre orientations fixes.** Ã‰tude de enemy.horde.warrior en atelier Ã  34 px et Ã—3. Conserver la marche actuelle en attendant les cycles par direction. [ContrÃ´le](design/Visuels_Infanterie_guerrier_angles_v0326.md)

**17 dÃ©cembre â€” Chef de guerre orc â€” quatre orientations fixes.** Ã‰tude de enemy.horde.warchief en atelier Ã  58 px et Ã—2. Conserver la marche actuelle en attendant les cycles par direction. [ContrÃ´le](design/Visuels_Chefs_chef-de-guerre_angles_v0326.md)

**17 dÃ©cembre â€” MarÃ©chal de lâ€™Alliance â€” quatre orientations fixes.** Descente Ã  gauche du MarÃ©chal corrigÃ©e et contrÃ´lÃ©e en atelier Ã  58 px et Ã—2 (enemy.alliance.marshal). Conserver la marche actuelle en attendant les cycles par direction. [ContrÃ´le](design/Visuels_Chefs_marechal_angles_v0326.md)

**17 dÃ©cembre â€” Brise-remparts nain â€” quatre orientations fixes.** Ã‰tude de enemy.alliance.siegebreaker en atelier Ã  51 px et Ã—2,5. Conserver la marche actuelle en attendant les cycles par direction. [ContrÃ´le](design/Visuels_Siege_brise-remparts_angles_v0326.md)

**17 dÃ©cembre â€” Colosse troll â€” quatre orientations fixes.** Ã‰tude de enemy.horde.colossus en atelier Ã  51 px et Ã—2,5. Conserver la marche actuelle en attendant les cycles par direction. [ContrÃ´le](design/Visuels_Siege_colosse_angles_v0326.md)

**17 dÃ©cembre â€” Ã‰claireur gobelin â€” quatre orientations fixes.** Ã‰tude de enemy.horde.scout en atelier Ã  34 px et Ã—3. Conserver la course actuelle en attendant les cycles par direction. [ContrÃ´le](design/Visuels_Eclaireur_gobelin_angles_v0326.md)

**17 dÃ©cembre â€” Ã‰claireur elfe â€” quatre orientations fixes.** Ã‰tude de enemy.alliance.scout en atelier Ã  34 px et Ã—3. Conserver la course actuelle en attendant les cycles par direction. [ContrÃ´le](design/Visuels_Eclaireur_elfe_angles_v0326.md)

**16 dÃ©cembre â€” Fantassin humain â€” quatre orientations fixes.** Ã‰tude du profil 1 de lâ€™Alliance. Ã‰pÃ©e en main droite dans les quatre vues, poing gauche libre. Conserver la marche en jeu en attendant les cycles directionnels. [ContrÃ´le](design/Visuels_Fantassin_humain_angles_v0325.md)

**16 dÃ©cembre â€” Capitaine humain â€” quatre orientations fixes.** Ã‰tude du profil 10 de lâ€™Alliance. La main gauche reste cÃ´tÃ© lame dans les quatre directions. Aucun changement en jeu, attendre les cycles de marche avant intÃ©gration. [ContrÃ´le](design/Visuels_Capitaine_humain_angles_v0325.md)

**16 dÃ©cembre â€” Garde noir â€” quatre orientations fixes.** Profil 6 de la Horde. La seconde Ã©tude corrige les deux descentes qui regardaient du mÃªme cÃ´tÃ©. Les quatre vues conservent le bouclier au bras gauche. Ne pas intÃ©grer ces poses fixes Ã  la place du cycle actuel. [ContrÃ´le](design/Visuels_Garde_noir_angles_v0325.md)

**16 dÃ©cembre â€” Garde royal â€” quatre orientations fixes.** Ã‰tude graphique du profil 6 de lâ€™Alliance. Le bouclier reste au bras gauche et la main droite reste du cÃ´tÃ© de lâ€™Ã©pÃ©e. Les dessins attendent la mise en marche. Ne pas remplacer les planches en jeu Ã  ce stade. [ContrÃ´le](design/Visuels_Garde_royal_angles_v0325.md)

**16 dÃ©cembre â€” Garnison des missions 91 Ã  100 â€” vÃ©rification aprÃ¨s filtrage.** Le signal commun des deux capitaines est dÃ©jÃ  branchÃ©. Sur la mission 94, le rendu rejoint exactement le tÃ©moin sans Ã©limination Ã  260 ms dans les quatre cas. La marche du Capitaine humain dÃ©pend encore du miroir horizontal. [ContrÃ´le](design/Visuels_Garnison_controle_v0325.md)

**16 dÃ©cembre â€” Filtrage de Gueule-de-Vase, de lâ€™Aigle et du Revenant.** Les dix planches des profils 9, 11 et 12 ont Ã©tÃ© rÃ©importÃ©es avec mipmaps. Les seize poses de relÃ¨ve conservent leur enchaÃ®nement. Le Loup et le Sanglier restent intacts. [Comparaison](design/Visuels_Marche_neutres_v0325.md)

**16 dÃ©cembre â€” Filtrage des douze attaquants de faction.** Les 38 textures des attaquants de faction utilisent les mipmaps. Le contour des deux gardes est plus rÃ©gulier. La latÃ©ralitÃ© des onze marches en miroir reste Ã  corriger sÃ©parÃ©ment. [Comparaison](design/Visuels_Marche_factions_v0325.md)

**16 dÃ©cembre â€” Inspection au confluent.** Mission 70, trois routes. MÃªme compactes, les pastilles se recouvrent au confluent. Essai de mise en Ã©vidence locale pendant le survol, sans changer lâ€™ordre de profondeur. [Comparaison](design/Visuels_Etats_groupes_v0325.md#inspection-au-confluent)

**16 dÃ©cembre â€” Ã‰tats des renforts dans une vague dense.** Sur le pont, la volatilitÃ© disparaÃ®t derriÃ¨re le groupe voisin. Proposition pour Claude dans le mode compact de ValleyView â€” rapprocher les trois pictogrammes de leur barre de vie et conserver le dessin des cibles isolÃ©es. Maquette sans changement du jeu. [ContrÃ´le](design/Visuels_Etats_groupes_v0325.md)

**16 dÃ©cembre â€” Filtrage de lâ€™Archer elfe, du Mage humain et du Lanceur de haches troll.** Les cinq planches des types 0, 2 et 3 emploient dÃ©sormais les mipmaps. Le Mage et le Troll gardent leur illustration de repos, dont la nettetÃ© se rapproche de celle des attaques aprÃ¨s correction. [Comparaison](design/Visuels_Filtrage_initiaux_v0325.md)

**16 dÃ©cembre â€” Filtrage des douze renforts restants de la boutique.** Les 57 planches des types 14, 16, 18, 20, 24, 25, 26, 28, 29, 31, 39 et 44 utilisent les mipmaps. Les PNG et les timings sont inchangÃ©s. [Comparaison](design/Visuels_Filtrage_renforts_v0325.md)

**16 dÃ©cembre â€” Filtrage du Tireur dâ€™Ã©lite elfe et de lâ€™ArquebusiÃ¨re naine.** Les dix textures des types 11 et 12 utilisent dÃ©sormais les mipmaps, y compris les six angles du Tireur. RÃ©importer les ressources avant export. Aucun changement de pose, de taille ou de synchronisation. [Comparaison](design/Visuels_Tireurs_v0325.md)

**16 dÃ©cembre â€” Cadrage boutique.** Les types 10 Ã  45 disposent de leur illustration, de leur attaque et dâ€™un dÃ©lai de dÃ©part en v0.325. Sur 2422 poses, le bord le plus opaque atteint seulement 4 sur 255. Aucun recadrage nÃ©cessaire. [Marges](design/Visuels_Cadrage_boutique_v0325.md)

**16 dÃ©cembre â€” Citadelles â€” contrÃ´le des missions 81 Ã  100.** Les vingt cartes affichent le dÃ©cor de la faction adverse, Pont-levis compris. La forteresse reste aux couleurs du joueur. Aucun branchement supplÃ©mentaire pour ces dÃ©cors. [ContrÃ´le](design/Visuels_Citadelles_v0325.md)

**16 dÃ©cembre â€” Terres volcaniques â€” relief des missions 67 et 75.** Les vingt cartes volcaniques sont habillÃ©es. Deux placements de groupes sont prÃªts Ã  intÃ©grer dans decor.json. La 67 prÃ©sente deux amas de basalte et la 75 regroupe ses fumerolles autour du premier coude. [ContrÃ´le](design/Visuels_Volcan_v0325.md)

**17 dÃ©cembre â€” Boutique v0.326.** Rayon et rebonds, dÃ©gÃ¢ts secondaires et dÃ©tail des dÃ©gÃ¢ts sur la durÃ©e classÃ©s aprÃ¨s intÃ©gration. Comparatif vÃ©rifiÃ© sous Godot 4.7.2, 16 420 contrÃ´les sans Ã©chec. Ã€ la fermeture du test, 14 CanvasItem et 30 instances restent signalÃ©s. Trajet de la cible et aperÃ§u hÃ©roÃ¯que restent ouverts.

**14 dÃ©cembre â€” Virages des deux gardes face au Capitaine orc.** Le bouclier des deux gardes change de main au virage des colonnes 1 et 3. Le Capitaine orc conserve sa latÃ©ralitÃ©. La bascule de vue reste instantanÃ©e pour les trois. Ne pas ajouter de miroir pour adoucir la transition. [Planche](design/Visuels_Virages_gardes_v0324.md)

**14 dÃ©cembre â€” Les treize attaquants neutres sur les quatre diagonales.** Le Crabe pilleur prÃ©sente sa grosse pince et son dos selon la diagonale. Le Golem montre son dos dans les deux montÃ©es. Le Sanglier reste tournÃ© vers le bas mÃªme en montÃ©e. Conserver son Ã©tude Ã  part et la marche approuvÃ©e du Loup intacte. [Planche](design/Visuels_Angles_neutres_v0324.md)

**14 dÃ©cembre â€” Les douze attaquants des factions sur les quatre diagonales.** Seul le Capitaine orc dispose des quatre marches indÃ©pendantes parmi les douze attaquants de faction. Les onze autres utilisent encore le miroir horizontal. PrioritÃ© graphique aux deux gardes, dont le bouclier change de cÃ´tÃ©, puis au Capitaine humain. Le moteur reconnaÃ®t dÃ©jÃ  les quatre variantes. [Planche](design/Visuels_Angles_factions_v0324.md)

**14 dÃ©cembre â€” HÃ©ros et repÃ¨re du cri de guerre au GuÃ©.** Les deux hÃ©ros utilisent dÃ©jÃ  les visuels dÃ©diÃ©s en v0.324. Le cri marque le voisin bÃ©nÃ©ficiaire. La demande artistique initiale est cochÃ©e. Ã€ E1, la premiÃ¨re frappe peut prendre la prioritÃ© sur la pose du cri, dont les ondes restent visibles. [Planche](design/Visuels_Heros_Gue_v0324.md)

**14 dÃ©cembre â€” Synchronisation simulÃ©e des deux lanceurs de la Horde.** Les lÃ¢chers du Traqueur Ã  0,27 s et du Grenadier Ã  0,30 s coÃ¯ncident avec la premiÃ¨re main ouverte dans lâ€™atelier. Lâ€™intÃ©gration des deux planches et des repÃ¨res reste Ã  faire par Claude. Le lancer du Traqueur sur cible presque verticale conserve un bras horizontal. [Planche](design/Visuels_Horde_Gue_v0324.md)

**14 dÃ©cembre â€” Geste du Grenadier gobelin.** Type 9, defender.horde.grenadier. LÃ¢cher proposÃ© Ã  0,30 s, pose 11, main ouverte vers (+28, âˆ’32) px du pied en regardant Ã  droite. Synchroniser le dÃ©part visuel et son origine avant de brancher la planche, sans modifier les dÃ©gÃ¢ts. [Planche](design/Silhouettes_Grenadier_v0324.md)

**14 dÃ©cembre â€” Geste du Traqueur troll.** Type 8, defender.horde.stalker. LÃ¢cher proposÃ© Ã  0,27 s, pose 10, main ouverte Ã  environ (+30, âˆ’38) px du pied en regardant Ã  droite. Remplacer le point de dÃ©part arriÃ¨re et conserver le calendrier des dÃ©gÃ¢ts. Ã€ synchroniser avant intÃ©gration. [Planche](design/Silhouettes_Traqueur_v0324.md)

**14 dÃ©cembre â€” Recul du Mousquetaire nain.** Type 7, defender.alliance.musketeer. Garder le dÃ©part Ã  0 s, Ã©clair dÃ¨s la premiÃ¨re pose. Comme le RÃ´deur, le Mousquetaire aurait besoin de variantes pour les cibles au-dessus et en dessous de lui. [Planche](design/Silhouettes_Mousquetaire_v0324.md)

**14 dÃ©cembre â€” Tir et rÃ©armement du RÃ´deur elfe.** Type 6, defender.alliance.ranger. Garder le dÃ©part Ã  0 s. Sur les cibles presque verticales, la flÃ¨che quitte une pose horizontale. PrÃ©voir avec Claude le choix des variantes selon la pente et leur point de dÃ©part avant dâ€™Ã©tendre le tir aux angles. [Planche](design/Silhouettes_Rodeur_v0324.md)

**14 dÃ©cembre â€” ContrÃ´le animÃ© des deux archers au GuÃ©.** La Sentinelle et lâ€™Archer double retrouvent la garde et restent stables quand le combat est suspendu dans lâ€™atelier. Le filtrage c0a282d0 est conservÃ©. [Planche](design/Silhouettes_Archers_Gue_v0324.md)

**14 dÃ©cembre â€” Filtrage de la Sentinelle et de lâ€™Archer double.** Activer les niveaux de rÃ©duction sur les quatre planches de la Sentinelle et les six de lâ€™Archer double. Les bords de la capuche et des bras sont plus rÃ©guliers. La corde et les doigts perdent un peu de contraste. [Planche](design/Silhouettes_Filtrage_Archers_v0324.md)

**14 dÃ©cembre â€” Silhouettes des deux hÃ©ros.** Les types 48 et 49 utilisent bien leurs poses dâ€™attaque Ã  0,46 s et 0,808 s. Les deux hÃ©ros sont hors famille de talents et hors des 40 recrues de boutique. [Planche](design/Silhouettes_Heros_v0324.md)

**14 dÃ©cembre â€” Silhouettes des 23 dÃ©fenseurs de la Horde.** Le Traqueur troll et le Grenadier gobelin (8 et 9) conservent une impulsion globale. Les 21 autres dÃ©fenseurs de ces familles atteignent lâ€™Ã©tat attack. [Planche](design/Silhouettes_Horde_v0324.md)

**14 dÃ©cembre â€” Silhouettes des 23 dÃ©fenseurs de lâ€™Alliance.** Le RÃ´deur elfe et le Mousquetaire nain (6 et 7) conservent une impulsion globale. Les 21 autres dÃ©fenseurs de ces familles atteignent lâ€™Ã©tat attack. [Planche](design/Silhouettes_Alliance_v0324.md)

**14 dÃ©cembre â€” Boutique.** Valeurs stables avant et aprÃ¨s amÃ©lioration. Ã€ intÃ©grer. [Comparatif](design/Visuels_Effets_Avant_Amelioration_v0324.md)

**14 dÃ©cembre â€” Boutique.** Retour Ã  la carte survolÃ©e. Ã€ intÃ©grer. [Comparatif](design/Visuels_Retour_Survol_v0324.md)

**14 dÃ©cembre â€” Boutique.** Un seul aperÃ§u actif. Ã€ intÃ©grer. [Comparatif](design/Visuels_Priorite_Apercus_v0324.md)

**14 dÃ©cembre â€” Boutique.** Alignement des dÃ©gÃ¢ts secondaires. Ã€ intÃ©grer. [Comparatif](design/Visuels_Alignement_Effets_v0324.md)

**14 dÃ©cembre â€” Boutique.** AperÃ§u du retrait. Ã€ intÃ©grer. [Comparatif](design/Visuels_Retrait_Renfort_v0324.md)

**14 dÃ©cembre â€” Boutique.** AperÃ§u du renfort avant sÃ©lection. Ã€ intÃ©grer. [Comparatif](design/Visuels_Apercu_Renfort_v0324.md)

**14 dÃ©cembre â€” Boutique.** Portrait de la famille de talents. Ã€ intÃ©grer. [Comparatif](design/Visuels_Familles_Cartes_v0324.md)

**14 dÃ©cembre â€” Boutique.** RÃ´les visibles sur les cartes. Ã€ intÃ©grer. [Comparatif](design/Visuels_Roles_Cartes_v0324.md)

**14 dÃ©cembre â€” Boutique.** DÃ©gÃ¢ts aprÃ¨s amÃ©lioration. Accord de principe, Ã  brancher. [Comparatif](design/Visuels_ApresBoost_Exemple_v0324.md)

**14 dÃ©cembre â€” Boutique.** Conditions de lâ€™amÃ©lioration hÃ©roÃ¯que. Accord de principe, Ã  brancher. [Comparatif](design/Visuels_SeuilHero_Exemple_v0324.md)

**14 dÃ©cembre â€” Boutique.** Gains avant achat. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_AvantBoost_Exemple_v0324.md)

**14 dÃ©cembre â€” DÃ©gÃ¢ts hÃ©roÃ¯ques.** AperÃ§u au survol. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_GainHero_Exemple_v0324.md)

**14 dÃ©cembre â€” AmÃ©lioration hÃ©roÃ¯que.** Bonus par renfort. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_BonusDuo_Exemple_v0324.md)

**14 dÃ©cembre â€” Renfort choisi.** Coche prÃ¨s du portrait. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_ChoixFiche_Exemple_v0324.md)

**14 dÃ©cembre â€” Navigation.** Statut des recrues voisines. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Voisins_Exemple_v0324.md)

**14 dÃ©cembre â€” DÃ©blocage.** Bandeau du renfort comparÃ©. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_AchatDuo_Exemple_v0324.md)

**14 dÃ©cembre â€” Talents communs.** Portrait unique. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Familles_Exemple_v0324.md)

**14 dÃ©cembre â€” Renforts.** Pictogrammes de rÃ´le. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Roles_Exemple_v0324.md)

**14 dÃ©cembre â€” Explosions.** RepÃ¨res de dÃ©clenchement. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Delai_Exemple_v0324.md)

**14 dÃ©cembre â€” VÃ©tÃ©rans.** Progression des dÃ©gÃ¢ts par vague. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Experience_Exemple_v0324.md)

**14 dÃ©cembre â€” Position sur la route.** Loup et forteresse. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Route_Exemple_v0324.md)

**14 dÃ©cembre â€” Types dâ€™ennemis.** Portraits des cibles. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Profils_Exemple_v0324.md)

**14 dÃ©cembre â€” Cible blessÃ©e.** RepÃ¨res de PV et segment dorÃ© sur la barre. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Blessure_Exemple_v0324.md)

**14 dÃ©cembre â€” Aura.** Tir alliÃ© Ã  portÃ©e et hors de portÃ©e. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Aura_Exemple_v0324.md)

**14 dÃ©cembre â€” Pillage.** Exemple de gain en or de combat. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Butin_Exemple_v0324.md)

**14 dÃ©cembre â€” Marquage.** Tir alliÃ© avec et sans marque en atelier v0.324. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Marque_Exemple_v0324.md)

**13 dÃ©cembre â€” Ralentissement.** Trajet en trois secondes. Accord provisoire du porteur le 14 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Trajet_Comparatif_v0323.md)

**13 dÃ©cembre â€” DÃ©gÃ¢ts sur la durÃ©e.** Total par effet. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Duree_Comparatif_v0323.md)

**13 dÃ©cembre â€” DÃ©gÃ¢ts secondaires.** Ã‰chelle commune Ã  80. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Voisins_Comparatif_v0323.md)

**13 dÃ©cembre â€” Rayon et rebonds.** RepÃ¨res en cases. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Rayon_Comparatif_v0323.md)

**13 dÃ©cembre â€” Cibles secondaires.** Silhouettes. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Cibles_Comparatif_v0323.md)

**13 dÃ©cembre â€” DÃ©gÃ¢ts par tir.** Barres corail. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Barres_Degats_Comparatif_v0323.md)

**13 dÃ©cembre â€” CoÃ»t de recrutement.** Barres en or de combat. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Prix_Comparatif_v0323.md)

**13 dÃ©cembre â€” Cadence dans le comparatif.** Tirs thÃ©oriques sur six secondes. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Cadence_Comparatif_v0323.md)

**13 dÃ©cembre â€” PortÃ©e dans le comparatif.** Ã‰chelle commune de sept cases en atelier v0.323. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Portee_Comparatif_v0323.md)

**13 dÃ©cembre â€” Comparer au renfort choisi.** Vue synthÃ©tique en atelier. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Renfort_Comparatif_v0322.md)

**13 dÃ©cembre â€” Navigation dans le comparatif.** Portraits latÃ©raux et clavier en atelier. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Navigation_Comparatif_v0322.md)

**13 dÃ©cembre â€” DÃ©blocage dans le comparatif.** Conditions, solde et Ã©tat du renfort. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Etat_Comparatif_v0322.md)

**13 dÃ©cembre â€” VÃ©tÃ©rans en boutique.** DÃ©gÃ¢ts selon les vagues terminÃ©es depuis le recrutement. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Veterans_Boutique_v0322.md)

**13 dÃ©cembre â€” Trajet en boutique.** DÃ©gÃ¢ts selon la progression de la cible. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Trajet_Boutique_v0322.md)

**13 dÃ©cembre â€” Types dâ€™ennemis en boutique.** Comparatif de quatre recrues spÃ©cialisÃ©es. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Profils_Boutique_v0322.md)

**13 dÃ©cembre â€” Cible blessÃ©e en boutique.** Comparatif de lâ€™Archer double et du Lanceur double troll. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Blessure_Boutique_v0322.md)

**13 dÃ©cembre â€” Aura en boutique.** Comparatif du PrÃªtre guerrier et de lâ€™Ancien des tribus. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. Rayon vÃ©rifiÃ© Ã  4,2 cases en combat, valeur de 3,6 dans les statistiques du catalogue signalÃ©e Ã  Claude. [Comparatif](design/Visuels_Aura_Boutique_v0322.md)

**13 dÃ©cembre â€” Butin en boutique.** Comparatif du Marchand mercenaire et du Pillard gobelin. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Butin_Boutique_v0322.md)

**13 dÃ©cembre â€” Marque en boutique.** Comparatif de lâ€™Ã‰claireur-observateur et du Totem de guerre. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Marque_Boutique_v0322.md)

**13 dÃ©cembre â€” Ralentissement en boutique.** Comparatif du Mage de givre et du Chaman des marais. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Ralenti_Boutique_v0322.md)

**13 dÃ©cembre â€” DÃ©gÃ¢ts sur la durÃ©e.** Comparatif de trois recrues, deux Ã©chÃ©ances par tir isolÃ©. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Duree_Boutique_v0322.md)

**13 dÃ©cembre â€” DÃ©clenchement des explosions.** Maquette du comparatif de lâ€™Alchimiste et du Gobelin des braises, accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Explosion_Boutique_v0322.md)

**13 dÃ©cembre â€” Ã‰carts du comparatif.** 165 Ã©carts vÃ©rifiÃ©s sur les 40 fiches en atelier. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Ecarts_Boutique_v0322.md)

**13 dÃ©cembre â€” Recrue choisie en boutique.** Coche proposÃ©e sous le portrait dans la navigation. Atelier combinÃ©, 80 positions contrÃ´lÃ©es. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Repere_Choix_v0322.md)

**13 dÃ©cembre â€” Navigation en boutique.** Dix paires de portraits par faction, accÃ¨s direct testÃ© dans lâ€™atelier. Accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Pages_Boutique_v0322.md)

**12 dÃ©cembre â€” Solde aprÃ¨s achat.** AperÃ§u du solde restant pour les achats et amÃ©liorations. 124 opÃ©rations vÃ©rifiÃ©es dans la simulation, accord provisoire du porteur le 13 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Solde_Boutique_v0322.md)

**12 dÃ©cembre â€” Conditions de dÃ©blocage en boutique.** Missions et PO manquantes, 320 cas en atelier, accord provisoire du porteur le 12 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Seuils_Boutique_v0322.md)

**12 dÃ©cembre â€” Statistiques en boutique.** Trois repÃ¨res et ligne des effets sur les 40 fiches, accord provisoire du porteur le 12 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Stats_Boutique_v0322.md)

**12 dÃ©cembre â€” Choix en boutique.** Les trois recrues de base et la quatriÃ¨me case reprennent les portraits de campagne. Quatorze paires en atelier, accord provisoire du porteur le 12 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Choix_Boutique_v0322.md)

**12 dÃ©cembre â€” Boutique.** AperÃ§u du bonus hÃ©roÃ¯que sur les cartes des unitÃ©s dÃ©bloquÃ©es. Quatorze paires sur la v0.322, avis attendu. [Comparatif](design/Visuels_Bonus_Boutique_v0322.md)

**12 dÃ©cembre â€” RepÃ¨res de campagne.** Blason et lÃ©gende selon les Ã©tats du chapitre, accord provisoire du porteur le 12 dÃ©cembre, Ã  brancher. Douze paires sur la v0.322. [Comparatif](design/Visuels_Reperes_Campagne_v0322.md)

**12 dÃ©cembre â€” Sceau des anciens.** Je recommande le pictogramme de dÃ©gÃ¢ts natif Ã  32 px pour H-04. Huit comparaisons sur la v0.322, accord provisoire du porteur le 12 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Sceau_32_v0322.md)

**11 dÃ©cembre â€” XP gagnÃ©e dans le bilan de campagne.** Maquette v0.322 avec le pictogramme Ã  16 px. Douze paires, 1 055 contrÃ´les Godot et 17 Python. AcceptÃ©e provisoirement le 12 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Experience_Bilan_v0322.md)

**11 dÃ©cembre â€” Points Ã  placer sur le bouton Talents de campagne.** Maquette v0.321 avec le pictogramme du lot 5B. Douze paires, dix ouvertures clavier, 73 963 contrÃ´les Godot et 17 Python. AcceptÃ©e pour le prototype par le porteur le 11 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Bouton_Talents_Campagne_v0321.md)

**11 dÃ©cembre â€” Pictogrammes du Cor dâ€™alarme dans le bandeau.** Maquette v0.321 des deux phases avec les icÃ´nes du lot 5B. Huit paires de captures, 5 271 contrÃ´les Godot et 17 Python. AcceptÃ©e pour le prototype par le porteur le 11 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Cor_Pictogrammes_Bandeau_v0321.md)

**11 dÃ©cembre â€” MÃ©daillon et chevrons des Ã‰ruptions.** Comparatif sur trois missions et deux factions. 18 paires et deux suites ciblÃ©es (53 615 contrÃ´les Godot, 17 Python). Le porteur a retenu le mÃ©daillon actuel le 11 dÃ©cembre, sans ajout des chevrons. [Comparatif](design/Visuels_Chevrons_Eruptions_v0321.md)

**11 dÃ©cembre â€” Bulle des arrivÃ©es rapprochÃ©es.** Maquette v0.321 des pertes cumulÃ©es sur une fenÃªtre dâ€™essai de 0,40 s de combat. 120 vagues balayÃ©es et huit comparaisons sur les missions 194 et 198. Deux suites ciblÃ©es OK, 20 646 contrÃ´les Godot et 17 Python. AcceptÃ©e pour le prototype par le porteur le 11 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Passages_Rapproches_v0321.md)

**10 dÃ©cembre â€” Statuts cumulÃ©s dans la fiche des attaquants.** Maquette v0.320 des capacitÃ©s, protections et effets temporaires. 20 captures, deux factions. Deux suites ciblÃ©es OK, 4 494 contrÃ´les Godot et 17 Python. AcceptÃ©e pour le prototype par le porteur le 11 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Statuts_Cumules_Inspection_v0320.md)

**10 dÃ©cembre â€” Horaires par entrÃ©e dans la prÃ©vision.** Maquette v0.320 des apparitions au survol dâ€™une entrÃ©e. 174 apparitions contrÃ´lÃ©es et 40 comparaisons avant/aprÃ¨s. Deux suites ciblÃ©es OK, 404 031 contrÃ´les Godot. AcceptÃ©e pour le prototype par le porteur le 10 dÃ©cembre et branchÃ©e en v0.322. [Comparatif](design/Visuels_Horaires_Par_Entree_v0320.md)

**10 dÃ©cembre â€” Noms des dÃ©fenseurs dans les offres.** Maquette v0.320 Ã  15 px, sur une ligne pour les sept noms concernÃ©s. Quatorze captures et 3 638 mesures vÃ©rifiÃ©es. Suite des offres OK, 38 919 contrÃ´les Godot. AcceptÃ©e pour le prototype par le porteur le 10 dÃ©cembre et branchÃ©e en v0.322. [Comparatif](design/Visuels_Noms_Defenseurs_Offres_v0320.md)

**10 dÃ©cembre â€” Sceau des anciens Ã  cÃ´tÃ© du boss.** Maquette v0.320 du rappel compact qui conserve Â« ScellÃ© Â». 280 en-tÃªtes et huit captures contrÃ´lÃ©s. Deux suites ciblÃ©es OK, 12 445 contrÃ´les Godot et 17 Python. AcceptÃ©e pour le prototype par le porteur le 10 dÃ©cembre et branchÃ©e en v0.322. [Comparatif](design/Visuels_Sceau_Panneau_Boss_v0320.md)

**10 dÃ©cembre â€” Sceau des anciens dans le dÃ©tail de lâ€™offre.** Maquette v0.320 des rappels et de lâ€™affixe de biome, seize captures et huit choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur le 10 dÃ©cembre et branchÃ©e en v0.322. [Comparatif](design/Visuels_Sceau_Fiche_Offre_v0320.md)

**5 dÃ©cembre â€” Hiver Ã©ternel dans le dÃ©tail de lâ€™offre.** Maquette v0.300 des distances et du cumul, huit captures et 28 distances vÃ©rifiÃ©es. AcceptÃ©e le 9 dÃ©cembre et branchÃ©e en v0.320. [Comparatif](design/Visuels_Hiver_Fiche_Offre_v0300.md)

**5 dÃ©cembre â€” Chausse-trappes et Temps suspendu dans le dÃ©tail des offres.** Maquette v0.300 des durÃ©es, huit captures et quatre choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Ralentissements_Fiches_Offres_v0300.md)

**5 dÃ©cembre â€” Bonus de composition dans le dÃ©tail des offres.** Maquette v0.299 pour ArmÃ©e variÃ©e, Doctrine unique et SupÃ©rioritÃ© numÃ©rique, 44 captures et 22 choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Composition_Fiches_Offres_v0299.md)

**5 dÃ©cembre â€” Formation serrÃ©e et Francs-tireurs dans le dÃ©tail des offres.** Maquette v0.299 des bÃ©nÃ©ficiaires sur la miniature, 24 captures et douze choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Placement_Fiches_Offres_v0299.md)

**5 dÃ©cembre â€” Rage du dÃ©sespoir dans le dÃ©tail de lâ€™offre.** Maquette v0.299 des PV manquants et du gain, 24 captures et douze choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Rage_Fiche_Offre_v0299.md)

**5 dÃ©cembre â€” Moral montant dans le dÃ©tail de lâ€™offre.** Maquette v0.299 des gains par vague, seize captures et quarante prÃ©parations vÃ©rifiÃ©es. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Moral_Fiche_Offre_v0299.md)

**5 dÃ©cembre â€” FrÃ©nÃ©sie sanguinaire dans le dÃ©tail de lâ€™offre.** Maquette v0.299 de la progression et du plafond, 24 captures et douze choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Frenesie_Fiche_Offre_v0299.md)

**5 dÃ©cembre â€” ExÃ©cution dans le dÃ©tail de lâ€™offre.** Maquette v0.299 du seuil de PV et de ses exceptions, quatre captures et 22 cas moteur. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Execution_Fiche_Offre_v0299.md)

**5 dÃ©cembre â€” Champions et boss dans le dÃ©tail des offres.** Maquette v0.299 des bonus hÃ©roÃ¯ques de champions, seize captures et 48 cas moteur. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Champions_Fiches_Offres_v0299.md)

**5 dÃ©cembre â€” Ennemis concernÃ©s dans le dÃ©tail des offres.** Maquette v0.299 pour quatre bonus de dÃ©gÃ¢ts, 32 captures et 912 Ã©valuations. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Cibles_Fiches_Offres_v0299.md)

**5 dÃ©cembre â€” Perce-armures dans le dÃ©tail de lâ€™offre.** Maquette v0.299 des protections ignorÃ©es et du gain contre les lourds, huit captures et 24 tirs tÃ©moins. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Perce_Armures_Fiche_Offre_v0299.md)

**5 dÃ©cembre â€” Seuils de PV ennemis dans le dÃ©tail des offres.** Maquette v0.299 pour Premier sang et Coup de grÃ¢ce, dix captures et 225 Ã©valuations. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Seuils_PV_Fiches_Offres_v0299.md)

**5 dÃ©cembre â€” Zones dâ€™effet dans le dÃ©tail des offres.** Maquette v0.298 des trajets dâ€™Embuscade, Dernier rempart et Dernier carrÃ©, 44 captures et trente trajets contrÃ´lÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Zones_Fiches_Offres_v0298.md)

**5 dÃ©cembre â€” Promotion et Ascension dans le dÃ©tail des offres.** Maquette v0.298 des bÃ©nÃ©ficiaires, 28 captures et douze choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Niveaux_Fiches_Offres_v0298.md)

**5 dÃ©cembre â€” Forge ardente dans le dÃ©tail de lâ€™offre.** Maquette v0.298 du bÃ©nÃ©ficiaire, seize captures et huit choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Forge_Fiche_Offre_v0298.md)

**5 dÃ©cembre â€” Dernier souffle dans le dÃ©tail de lâ€™offre.** Maquette v0.298 du sauvetage par faction, seize captures et huit choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Dernier_Souffle_Fiche_Offre_v0298.md)

**5 dÃ©cembre â€” Herse et Muraille vivante dans le dÃ©tail des offres.** Maquette v0.298 des rÃ©serves par vague, 20 captures et dix choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Protections_Fiche_Offre_v0298.md)

**5 dÃ©cembre â€” Pacte de sang dans le dÃ©tail de lâ€™offre.** Maquette v0.298 de la contrepartie en PV maximum, seize captures et huit choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Pacte_Fiche_Offre_v0298.md)

**5 dÃ©cembre â€” RÃ©parations dans le dÃ©tail de lâ€™offre.** Maquette v0.298 de la jauge de soins estimÃ©s, 24 captures et douze scÃ©narios. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Reparations_Fiche_Offre_v0298.md)

**5 dÃ©cembre â€” IntÃ©rÃªts dans le dÃ©tail de lâ€™offre.** Maquette v0.298 du gain estimÃ© et de son plafond, 32 captures et seize scÃ©narios. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Interets_Fiche_Offre_v0298.md)

**5 dÃ©cembre â€” Or de combat versÃ© au choix dâ€™un bonus.** Maquette v0.298 du solde et du versement, 24 captures et douze choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Or_Fiches_Offres_v0298.md)

**5 dÃ©cembre â€” PV de la forteresse dans le dÃ©tail dâ€™une offre.** Maquette v0.298 des jauges avant et aprÃ¨s, seize captures et huit choix vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_PV_Fiches_Offres_v0298.md)

**5 dÃ©cembre â€” Prix dans les offres de bonus.** Maquette v0.298 avec recrutements et amÃ©liorations cÃ´te Ã  cÃ´te, 24 captures et prix vÃ©rifiÃ©s aprÃ¨s choix. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Prix_Offres_Bonus_v0298.md)

**5 dÃ©cembre â€” Effets dâ€™une offre sur les dÃ©fenseurs.** Maquette v0.298 des valeurs avant et aprÃ¨s par dÃ©fenseur, seize captures et 70 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Impact_Offres_Bonus_v0298.md)

**5 dÃ©cembre â€” Pictogrammes dans le dÃ©tail des offres.** Maquette v0.298, 150 fiches vÃ©rifiÃ©es et vingt captures. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Pictogrammes_Fiches_Offres_v0298.md)

**5 dÃ©cembre â€” Ã‰tats des protections dans les fiches dÃ©taillÃ©es.** Maquette v0.298 avec pastilles prÃ¨s des titres, 36 captures et 18 973 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Etats_Fiches_Bonus_v0298.md)

**5 dÃ©cembre â€” Ã‰tats des bonus acquis sur la v0.298.** Maquette du regroupement avec les pictogrammes intÃ©grÃ©s, 16 captures et 20 269 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Etats_Bonus_Acquis_v0298.md)

**5 dÃ©cembre â€” Message dâ€™export du rapport.** Maquette v0.298 du message sous son bouton, 48 captures et 2 381 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Etat_Export_Rapport.md)

**5 dÃ©cembre â€” RÃ©sultat de chaque vague dans le bilan.** Maquette v0.296 des quatre pictogrammes de rÃ©sultat, douze captures et 357 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Resultats_Vagues_Bilan.md)

**5 dÃ©cembre â€” Vagues jouÃ©es par chaque dÃ©fenseur.** Maquette v0.296 de la colonne Vagues, douze captures et 29 098 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Presence_Defenseurs_Bilan.md)

**5 dÃ©cembre â€” Frise des pertes par vague.** Maquette v0.296 du bilan essentiel et de lâ€™accÃ¨s au dÃ©tail, 18 captures et 357 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Frise_Pertes_Bilan.md)

**5 dÃ©cembre â€” Sort du boss final dans le bilan.** Maquette v0.296 du portrait, de lâ€™Ã©tat et des PV restants, 24 captures et 62 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Boss_Bilan_Essentiel.md)

**5 dÃ©cembre â€” ArrivÃ©es par entrÃ©e dans le bilan.** Maquette v0.296 des pastilles dans Essentiel et Vagues, 36 captures et 356 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Arrivees_Bilan.md)

**5 dÃ©cembre â€” Focus au passage au choix hÃ©roÃ¯que.** Maquette v0.296 du retour sur la premiÃ¨re fiche, 16 captures et 1 436 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Focus_Transition_Heroique.md)

**5 dÃ©cembre â€” Repli du maillon en mission 192.** Maquette v0.296, 13 248 positions contrÃ´lÃ©es et dix captures. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Maillon_Mission_192.md)

**5 dÃ©cembre â€” Carte active au clavier dans les bonus.** Maquette v0.296 du repÃ¨re de carte, 36 captures et 1 436 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Focus_Choix_Bonus.md)

**5 dÃ©cembre â€” Relance disponible dans le choix dâ€™un bonus.** Maquette v0.296 du compteur partagÃ© par les choix ordinaire et hÃ©roÃ¯que, 32 captures et 1 783 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Relance_Choix_Bonus.md)

**5 dÃ©cembre â€” Deux choix de bonus avant la reprise.** Maquette v0.296 du repÃ¨re dâ€™Ã©tapes et du dÃ©but du dÃ©compte, 40 captures et 1 436 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Double_Choix_Bonus.md)

**5 dÃ©cembre â€” PV de la forteresse aprÃ¨s le choix dâ€™un bonus.** Maquette v0.296, huit choix, 200 captures et 488 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Bonus_PV_Forteresse.md)

**5 dÃ©cembre â€” Promotion et Ascension.** Maquette v0.296 du signal sur les dÃ©fenseurs amÃ©liorÃ©s au retour sur le plateau, 114 captures. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Promotion_Ascension.md)

**5 dÃ©cembre â€” Versements dâ€™or dans les bonus acquis.** Maquette v0.296 du montant dÃ©jÃ  versÃ© avec TrÃ©sor de guerre et Fortune royale, 20 captures et 487 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Versements_Bonus_Acquis.md)

**5 dÃ©cembre â€” Protections dans les bonus acquis.** Maquette v0.296 des losanges sur la Herse et la Muraille vivante, 56 captures. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Protections_Bonus_Acquis.md)

**5 dÃ©cembre â€” Ã‰tat du Dernier souffle dans les bonus acquis.** Maquette v0.295 de la pastille disponible ou utilisÃ©e, 32 captures et 488 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Etat_Dernier_Souffle.md)

**5 dÃ©cembre â€” DÃ©gÃ¢ts et rÃ©parations le mÃªme instant.** Maquette v0.295 distinguant la perte rÃ©elle et le soin, 24 captures et 458 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Degats_Et_Reparations.md)

**5 dÃ©cembre â€” Signaux simultanÃ©s prÃ¨s de la forteresse.** Maquette v0.295 du placement du blocage avec le vol et les dÃ©gÃ¢ts, 58 captures. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Cumul_Signaux_Forteresse.md)

**5 dÃ©cembre â€” Effets de fin de vague simultanÃ©s.** Essai de lisibilitÃ© conjoint sur le GuÃ© dans les deux factions. 50 captures. AcceptÃ© pour le prototype par le porteur. [AperÃ§u](design/Visuels_Cumul_Fin_Vague.md)

**5 dÃ©cembre â€” DÃ©gÃ¢ts lors de plusieurs arrivÃ©es.** Maquette v0.295 du cartouche compact, 20 captures et 41 965 contrÃ´les Godot ciblÃ©s. AcceptÃ©e le 9 dÃ©cembre et branchÃ©e en v0.320. [Comparatif](design/Visuels_Degats_Passages_Groupes.md)

**5 dÃ©cembre â€” Pacte de sang.** Maquette v0.295 de la baisse de PV maximum en fin de vague, 80 captures et 1 783 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Pacte_de_Sang.md)

**5 dÃ©cembre â€” Forge ardente.** Maquette v0.295 du signal sur le badge de niveau du dÃ©fenseur, 46 captures et 1 745 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Forge_Ardente.md)

**5 dÃ©cembre â€” IntÃ©rÃªts de fin de vague.** Maquette v0.295 du versement auprÃ¨s du solde dâ€™or de combat, 74 captures et 796 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Interets_Fin_Vague.md)

**5 dÃ©cembre â€” RÃ©parations de la forteresse.** Maquette v0.295 du gain effectif en fin de vague, 74 captures et 488 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Reparations_Forteresse.md)

**5 dÃ©cembre â€” Signal du Dernier souffle.** Maquette v0.295 dans les deux factions, 42 captures et 450 contrÃ´les Godot ciblÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Dernier_Souffle.md)

**5 dÃ©cembre â€” Signal de passage bloquÃ©.** Maquette v0.295 dans les deux factions, 54 captures. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [AperÃ§u](design/Visuels_Signal_Protections.md)

**5 dÃ©cembre â€” Protections restantes de la forteresse.** Maquette v0.295 de la Herse et de la Muraille vivante. 28 captures et 272 716 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Protections_Forteresse.md)

**5 dÃ©cembre â€” Braises du Golem dans lâ€™inspection.** Maquette v0.295 du repÃ¨re dâ€™Ã©clatement et de son portrait. 16 captures et 1 060 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Golem_Braises_Inspection.md)

**5 dÃ©cembre â€” Vol dâ€™or du Crabe dans lâ€™inspection.** Maquette v0.295 du repÃ¨re de vol selon lâ€™or de combat. 24 captures et 1 060 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Crabe_Vol_Inspection.md)

**5 dÃ©cembre â€” Charge du Bouquetin dans lâ€™inspection.** Maquette v0.295 avec seuil de vie et trois Ã©tats de charge. 20 captures et 1 060 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Bouquetin_Charge_Inspection.md)

**5 dÃ©cembre â€” AccÃ©lÃ©ration du Scorpion dans lâ€™inspection.** Maquette v0.295 du repÃ¨re de rafale. 24 captures et 6 331 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Scorpion_Inspection.md)

**5 dÃ©cembre â€” Enfouissement de la Taupe dans lâ€™inspection.** Maquette v0.295 de la surface et du passage sous terre. 24 captures et 1 060 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Taupe_Inspection.md)

**5 dÃ©cembre â€” CapacitÃ©s des attaquants de biome dans la prÃ©vision.** Maquette v0.295 de cinq repÃ¨res supplÃ©mentaires. 32 captures et 2 392 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Capacites_Biomes_Prevision.md)

**5 dÃ©cembre â€” Affichage des points de vie en entiers.** RÃ¨gle fixÃ©e par le porteur. Maquette de la prÃ©vision des capacitÃ©s corrigÃ©e, avec vÃ©rification de lâ€™inspection et du boss. 32 captures et 1 007 contrÃ´les de rÃ©fÃ©rence. Branchement global Ã  faire. [Comparatif et pÃ©rimÃ¨tre](design/Visuels_PV_Entiers.md)

**5 dÃ©cembre â€” CapacitÃ©s des attaquants dans la prÃ©vision.** Maquette v0.295 pour la Gardienne, Gueule-de-Vase et le Revenant. 24 captures et 2 884 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e le 9 dÃ©cembre et branchÃ©e en v0.320. [Comparatif](design/Visuels_Capacites_Prevision.md)

**5 dÃ©cembre â€” Chronologie des groupes dans la prÃ©vision.** Maquette v0.295 avec barres dâ€™apparition sur une Ã©chelle commune. 20 captures et 2 099 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Chronologie_Prevision.md)

**5 dÃ©cembre â€” Survol croisÃ© des entrÃ©es dans la prÃ©vision.** Maquette v0.295 du repÃ¨re rÃ©ciproque entre puces et cartouches. 32 captures et 144 599 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Survol_Prevision_Entrees.md)

**4 dÃ©cembre â€” Effets temporaires dans la fiche dâ€™inspection.** Maquette v0.295 du ralentissement, de la marque, du pillage et de la volatilitÃ©. 20 captures et 381 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Effets_Temporaires_Inspection.md)

**4 dÃ©cembre â€” Bouclier restant dans la fiche dâ€™inspection.** Maquette v0.295 avec jauge et indication de rupture. 24 captures et 1 482 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Bouclier_Inspection.md)

**4 dÃ©cembre â€” RelÃ¨ve des ennemis dans la fiche dâ€™inspection.** Maquette v0.295 du Revenant et du champion avant et aprÃ¨s la relÃ¨ve. 24 captures, 44 mises en page supplÃ©mentaires et 236 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Releve_Inspection.md)

**4 dÃ©cembre â€” RÃ©gÃ©nÃ©ration de Gueule-de-Vase dans la fiche dâ€™inspection.** Maquette v0.295 des Ã©tats au sec, en cours de soin et Ã  pleine vie dans lâ€™eau. 20 captures et 353 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Gueule_Regeneration_Inspection.md)

**4 dÃ©cembre â€” Protection de la Gardienne dans la fiche dâ€™inspection.** Maquette v0.295 du bouclier, du transfert et du nombre de voisins protÃ©gÃ©s. 16 captures et 735 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Protection_Fiche_Ennemi.md)

**4 dÃ©cembre â€” Traits des champions dans la fiche dâ€™inspection.** Maquette v0.295 avec pictogrammes de traits et repÃ¨re de malÃ©diction. 16 captures, 132 mises en page et 278 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Traits_Inspection.md)

**4 dÃ©cembre â€” Affixe et rappel dans lâ€™en-tÃªte de mission.** Maquette v0.295 de deux cadres et du sceau sur le rappel annulÃ©. 20 captures et 7 665 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Affixes_Entete_Mission.md)

**4 dÃ©cembre â€” Totaux de fin de mission.** Maquette v0.295 du bandeau sous le plateau. 16 captures et 346 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Totaux_Fin_Mission.md)

**4 dÃ©cembre â€” Portraits des partenaires de synergie.** Maquette v0.295 sous le plateau, contrÃ´lÃ©e dans les deux factions. 24 captures et 9 219 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, branchÃ©e en v0.321. [Comparatif](design/Visuels_Portraits_Synergies.md)

**4 dÃ©cembre â€” DÃ©compte suspendu entre deux vagues.** Maquette v0.295 des fenÃªtres de spÃ©cialisation et de bonus acquis. 20 captures et 183 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, branchÃ©e en v0.321. [Comparatif](design/Visuels_Pause_Decompte_Vague.md)

**4 dÃ©cembre â€” Compte Ã  rebours de lâ€™annonce de vague.** Maquette v0.295 avec cartouche de secondes Ã  droite. 90 Ã©tats et 78 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, branchÃ©e en v0.321. [Comparatif](design/Visuels_Decompte_Vague.md)

**4 dÃ©cembre â€” Bandeau du boss.** Maquette v0.295 des PV, dÃ©gÃ¢ts de passage et badge de dÃ©faite. Quatre essais en jeu et 250 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, branchÃ©e en v0.321. [Comparatif](design/Visuels_Bandeau_Boss.md)

**4 dÃ©cembre â€” PrÃ©requis visuel des talents.** Maquette v0.295 du repÃ¨re sur le talent requis et sa flÃ¨che. 756 fiches et 303 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Prerequis_Talents.md)

**4 dÃ©cembre â€” Prochain palier des talents.** Maquette v0.294 avec une jauge pour le premier seuil fermÃ© de chaque spÃ©cialisation. 192 rÃ©partitions, 3 456 seuils et 256 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Prochain_Palier_Talents.md)

**4 dÃ©cembre â€” AperÃ§u du prochain rang dâ€™un talent.** Maquette v0.294 du bandeau de gains. 882 fiches, 100 aperÃ§us et 747 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e le 9 dÃ©cembre et branchÃ©e en v0.320. [Captures](design/Visuels_Prochain_Rang_Talents.md)

**4 dÃ©cembre â€” En-tÃªte des talents.** Maquette v0.294 des points Ã  placer, du plafond et de lâ€™XP. 10 Ã©tats, 22 captures et 414 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Entete_Talents.md)

**4 dÃ©cembre â€” NouveautÃ©s et rÃ©compense de lâ€™encart hÃ©roÃ¯que.** Maquette v0.294 des pictogrammes de nouveautÃ© et des portraits des rÃ©compenses. 40 encarts, 12 captures et 75 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Nouveautes_Encart_Heroique.md)

**4 dÃ©cembre â€” Bonus sur la fiche de chapitre hÃ©roÃ¯que.** Maquette v0.294 des pictogrammes dâ€™effet et des nouveautÃ©s de chapitre. 40 fiches, 418 lignes et 29 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Bonus_Detail_Heroique.md)

**4 dÃ©cembre â€” Rappels hÃ©roÃ¯ques.** Maquette v0.294 avec une ligne par rappel, image et moment associÃ©s. Les Vents contraires sont indiquÃ©s comme permanents, conformÃ©ment au combat. 400 fiches et 2 394 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Fiche_Rappels_Heroiques.md)

**4 dÃ©cembre â€” Fiches de lâ€™Ã©cran Rencontres.** Maquette v0.294 des PV, dÃ©gÃ¢ts de passage et effectifs avec dÃ©filement des vues denses. 94 vues tronquÃ©es par la grille actuelle sur 8 800 vues analysÃ©es. 6 153 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Fiches_Rencontres.md)

**4 dÃ©cembre â€” DÃ©gagement des repÃ¨res de case.** Maquette v0.294 affinant la version validÃ©e le 2 dÃ©cembre. Sur 9 600 placements, 139 contacts de moins avec un dÃ©fenseur et 302 contacts de moins avec la zone de protection de la forteresse. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Degagement_Reperes_Clavier.md)

**4 dÃ©cembre â€” Confirmation de rÃ©initialisation des talents.** Maquette v0.294 des points avant et aprÃ¨s, avec lâ€™emblÃ¨me de la faction. Quatre essais en jeu et 284 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Confirmation_Talents.md)

**4 dÃ©cembre â€” RÃ©compenses de campagne.** Maquette v0.294 du solde, des gains de premiÃ¨re victoire et de leur Ã©tat aprÃ¨s rÃ©ussite. Douze cas et 1 070 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Recompenses_Campagne.md)

**4 dÃ©cembre â€” Progression au choix de faction.** Maquette v0.294 avec les pictogrammes de PO, PV, talents et XP, et une barre vers le prochain point. Cinq Ã©tats comparÃ©s et 335 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Progression_Faction.md)

**4 dÃ©cembre â€” Choix de faction.** Maquette v0.294 avec les emblÃ¨mes existants et deux palettes pour distinguer les factions. Clic, clavier, talents et Ã©tat de sauvegarde vÃ©rifiÃ©s. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Captures](design/Visuels_Choix_Faction.md)

**4 dÃ©cembre â€” Compteurs du panneau de mission.** Maquette v0.294. Tour, piÃ¨ces et silhouettes Ã  gauche, nombres alignÃ©s Ã  droite. 14 scÃ©narios, 28 captures et 450 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Compteurs_Mission.md)

**4 dÃ©cembre â€” PV, menace et butin des attaquants.** Maquette v0.294 dans la prÃ©vision et lâ€™inspection. 440 prÃ©visions, 1 197 groupes, 76 inspections, 28 captures et 143 428 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_PV_Ennemis.md)

**3 dÃ©cembre â€” Statistiques avant recrutement.** Maquette v0.294. Pastilles de statistiques et de prix pour les recrues avant achat. 288 fiches, 32 captures et 840 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Apercu_Recrutement.md)

**3 dÃ©cembre â€” Gains et contreparties avant amÃ©lioration.** Maquette v0.294. Pastilles et signes Ã  lâ€™aperÃ§u dâ€™un niveau et au choix de spÃ©cialisation. 236 prÃ©sentations, 749 comparaisons, 18 captures et 719 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Apercu_Amelioration.md)

**3 dÃ©cembre â€” Statistiques dans la fiche du dÃ©fenseur.** Maquette v0.294. Pastilles pour dÃ©gÃ¢ts, intervalle, portÃ©e et effet secondaire. 48 types jouables, 106 fiches, 36 captures et 576 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Fiche_Defenseur.md)

**3 dÃ©cembre â€” Chiffres clÃ©s du bilan essentiel.** Maquette v0.294. Quatre pictogrammes, jauge de forteresse et ligne des arrivÃ©es Ã  plusieurs entrÃ©es. Dix scÃ©narios, 20 captures et 1 897 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Bilan_Essentiel.md)

**3 dÃ©cembre â€” Composition des dÃ©gÃ¢ts au bilan des dÃ©fenseurs.** Maquette v0.294. Trois segments par barre pour les dÃ©gÃ¢ts directs, de zone ou rebond et sur la durÃ©e. Six scÃ©narios, 126 lignes, 14 captures et 544 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Bilan_Defenseurs.md)

**3 dÃ©cembre â€” PV de la forteresse dans le bilan des vagues.** Maquette v0.294. Pertes et soins ont chacun leur signe et leur trait, sur une Ã©chelle commune. Huit scÃ©narios, 64 relevÃ©s, 16 captures et 507 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Bilan_PV.md)

**3 dÃ©cembre â€” Pictogrammes dans les bonus acquis.** Maquette v0.294 dans les grilles Ã  une et deux rangÃ©es. 988 prÃ©sentations, 24 captures et 302 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Bonus_Acquis.md)

**3 dÃ©cembre â€” Pictogrammes dans les offres de bonus.** Maquette v0.294. Les motifs 5C signalent les effets, conditions et contreparties. 150 cartes distinctes contrÃ´lÃ©es, douze captures et 55 637 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Offres_Bonus.md)

**3 dÃ©cembre â€” Biomes et progression dans la liste des chapitres.** Maquette v0.294. Dix pictogrammes 5B et une case par mission. Sept scÃ©narios, 14 captures, 140 lignes et 1 196 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Chapitres_Biomes.md)

**3 dÃ©cembre â€” Pictogrammes des arbres de talents.** Maquette v0.294. Six motifs 5A Ã  24 px, attÃ©nuÃ©s selon lâ€™Ã©tat. Douze captures, 378 nÅ“uds examinÃ©s et 808 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Icones_Talents.md)

**3 dÃ©cembre â€” Ã‰tats des recrues en boutique.** Maquette v0.294. Cadenas de progression, manque de PO, coche de sÃ©lection et mÃ©daille dâ€™amÃ©lioration. Douze scÃ©narios, 24 captures et 132 vÃ©rifications. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif](design/Visuels_Etats_Boutique.md)

**3 dÃ©cembre â€” Avantages et compromis en boutique.** Maquette v0.294 avec icÃ´nes de caractÃ©ristiques et signes +/âˆ’ orientÃ©s sur lâ€™avantage. 40 fiches, 235 lignes, dix captures et 1 244 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatifs](design/Visuels_Comparatif_Boutique.md)

**3 dÃ©cembre â€” Prix et limites des recrues.** Maquette v0.294. PiÃ¨ce barrÃ©e pour lâ€™or insuffisant, losanges des exemplaires et traitement neutre pendant le combat. Dix-huit scÃ©narios, 36 captures, 72 boutons comparÃ©s et 265 073 contrÃ´les de rÃ©fÃ©rence rÃ©ussis. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif et rÃ©glages](design/Visuels_Prix_Recrutement.md)

**2 dÃ©cembre â€” Option de boutique dans le pied de campagne.** Maquette v0.294 avec case + cliquable, unitÃ© cochÃ©e, mÃ©daille dâ€™amÃ©lioration, laurier du hÃ©ros et cadenas si la progression est indisponible. Seize captures et 944 contrÃ´les de rÃ©fÃ©rence. AcceptÃ©e pour le prototype par le porteur, Ã  brancher. [Comparatif et rÃ©glages](design/Visuels_Option_Campagne.md)

**2 dÃ©cembre â€” Portraits du catalogue de dÃ©fenseurs.** 38 nouveaux cadrages et dix du pilote, couvrant les 48 types actuellement proposÃ©s. Tous chargÃ©s en recrutement dans Godot v0.294. Huit captures du recrutement et du bilan, diffÃ©rences confinÃ©es aux portraits. Extension acceptÃ©e le 2 dÃ©cembre pour le prototype, Ã  brancher. [Comparatifs](design/Visuels_Portraits_Defenseurs.md#extension-au-catalogue-jouable)

**2 dÃ©cembre â€” Portraits dâ€™attaquants Ã©tendus aux 25 identitÃ©s.** Dix-neuf nouveaux PNG et six du pilote. Vingt-deux captures Godot v0.294, Ã©carts confinÃ©s aux portraits dans la prÃ©vision et lâ€™inspection de la Braise. Extension acceptÃ©e le 2 dÃ©cembre pour le prototype, Ã  brancher. [Comparatifs](design/Visuels_Portraits_Ennemis.md#extension-Ã -tous-les-attaquants)

**2 dÃ©cembre â€” Portraits cadrÃ©s de dix dÃ©fenseurs.** Cinq par faction, transparents et contrÃ´lÃ©s Ã  30 px. Douze captures Godot v0.294 en recrutement, or disponible ou insuffisant. Les Ã©carts de pixels sont confinÃ©s aux portraits. AcceptÃ©s par le porteur pour le prototype le 2 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Portraits_Defenseurs.md)

**2 dÃ©cembre â€” Portraits cadrÃ©s des attaquants.** Six gardes, capitaines et chefs en 64 Ã— 64 px Ã  partir des illustrations approuvÃ©es. Comparaison sur la prÃ©vision de vague v0.294 et Ã  la taille de lâ€™inspection. PNG contrÃ´lÃ©s. Maquette acceptÃ©e par le porteur pour le prototype le 2 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Portraits_Ennemis.md)

**2 dÃ©cembre â€” Maillon de synergie dÃ©calÃ© dans les cas serrÃ©s.** Maquette v0.294 sous les volumes. Sur 13 248 cas Ã  un dÃ©fenseur, 252 contours fragiles et 250 emplacements de repli trouvÃ©s. Seize captures et suite dâ€™origine Ã  7 934 contrÃ´les rÃ©ussis. AcceptÃ© pour le prototype par le porteur le 2 dÃ©cembre, Ã  brancher. [Comparatif et rÃ©glages](design/Visuels_Liens_Synergies.md#maillon-dÃ©calÃ©-sur-la-v0294)

**2 dÃ©cembre â€” DÃ©gagement des touches dâ€™emplacement.** Maquette v0.294 sur les missions 2 et 145. Deux places en diagonale sous les pointes des losanges et contrÃ´le des cases voisines. Sur 9 600 placements, 612 Ã  308 contacts avec lâ€™encombrement fixe des dÃ©fenseurs, 290 Ã  4 avec les losanges voisins. 12 captures et suite dâ€™origine Ã  41 924 contrÃ´les rÃ©ussis. AcceptÃ© pour le prototype par le porteur le 2 dÃ©cembre, Ã  brancher. [Comparatif](design/Visuels_Numeros_Clavier.md#dÃ©gagement-des-cartouches-sur-la-v0294)

**2 dÃ©cembre â€” IcÃ´nes de bonus 5C validÃ©es.** Le porteur accepte le lot pour le prototype. Les 52 PNG sont prÃªts pour le branchement par Claude Code. Le validateur global confirme les 117 fichiers. [Maquettes et points de branchement](design/Visuels_Icones_5C.md)

**2 dÃ©cembre â€” IcÃ´nes de menus 5B validÃ©es.** Le porteur accepte le lot pour le prototype. Les 26 PNG sont prÃªts pour le branchement par Claude Code. [Planche](design/Visuels_Icones_5B.md)

**2 dÃ©cembre â€” IcÃ´nes de combat 5A validÃ©es.** Le porteur accepte le lot complet pour le prototype. Les 39 PNG passent toujours le contrÃ´le. Claude Code peut les brancher. [Maquette et contrÃ´les](design/Visuels_Icones_5A.md)

**1er dÃ©cembre â€” Ã‰clat intÃ©grÃ© du Paladin du Rempart.** ContrÃ´le v0.291 en mission 171 HÃ©roÃ¯que, Ã  gauche et Ã  droite Ã  Ã—1 et Ã—2. Lâ€™Ã©clat reste sur son axe et le ralentissement apparaÃ®t Ã  lâ€™impact. 108 captures et 428 contrÃ´les ciblÃ©s rÃ©ussis. Le porteur accepte le rendu pour le prototype. [Captures](design/Visuels_Paladin_Virage.md#contrÃ´le-de-lÃ©clat-intÃ©grÃ©-en-v0291)

**1er dÃ©cembre â€” Frappe intÃ©grÃ©e du Seigneur de guerre.** VÃ©rification v0.291 en mission 171 HÃ©roÃ¯que, Ã  gauche et Ã  droite Ã  Ã—1 et Ã—2. 130 captures, 314 contrÃ´les ciblÃ©s et validateur sur 90 dossiers sans problÃ¨me. La planche intÃ©grÃ©e est identique Ã  la correction approuvÃ©e de lâ€™armÃ©. [Comparatif](design/Visuels_Seigneur_de_guerre.md#contrÃ´le-de-la-frappe-intÃ©grÃ©e-en-v0291) ContrÃ´le acceptÃ© par le porteur.

**1er dÃ©cembre â€” DÃ©gagement de la barre sous la bulle de dÃ©gÃ¢ts.** Maquette v0.291. La bulle courte se dÃ©cale horizontalement Ã  lâ€™apparition si elle rencontre une barre ennemie. La position reste fixe jusquâ€™au prochain signal. VÃ©rifiÃ© en 2 et 122, deux factions, 12 captures et 41 contrÃ´les ciblÃ©s. AcceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (86ab4ed6), Ã  intÃ©grer. [Comparatif](design/Visuels_Perte_PV_Compacte.md#dÃ©gager-la-barre-ennemie-au-dÃ©part-de-la-bulle)

**1er dÃ©cembre â€” VÃ©rification groupÃ©e des repÃ¨res.** Huit maquettes acceptÃ©es rÃ©unies sur une copie de la v0.291. 30 captures sur quatre missions et 25 489 contrÃ´les ciblÃ©s rÃ©ussis. Le 3 reste lisible prÃ¨s du maillon en 145. La bulle peut croiser lâ€™extrÃ©mitÃ© dâ€™une barre ennemie en 2. [Comparatif](design/Visuels_Reperes_Ensemble.md)

**1er dÃ©cembre â€” Jauges des ennemis indemnes.** Maquette v0.291, vert attÃ©nuÃ© Ã  pleine vie pour les ennemis ordinaires, vert habituel aprÃ¨s impact et or au survol. 24 captures dans trois missions et 260 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (96a0b974), Ã  intÃ©grer. [Comparatif](design/Visuels_Jauges_Ennemis.md)

**1er dÃ©cembre â€” Bulle de perte de PV raccourcie.** Maquette v0.291 avec lâ€™Ã©cu fendu et une ligne centrÃ©e sur la perte rÃ©elle. 24 captures dans deux missions, deux factions, jusquâ€™Ã  lâ€™expiration. 23 361 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ©e pour le prototype par le porteur le 1er dÃ©cembre (d0a23898), Ã  intÃ©grer. [Comparatif](design/Visuels_Perte_PV_Compacte.md)

**1er dÃ©cembre â€” Jauge au pied de la forteresse.** Maquette v0.291, affichÃ©e Ã  partir du premier PV perdu. 40 captures en prÃ©paration et en combat, dont une premiÃ¨re vague jouÃ©e dans les deux factions. 17 189 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ©e pour le prototype par le porteur le 1er dÃ©cembre (151a309b), Ã  intÃ©grer. [Comparatif](design/Visuels_Jauge_Forteresse.md)

**1er dÃ©cembre â€” RepÃ¨res compacts sur les cartes Ã  plusieurs entrÃ©es.** Maquette v0.291 avec numÃ©ro, effectif et une flÃ¨che de la couleur du trajet. 24 captures dans les deux factions avec survol, inspection et tÃ©moin Ã  entrÃ©e unique. 257 892 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (99264595), Ã  intÃ©grer. [Comparatif](design/Visuels_Reperes_Entrees_Multiples.md)

**1er dÃ©cembre â€” FlÃ¨che dâ€™entrÃ©e sur les cartes Ã  une route.** Maquette v0.291. Une flÃ¨che dorÃ©e indique le sens dâ€™arrivÃ©e. 20 captures sur quatre missions et 8 872 contrÃ´les ciblÃ©s du comportement actuel. AcceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (17714000), Ã  intÃ©grer. [Comparatif](design/Visuels_Fleche_Entree_Unique.md)

**1er dÃ©cembre â€” RepÃ¨res de case au clavier.** Maquette v0.291, numÃ©ro dans un cartouche en forme de touche reliÃ© au losange. Un coin latÃ©ral libÃ¨re le repÃ¨re quand la position basse rencontre une silhouette. 16 captures sur les missions 2, 122 et 145, les deux factions, avec et aprÃ¨s lâ€™affichage. 249 088 contrÃ´les ciblÃ©s du comportement actuel. AcceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (1fe19d92), Ã  intÃ©grer. [Comparatif](design/Visuels_Numeros_Clavier.md)

**1er dÃ©cembre â€” LiserÃ© des cases de synergie.** Maquette v0.291. Le losange cyan reste visible autour du dÃ©fenseur qui masque le maillon de la case libre. 16 captures, deux factions, deux missions et 25 064 contrÃ´les ciblÃ©s rÃ©ussis. AcceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (3d0ff098), Ã  brancher. [Comparatif](design/Visuels_Liens_Synergies.md#case-compatible-en-partie-masquÃ©e)

**1er dÃ©cembre â€” Pastille de niveau prÃ¨s de la forteresse.** Maquette v0.287 pour dÃ©gager le rang en mission 122. La pastille reste dans le tri du dÃ©fenseur et se dÃ©cale sur son flanc droit. 1 200 emplacements examinÃ©s, un dÃ©placement supplÃ©mentaire. 24 captures dans les deux factions et 17 126 contrÃ´les ciblÃ©s du tri actuel. AcceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (6ef37219), Ã  brancher. [Comparatif](design/Visuels_Profondeur_Plateau.md#pastille-de-niveau-prÃ¨s-de-la-forteresse)

**1er dÃ©cembre â€” Cases de synergie.** Maquette v0.287 avec un maillon cyan sur les cases libres Ã  portÃ©e dâ€™une synergie de proximitÃ© manquante. Les liens dÃ©jÃ  actifs et lâ€™aperÃ§u dâ€™achat gardent leur dessin. 16 captures au GuÃ© et 1 285 contrÃ´les ciblÃ©s du comportement de rÃ©fÃ©rence. IntÃ©grÃ© en v0.290 (7325287b). [Comparatif](design/Visuels_Liens_Synergies.md#cases-oÃ¹-recruter-un-partenaire)

**1er dÃ©cembre â€” Ã‰ruptions et lisibilitÃ©.** Le porteur demande de rÃ©duire la lecture dans tout le jeu dÃ¨s quâ€™un repÃ¨re visuel suffit. La rÃ¨gle est inscrite dans AGENTS.md. Sur la maquette v0.287, un pictogramme indique le dÃ©fenseur concernÃ© et le bandeau garde lâ€™Ã©tat et le temps. 60 captures en combat et 28 808 contrÃ´les ciblÃ©s sur le rendu de rÃ©fÃ©rence. RepÃ¨re sur lâ€™unitÃ© acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre (ffe021e3), Ã  brancher. [Captures et rÃ©glages](design/Avertissement_Eruptions.md#repÃ¨re-sur-le-dÃ©fenseur-et-bandeau-allÃ©gÃ©)

**1er dÃ©cembre â€” Givre et ombres sous les silhouettes.** Comparaison v0.286 et copie de travail v0.287 sur 2 et 54, dans les deux factions. Le givre reste sous les bottes au croisement. Le bond des Courants en 141 sÃ©pare la silhouette de lâ€™ombre de 20 px au pic. 50 captures et 24 638 contrÃ´les ciblÃ©s rÃ©ussis. [Comparatif du givre et des ombres](design/Visuels_Profondeur_Plateau.md#givre-et-ombres-sous-les-silhouettes-sur-la-copie-v0287). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Profondeur des amas de lâ€™Ã‰boulement.** Comparaison v0.286 et copie de travail v0.287 sur 134 et 140, les deux factions. Lâ€™amas masque lâ€™appui de lâ€™ennemi derriÃ¨re lui et lâ€™ennemi proche reste devant. 80 captures, 31 118 contrÃ´les ciblÃ©s rÃ©ussis. [Comparatif des amas aux entrÃ©es](design/Visuels_Profondeur_Plateau.md#amas-de-lÃ©boulement-sur-la-copie-v0287). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Profondeur des nappes et du transfert dâ€™Ã¢me.** ContrÃ´le sur 51 et 191 dans les deux factions. Les volutes restent sous les silhouettes, le transfert dâ€™Ã¢me est masquÃ© par un dÃ©fenseur plus proche et reste visible au premier plan. 128 captures et 29 773 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.287. [Comparatif des nappes et du transfert](design/Visuels_Profondeur_Plateau.md#nappes-au-sol-et-transfert-dÃ¢me-sur-la-copie-v0287). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Profondeur des impacts.** Comparaison v0.286 et copie de travail v0.287 sur 2 et 94 dans les deux factions. Lâ€™Ã©clat dâ€™un carreau et lâ€™impact du Sapeur sont masquÃ©s derriÃ¨re une silhouette proche. Le cercle de zone reste Ã  plat dans les deux sens. 88 captures et 28 638 contrÃ´les ciblÃ©s rÃ©ussis. [Comparatif des impacts et cercles de zone](design/Visuels_Profondeur_Plateau.md#impacts-et-cercles-de-zone-sur-la-copie-v0287). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Profondeur des Ã©liminations.** Comparaison v0.286 et copie de travail v0.287 sur 2 et 94 dans les deux factions. Le guerrier et le capitaine sont occultÃ©s par le dÃ©fenseur quand ils tombent derriÃ¨re lui. Les poses au premier plan restent visibles et les effets sâ€™Ã©teignent. 112 captures mises en scÃ¨ne et 283 contrÃ´les ciblÃ©s rÃ©ussis. [Comparatif des Ã©liminations](design/Visuels_Profondeur_Plateau.md#Ã©liminations-sur-la-copie-v0287). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Profondeur des tirs en vol.** Comparaison v0.286 et copie de travail v0.287, sur 2 et 94 dans les deux factions. Le carreau et la hache sont masquÃ©s derriÃ¨re un dÃ©fenseur, reparaissent Ã  la sortie et restent visibles devant. 88 captures mises en scÃ¨ne et 4 493 contrÃ´les ciblÃ©s rÃ©ussis. [Comparatif des tirs en vol](design/Visuels_Profondeur_Plateau.md#projectiles-en-vol-sur-la-copie-v0287). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Profondeur des premiers dÃ©cors.** ContrÃ´le indÃ©pendant de la copie de travail v0.287 de Claude Code. Les losanges et la portÃ©e restent au sol sous le pin en 3, le rocher en 17 et la ruine en 41. Croisements devant et derriÃ¨re mis en scÃ¨ne en 3 et 41 dans les deux factions. 20 captures et 41 175 contrÃ´les ciblÃ©s rÃ©ussis. [Comparatif des dÃ©cors des premiÃ¨res cartes](design/Visuels_Profondeur_Plateau.md#arbres-rochers-et-ruines-sur-la-copie-v0287). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Profondeur des cendres dâ€™Ã©ruption.** Maquette v0.284 avec les cendres dessinÃ©es juste aprÃ¨s le dÃ©fenseur touchÃ©, dans son plan de profondeur. Le Golem au premier plan masque les cendres derriÃ¨re lui. VÃ©rifiÃ© sur 77 et 80 dans les deux factions, 40 captures mises en scÃ¨ne et 28 782 contrÃ´les ciblÃ©s rÃ©ussis. Ã€ intÃ©grer par Claude Code. [Comparatif des cendres](design/Visuels_Profondeur_Plateau.md#cendres-dune-Ã©ruption-active).

**1er dÃ©cembre â€” Profondeur de la forteresse et des dÃ©cors.** Maquette v0.284 avec les deux forteresses et les dÃ©cors dÃ©clarÃ©s par carte dans le tri du plateau. 36 captures mises en scÃ¨ne et 36 en combat sur 2, 100 et 162. Les volumes masquent lâ€™ennemi qui passe derriÃ¨re, lâ€™ennemi reste visible au premier plan. La forteresse passe au-dessus du voile au sol en 162. Quatre suites ciblÃ©es totalisent 39 716 contrÃ´les rÃ©ussis. Ã€ intÃ©grer par Claude Code aprÃ¨s avis du porteur. [Comparatif forteresse et phare](design/Visuels_Profondeur_Plateau.md#forteresse-et-dÃ©cors-en-volume).

**1er dÃ©cembre â€” Profondeur du plateau.** DÃ©cision du porteur inscrite dans AGENTS.md. Maquette des chevrons corrigÃ©e sur copie v0.284. Leur ordre vient de lâ€™appui du socle et la Braise au premier plan les masque. 180 captures appariÃ©es avec la premiÃ¨re maquette, 28 782 contrÃ´les ciblÃ©s. IntÃ©gration par Claude Code et gÃ©nÃ©ralisation du tri aux autres Ã©lÃ©ments du monde encore Ã  effectuer. [RÃ¨gle et contrÃ´le du plateau](design/Visuels_Profondeur_Plateau.md).

**1er dÃ©cembre â€” Alerte dâ€™Ã©ruption et naissance des Braises.** Maquette sur copie v0.284. Deux chevrons orange aux extrÃ©mitÃ©s du socle pendant la derniÃ¨re seconde de lâ€™avertissement. 360 captures appariÃ©es en 71, 77 et 80, les deux factions. Quatre suites ciblÃ©es, 10 256 contrÃ´les rÃ©ussis. Premier essai remplacÃ© par la version corrigÃ©e en profondeur. [Comparatif avec les Braises](design/Visuels_Golem_Braise.md#alerte-dÃ©ruption-et-naissance-des-braises-en-v0284).

**1er dÃ©cembre â€” Capitaines de garnison sous le Cor dâ€™alarme.** 96 captures de vague finale sur 94, 97 et 100 dans les deux factions, en copie v0.284. Les deux capitaines restent reconnaissables sous les protections. En 94, un capitaine et le boss se masquent partiellement quand leurs appuis coÃ¯ncident Ã  quelques pixels prÃ¨s. Trois suites ciblÃ©es, 5 884 contrÃ´les rÃ©ussis. [Comparatif en combat](design/Visuels_Cor_Alarme.md#la-garnison-sous-le-cor-en-v0284). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Aigles des cimes et Courants ascendants.** ContrÃ´le sur copie v0.283 en 151, 154 et 160, dans les deux factions. 156 captures et 30 310 contrÃ´les ciblÃ©s. Les Aigles montent de 9,4 px au pic, contre 20 px pour les ennemis au sol. Sur 151, des silhouettes et des filets se recouvrent briÃ¨vement au virage. [GIF Ã  taille de jeu](design/Visuels_Iles_Flottantes.md#aigles-sous-les-courants-ascendants-en-v0283). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Revenant sous le Drain dâ€™Ã¢mes.** Sur copie v0.283, la relÃ¨ve et le soin restent distincts lorsquâ€™ils ont lieu ensemble, y compris si le Revenant reÃ§oit le soin pendant sa relÃ¨ve. 66 captures de combat et 40 captures en scÃ¨ne contrÃ´lÃ©e dans les deux factions. Trois suites ciblÃ©es, 7 810 contrÃ´les rÃ©ussis. [Comparatif de la relÃ¨ve et du soin](design/Visuels_Necropole.md#relÃ¨ve-du-revenant-sous-le-drain-dÃ¢mes-en-v0283). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Brume marine sur les tracÃ©s du littoral.** ContrÃ´le sur la v0.283. Quarante captures en combat dans les deux factions, sur 173, 174, 177, 178 et 180. Les Ã©tiquettes dâ€™entrÃ©e restent dÃ©gagÃ©es en avertissement et sous la brume. Quatre suites ciblÃ©es totalisent 51 286 contrÃ´les rÃ©ussis sur la copie dâ€™essai. [Comparatif](design/Visuels_Cotes_Recifs.md#contrÃ´le-de-la-brume-marine-en-v0283). Rendu acceptÃ© pour le prototype par le porteur le 1er dÃ©cembre.

**1er dÃ©cembre â€” Plateau sans Ã©tiquettes E1 Ã  E6.** DÃ©cision du porteur. Maquette sur copie v0.283, 16 captures et 2 236 contrÃ´les ciblÃ©s. Les travaux de dÃ©placement et de superposition des cartouches sont clos. Ã€ brancher par Claude Code. [Comparatif](design/Visuels_Plateau_Sans_Numeros.md). ContrÃ´le complÃ©mentaire en 101 et 161 sur les deux factions. Le losange le plus proche de la forteresse reste partiellement masquÃ© sur le littoral.

**1er dÃ©cembre â€” Cartouches avec six dÃ©fenseurs.** Le dÃ©calage est vÃ©rifiÃ© Ã  gauche, Ã  droite et pour deux cartouches simultanÃ©s. RelevÃ© de 12 800 configurations sur 200 missions. RelevÃ© archivÃ© aprÃ¨s la dÃ©cision du porteur de retirer les Ã©tiquettes. [Comparatif](design/Visuels_Cartouches_Armees.md).

**1er dÃ©cembre â€” Cartouches des emplacements voisins.** 200 missions relevÃ©es. En double occupation, un voisin peut cacher le cartouche du haut. DÃ©calage conditionnel essayÃ© sur quatre missions et deux factions. 32 captures et 973 contrÃ´les ciblÃ©s. RetirÃ© de la file le 1er dÃ©cembre 2026 aprÃ¨s la dÃ©cision de supprimer les Ã©tiquettes du plateau. [Comparatif](design/Visuels_Cartouches_Campagne.md).

**1er dÃ©cembre â€” Cartouches dâ€™emplacement dans la Mine.** Sur copie v0.282, E2 reste lisible prÃ¨s de E4 avec une seconde passe de dessin pour les cartouches. 16 captures et 973 contrÃ´les ciblÃ©s. RetirÃ© de la file le 1er dÃ©cembre 2026 aprÃ¨s la dÃ©cision de supprimer les Ã©tiquettes du plateau. [Comparatif](design/Visuels_Cartouches_Mine.md).

**1er dÃ©cembre â€” Paladin, cible au virage.** Le vol reste rectiligne et le repÃ¨re du ralentissement apparaÃ®t Ã  lâ€™impact dans lâ€™essai sur une cible vivante. 152 captures et 115 contrÃ´les ciblÃ©s. [Comparatif](design/Visuels_Paladin_Virage.md).

**1er dÃ©cembre â€” DÃ©parts des hÃ©ros dans les deux sens.** Un vol Ã  contresens est visible sur le Seigneur quand la cible dÃ©passe la lame. Maquette sans traÃ®nÃ©e dans ce cas, 456 captures et 115 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (cd44387f), Ã  brancher. [Comparatif](design/Visuels_Heros_Deux_Sens.md).

**1er dÃ©cembre â€” DÃ©parts de tir des hÃ©ros.** VÃ©rification du Paladin et de la frappe du Seigneur au GuÃ©. La correction de lame dÃ©jÃ  validÃ©e est vÃ©rifiÃ©e sur copie v0.279 et livrÃ©e dans le dossier dâ€™animation. 304 captures et 312 contrÃ´les ciblÃ©s. [Captures](design/Visuels_Departs_Heros.md).

**1er dÃ©cembre â€” VÃ©tÃ©ran royal et Chef de guerre vÃ©tÃ©ran.** Essai de filtrage au GuÃ© et au Glacis de la Citadelle, 320 captures et 736 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (bedf98bc). Les quatre rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Filtrage_Veterans.md).

**1er dÃ©cembre â€” PiÃ©geur nain et Poseur de mines.** Essai de filtrage Ã  deux emplacements de la Mine, 320 captures et 315 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (32e8f630). Les quatre rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Filtrage_Pieges.md).

**1er dÃ©cembre â€” Marchand mercenaire et Pillard gobelin.** Essai de filtrage, 160 captures et 315 contrÃ´les ciblÃ©s. Le badge du Marchand prÃ©cÃ¨de le lancer sur la v0.279, Ã  discuter avec Claude. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (0f885115). Les quatre rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Filtrage_Pillage.md).

**1er dÃ©cembre â€” Totem de guerre et Ancien des tribus.** Essai de filtrage en combat, 160 captures et 307 contrÃ´les ciblÃ©s. Marque et aura vÃ©rifiÃ©es. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (b599f3c7). Les quatre rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Totem_Ancien.md).

**1er dÃ©cembre â€” PrÃªtre guerrier et Chaman des marais.** Essai de filtrage au Ravin des Ardoises, 160 captures et 335 contrÃ´les ciblÃ©s. Aura, malÃ©diction et ralentissement contrÃ´lÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (cf0a1911). Les six rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Filtrage_Soutien.md).

**1er dÃ©cembre â€” Mages de foudre et de givre.** Essai de filtrage au Ravin des Ardoises, 160 captures et 335 contrÃ´les ciblÃ©s. ChaÃ®ne dâ€™Ã©clairs et ralentissement contrÃ´lÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (c5b9e46e). Les huit rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Foudre_Givre.md).

**1er dÃ©cembre â€” Pyromancien et BrÃ»leur de cendres.** Essai de filtrage sur les huit planches, au Ravin des Ardoises. 160 captures, brÃ»lure contrÃ´lÃ©e et 1 341 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (742e1950). Les huit rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Filtrage_Feu.md).

**1er dÃ©cembre â€” Filtrage des arbalÃ¨tes de lâ€™Alliance.** Essai au GuÃ© et au Seuil des Cendres, 320 captures et 335 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (c8769315). Le rÃ©glage de lâ€™ArbalÃ©trier nain est livrÃ©. Lâ€™ArbalÃ¨te lourde conserve son rendu actuel. [GIF et rÃ©glage](design/Visuels_Filtrage_Arbaletes.md).

**1er dÃ©cembre â€” Filtrage des deux balistes.** Quatre planches essayÃ©es sur sol volcanique, 160 captures et 335 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (012c9b2c). Les quatre rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Filtrage_Balistes.md).

**1er dÃ©cembre â€” Filtrage du Bombardier et de la Catapulte.** Essai de huit planches en garde et au tir, 160 captures et 335 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 1er dÃ©cembre 2026 (f9806529). Les huit rÃ©glages dâ€™import sont livrÃ©s. [GIF et rÃ©glage](design/Visuels_Filtrage_Machines.md).

**1er dÃ©cembre â€” Silhouettes des armes lourdes et des explosifs.** Dix unitÃ©s comparÃ©es Ã  taille de jeu au Seuil des Cendres. Essai de filtrage du lancer du Sapeur en GIF, filtrage du Sapeur validÃ© (6e2f72f2), rÃ©glage livrÃ©. [Planches](design/Visuels_Silhouettes_Siege.md).

**30 novembre â€” Filtrage des deux lanceurs trolls.** ValidÃ© par le porteur (af3256ff). Onze rÃ©glages dâ€™import livrÃ©s. VÃ©rifiÃ© au GuÃ© et au Seuil des Cendres, 156 nouvelles captures, 335 contrÃ´les ciblÃ©s et 88 dossiers dâ€™animations sans problÃ¨me. [GIF et rÃ©glage](design/Visuels_Armes_Fines.md).

**30 novembre â€” Silhouettes des tireurs au GuÃ©.** Douze dÃ©fenseurs, repos et tir au mÃªme emplacement et Ã  taille native. Vingt-quatre captures et 536 contrÃ´les ciblÃ©s sur copie v0.279. Le rendu des contours des armes fines reste Ã  comparer en mouvement. [Planches](design/Visuels_Silhouettes_Tir.md).

**30 novembre â€” ContrÃ´le commun de lâ€™inspection des ennemis.** Chevron, bouclier, portrait et repÃ¨re dâ€™entrÃ©e approuvÃ©s pour le prototype. Ensemble essayÃ© sur copie v0.279, 32 captures et 2 809 contrÃ´les ciblÃ©s. Ã€ brancher. [Comparatif et guide](design/Visuels_Inspection_Ennemis.md).

**30 novembre â€” EntrÃ©e de lâ€™ennemi survolÃ©.** Lâ€™Ã©tiquette et le point de dÃ©part prennent la couleur de la fiche en combat. Vingt captures et 1 955 contrÃ´les ciblÃ©s sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (6a99724e), Ã  brancher. [Comparatif](design/Visuels_Entree_Ennemi.md).

**30 novembre â€” Portrait de lâ€™ennemi inspectÃ©.** Les visuels de prÃ©vision sont repris dans la fiche de survol. Vingt captures et 1 205 contrÃ´les ciblÃ©s sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (ed5aac92), Ã  brancher. [Comparatif](design/Visuels_Portrait_Ennemi.md).

**30 novembre â€” RepÃ¨re de la Tortue gardienne.** Bouclier Ã  cÃ´tÃ© de la barre de la gardienne dâ€™un ennemi inspectÃ©. Vingt captures et 36 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 30 novembre 2026 (4e1aa720), Ã  brancher. [Comparatif et rÃ©glages](design/Visuels_Gardienne_Survol.md).

**30 novembre â€” RepÃ¨re de lâ€™ennemi survolÃ©.** Chevron ancrÃ© Ã  la barre de PV. Vingt captures et 260 contrÃ´les ciblÃ©s sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (b14765dc), Ã  brancher. [Comparatif et rÃ©glages](design/Visuels_Ennemi_Survole.md).

**30 novembre â€” ContrÃ´le commun des miniatures de campagne.** Les quatorze propositions approuvÃ©es ont Ã©tÃ© essayÃ©es ensemble. 800 captures des 200 missions, 400 paires avant-aprÃ¨s et 40 961 contrÃ´les ciblÃ©s. Ã€ brancher. [Planches et guide](design/Visuels_Miniatures_Campagne.md).

**30 novembre â€” Bassins et vÃ©gÃ©tation dans les miniatures des marais.** Calques du plateau et deux ou trois piÃ¨ces par carte des missions 41 Ã  60. 20 captures et 44 395 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (5f183bd2), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Decors_Marais.md).

**30 novembre â€” Paysages dans les miniatures du GuÃ©.** Quatre Ã©lÃ©ments de dÃ©cor par carte des missions 1 Ã  20. 20 captures et 44 395 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (7b2af900), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Decors_Gue.md).

**30 novembre â€” Miniatures des Ardoises.** Pins et rochers Ã  partir des placements du plateau. Vingt captures dans les deux factions et vingt cartes vÃ©rifiÃ©es sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (f5e7b7a9), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Ardoises.md).

**30 novembre â€” Miniatures des citadelles adverses.** Trois piÃ¨ces de la faction adverse, forteresse de la faction jouÃ©e. Seize captures, vingt cartes vÃ©rifiÃ©es dans les deux factions et 40 253 contrÃ´les ciblÃ©s sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (f61811e7), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Citadelles.md).

**30 novembre â€” Miniatures des mines.** Strates, cristaux et piÃ¨ces du plateau dans lâ€™aperÃ§u des missions 121 Ã  140. Vingt captures et 42 099 contrÃ´les ciblÃ©s sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (4cd35b24), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Mines.md).

**30 novembre â€” Miniatures du dÃ©sert.** Rides de sable et trois Ã©lÃ©ments du dÃ©cor par carte. Vingt captures dans les deux factions et 40 125 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (3c6a8f88), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Desert.md).

**30 novembre â€” Miniatures volcaniques.** Cendres et trois piÃ¨ces du dÃ©cor de combat par carte. Vingt captures et 40 260 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (7d1b55d6), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Volcan.md).

**30 novembre â€” Miniatures du littoral.** Mer, falaises et Ã©cume du plateau rÃ©employÃ©es dans lâ€™aperÃ§u des missions 161 Ã  180. 20 captures et 45 967 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (f052440c), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Littoral.md).

**30 novembre â€” Miniatures de la nÃ©cropole.** Trois Ã©lÃ©ments du dÃ©cor de combat par carte, placÃ©s hors de la chaussÃ©e et des repÃ¨res. 20 captures et 40 203 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (2a360986), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Necropole.md).

**30 novembre â€” Miniatures des Ã®les flottantes.** Falaises et nuages sous les cartes des chapitres 15 et 16. 20 captures et 45 627 contrÃ´les ciblÃ©s sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (2e72cdaf), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Iles.md).

**30 novembre â€” Forteresses dans les miniatures.** Silhouette de la faction jouÃ©e reliÃ©e Ã  la fin de la chaussÃ©e. 16 captures, 400 positions vÃ©rifiÃ©es et 1 448 contrÃ´les ciblÃ©s sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (cf3b540c), Ã  brancher. [Comparatif](design/Visuels_Forteresses_Miniatures.md).

**30 novembre â€” EntrÃ©es numÃ©rotÃ©es dans les miniatures.** RepÃ¨res 1 Ã  3 alignÃ©s sur la prÃ©vision de vague. 20 captures, 277 repÃ¨res contrÃ´lÃ©s sur 114 cartes et 3 234 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (23a9e06b), Ã  brancher. [Comparatif](design/Visuels_Entrees_Miniatures.md).

**30 novembre â€” Miniature de la VallÃ©e du GuÃ©.** RÃ©emploi de la riviÃ¨re et du pont du plateau dans la mission 1. Seize captures dans les deux factions et 40 203 contrÃ´les ciblÃ©s rÃ©ussis sur copie v0.275. ValidÃ© pour le prototype le 30 novembre 2026 (7d089fe2), Ã  brancher. [Comparatif](design/Visuels_Miniature_Gue.md).

**30 novembre â€” Miniatures des marais.** TronÃ§ons inondÃ©s colorÃ©s dans lâ€™aperÃ§u de campagne, avec lÃ©gende. 20 captures et 6 216 contrÃ´les ciblÃ©s rÃ©ussis, complÃ©tÃ©s par le contrÃ´le des 22 intervalles. ValidÃ© pour le prototype le 30 novembre 2026 (d370a41b), Ã  brancher. [Comparatif](design/Visuels_Miniatures_Marais.md).

**30 novembre â€” PortÃ©e de tir pendant la TempÃªte de sable.** 32 captures sur les missions 111 et 120, Alliance et Horde Ã  Ã—1 et Ã—2. Un Ã©clat Ã  la tangence a Ã©tÃ© retirÃ© en ignorant les sections rÃ©duites Ã  un point. ValidÃ© pour le prototype le 30 novembre (262a6447), Ã  brancher. [Captures et rÃ©glages](design/Visuels_Portee_Tir_Tempete.md).

**30 novembre â€” PortÃ©e de tir sur la route.** Filet sombre dont le bord extÃ©rieur Ã©pouse lâ€™anneau aux intersections avec les routes, Ã  la demande du porteur. Douze captures dans les deux factions sur copie v0.275 et 630 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (6d290cb7), Ã  brancher. [Comparatif](design/Visuels_Portee_Tir.md).

**30 novembre â€” RepÃ¨res des emplacements de dÃ©fense.** Pointes dorÃ©es sur la sÃ©lection et cartouche du numÃ©ro sous un dÃ©fenseur ou son aperÃ§u. Seize captures dans les deux factions sur copie v0.275 et 770 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (c1b12a47), Ã  brancher. [Comparatif](design/Visuels_Reperes_Emplacements.md).

**30 novembre â€” RepÃ¨res du bouton de vitesse.** Trois pictogrammes pour Ã—1, Ã—2 et Ã—10 debug. Seize captures dans les deux factions sur copie v0.275 et 166 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (6231d875), Ã  brancher. [Comparatif](design/Visuels_Repere_Vitesse.md).

**30 novembre â€” Liens de synergie sur le plateau.** Filet sombre, losange mÃ©dian plein ou creux et distinction trait plein/pointillÃ©s. Douze captures dans les deux factions sur copie v0.275 et 1 285 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (67d1aaf2), Ã  brancher. [Comparatif](design/Visuels_Liens_Synergies.md).

**30 novembre â€” EmblÃ¨mes du bilan de partie.** Couronne pour la victoire, Ã©cu fendu pour la dÃ©faite et chevrons pour la fin dâ€™une carte intermÃ©diaire. Douze captures sur copie v0.275, 703 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (ab74d253), Ã  brancher. [Comparatif](design/Visuels_Bilan_Resultat.md).

**30 novembre â€” Signal de perte de PV de la forteresse.** Cartouche Ã  Ã©cu fendu au-dessus du roi, avec un accent renforcÃ© si la partie est perdue. Douze captures sur copie v0.275 et 538 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (269307c9), Ã  brancher. [Comparatif et rÃ©glages](design/Visuels_Signal_Breche.md).

**30 novembre â€” Annonces de vague.** Sablier, chevrons de dÃ©part et crÃ¢ne pour la finale, essayÃ©s avec le panneau du boss approuvÃ© sur une copie v0.275. Seize captures comparÃ©es et 5 525 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (91a179c5), Ã  brancher. [Comparatif](design/Visuels_Annonces_Vague.md).

**30 novembre â€” PrÃ©vision de vague par entrÃ©e.** RepÃ¨res aux couleurs de la carte et affichage du cinquiÃ¨me groupe. Dix captures et 2 780 contrÃ´les ciblÃ©s en copie v0.275. Les 8 000 prÃ©visions de la campagne montrent au plus cinq groupes et trois entrÃ©es par groupe. ValidÃ© pour le prototype le 30 novembre 2026 (4a177bca), Ã  brancher. [Comparatif](design/Visuels_Previsions_Entrees.md).

**30 novembre â€” Panneau du boss.** Portrait du Chef de guerre orc ou du MarÃ©chal et cadre renforcÃ© en cas dâ€™arrivÃ©e fatale. Dix captures sur copie v0.275, 5 473 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (eeae4992), Ã  brancher. [AperÃ§u](design/Visuels_Panneau_Boss.md).

**30 novembre â€” Fiche des VÃ©tÃ©rans.** Proposition dâ€™une jauge des vagues tenues pour le VÃ©tÃ©ran royal et le Chef de guerre vÃ©tÃ©ran. 32 captures sur copie v0.275 et 644 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 30 novembre 2026 (24d517d2), Ã  brancher. [AperÃ§u](design/Visuels_Fiche_Veterans.md).

**30 novembre â€” ContrÃ´le commun des bandeaux dâ€™affixe.** Neuf lots approuvÃ©s essayÃ©s ensemble avec le Cor existant sur une copie v0.275, 82 captures et 8 873 contrÃ´les ciblÃ©s rÃ©ussis. Le porteur confirme le lot commun le 30 novembre 2026 (d8a3fe7f), Ã  brancher. Les Courants au sol et lâ€™Ã©limination du Crabe ont eux aussi lâ€™accord du porteur, consignÃ© dans la boÃ®te aux lettres. [Guide et planche](design/Visuels_Bandeaux_Affixes.md).

**30 novembre â€” Bandeau des Vents contraires.** Fanion bleu-gris Ã  taille de jeu sur 36, 39, 116 et 177. 84 captures en copie v0.274 et 10 378 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 30 novembre (735aa814), Ã  brancher. [Comparatif](design/Visuels_Vents_Contraires.md#pictogramme-des-vents-contraires-en-v0274).

**30 novembre â€” Bandeau de la Crue.** Vague dorÃ©e Ã  lâ€™annonce et bleue avec des Ã©claboussures en phase active. 84 captures en copie v0.274, dont le relais avec la Brume marine. Les 8 873 contrÃ´les ciblÃ©s passent. ValidÃ© par le porteur pour le prototype le 30 novembre (c96cb032), Ã  brancher. [Comparatif](design/Visuels_Crue_Gue.md#pictogramme-de-la-crue-en-v0274).

**30 novembre â€” Bandeau des Vapeurs toxiques.** Bulles ambrÃ©es Ã  lâ€™annonce et vertes pendant la rÃ©duction des dÃ©gÃ¢ts. 84 captures v0.274 et 8 873 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 30 novembre (cd60deed), Ã  brancher. [Comparatif](design/Visuels_Vapeurs_Toxiques.md#pictogramme-des-vapeurs-toxiques-en-v0274).

**30 novembre â€” Bandeau des Ã‰ruptions.** CratÃ¨re fissurÃ© Ã  lâ€™annonce, panache et braises pendant la dÃ©sactivation. 84 captures v0.274 sur les missions 71, 80, 113 et 171. Les 7 882 contrÃ´les ciblÃ©s passent. ValidÃ© par le porteur pour le prototype le 30 novembre (426263a6), Ã  brancher. [Comparatif](design/Visuels_Biome_Volcanique.md#pictogramme-des-Ã©ruptions-en-v0274).

**29 novembre â€” Bandeau de la TempÃªte de sable.** Deux pictogrammes de rafale oblique et de grains, essayÃ©s dans le dÃ©sert et lors des rappels hÃ©roÃ¯ques des mines et du littoral. 84 captures v0.274 et 7 747 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 30 novembre (da6ffdb9), Ã  brancher. [Comparatif](design/Visuels_Biome_Desert.md#pictogramme-de-la-tempÃªte-de-sable-en-v0274).

**29 novembre â€” Bandeau des Courants ascendants.** Proposition dâ€™un remous ascendant dans les deux Ã©tats et dâ€™un libellÃ© dâ€™annonce hÃ©roÃ¯que raccourci. 92 captures en copie v0.274, dont le relais avec la Brume marine, et 8 873 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 29 novembre (d9cf087e), Ã  brancher. [Comparatif](design/Visuels_Courants_Ascendants.md#pictogramme-des-courants-ascendants-en-v0274).

**29 novembre â€” Pictogrammes de lâ€™Ã‰boulement.** Pierre en chute Ã  lâ€™annonce et amas pendant le blocage. ContrÃ´le sur deux cartes des mines et deux rappels hÃ©roÃ¯ques. 84 captures v0.274, 9 721 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 29 novembre (85e49829), Ã  brancher. [Comparatif](design/Visuels_Transitions_Eboulement.md#pictogramme-de-lÃ©boulement-en-v0274).

**29 novembre â€” Pictogrammes du Drain dâ€™Ã¢mes.** Un feu follet dorÃ© Ã  lâ€™annonce et violet sous lâ€™effet. 72 captures v0.274 sur les missions 181, 194, 187 et 197, dont le relais avec la Brume marine, et 8 873 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 29 novembre (9d65a560), Ã  brancher. [Comparatif](design/Visuels_Drain_Ames.md#pictogramme-du-drain-dÃ¢mes-en-v0274).

**29 novembre â€” Pictogrammes de la Brume marine.** Deux Ã©tats du bandeau proposÃ©s, vÃ©rifiÃ©s en 174 et 180 et sur les rappels hÃ©roÃ¯ques des missions 187 et 197. 64 captures v0.274, 7 728 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 29 novembre (bdd0bb32), Ã  brancher. [Comparatif](design/Visuels_Cotes_Recifs.md#pictogramme-de-la-brume-marine-en-v0274).

**29 novembre â€” Boucliers du Cor dâ€™alarme dans les groupes.** Proposition dâ€™un petit Ã©cu et dâ€™une jauge dorÃ©e au premier plan quand les ennemis se serrent. 126 captures v0.274, validateur Ã  zÃ©ro problÃ¨me et 3 864 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 29 novembre (66592895), Ã  brancher. [Comparatif](design/Visuels_Cor_Alarme.md#boucliers-dans-les-groupes-en-v0274).

**29 novembre â€” Espacement des onglets de difficultÃ©.** Proposition de dÃ©placer les trois emblÃ¨mes de 4 px Ã  gauche en copie v0.274. Dix captures sur cinq Ã©tats et 6 319 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 29 novembre (60f79dff), Ã  brancher. [Avant-aprÃ¨s](design/Visuels_Onglets_Difficulte.md#espacement-des-emblÃ¨mes-en-v0274).

**29 novembre â€” Lame du Seigneur de guerre.** Quatre dessins et trois intermÃ©diaires proposÃ©s pour corriger le dÃ©doublement autour de 0,20 s dans la frappe v0.274. Les 113 autres cellules sont identiques. Validateur Ã  zÃ©ro problÃ¨me et 313 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur pour le prototype le 29 novembre (16b15e4d), Ã  brancher. [GIF et planche](design/Visuels_Seigneur_de_guerre.md#lame-unique-pendant-larmÃ©-en-v0274).

**29 novembre â€” Courants ascendants.** Comparaison en copie v0.273 et regroupement des remous proches proposÃ©. 168 captures, validateur sans problÃ¨me et 3 865 contrÃ´les ciblÃ©s. ContrÃ´le supplÃ©mentaire en v0.274 Ã  vitesse Ã—1 et Ã—2 (165 captures, 3 598 contrÃ´les). ValidÃ© par le porteur pour le prototype le 29 novembre, Ã  brancher. [Fiche et GIF](design/Visuels_Courants_Ascendants.md#contrÃ´le-des-remous-regroupÃ©s-en-v0273).

**29 novembre â€” Ã‰limination du Crabe en v0.272.** ContrÃ´le avec la marche intÃ©grÃ©e, un Crabe et deux rapprochÃ©s. 148 captures et 345 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 29 novembre 2026 (f8c20aff), Ã  brancher. [GIF et fiche](design/Visuels_Crabe_Pilleur.md#contrÃ´le-avec-la-marche-intÃ©grÃ©e-en-v0272).

**29 novembre â€” Naissance des Braises.** Comparaison v0.272 au virage, Ã©cart dâ€™affichage proposÃ© avec un repÃ¨re commun au point dâ€™Ã©clatement. 192 captures et 1 051 contrÃ´les ciblÃ©s. ValidÃ© pour le prototype le 29 novembre 2026 (aeb387ff), Ã  brancher. [Fiche](design/Visuels_Golem_Braise.md#sÃ©paration-des-braises-au-virage).

**29 novembre â€” Crabe pilleur, signal de vol dâ€™or.** Pastille dorÃ©e prÃ¨s de la forteresse, lisible avec le bandeau de PV. 84 captures en copie v0.272 et 7 088 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype le 29 novembre 2026 (e51aa9a6), Ã  brancher. [Fiche](design/Visuels_Crabe_Pilleur.md#vol-dor-Ã -la-forteresse).

**29 novembre â€” Aura du Paladin.** Proposition de deux repÃ¨res au sol et dâ€™une zone de soutien en sÃ©lection. Six captures v0.272 et 425 contrÃ´les ciblÃ©s rÃ©ussis. La suite visuelle v0.272 retrouve le mÃªme Ã©chec de rÃ©fÃ©rence sur Courants ascendants avec ou sans cet habillage. ValidÃ© pour le prototype le 29 novembre 2026 (7e9cd365), Ã  brancher. [Fiche](design/Visuels_Paladin_du_Rempart.md#aura-de-soutien-sur-le-plateau).

**29 novembre â€” Onglets de difficultÃ©.** Proposition en copie v0.272 avec icÃ´nes dâ€™Ã©tat distinctes et trait de sÃ©lection. Huit captures et 1 070 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype par le porteur le 29 novembre 2026 (f408da3d), Ã  brancher. [Fiche et comparaison](design/Visuels_Onglets_Difficulte.md).

**29 novembre â€” Fiche HÃ©roÃ¯que plein Ã©cran.** Mise en page proposÃ©e en copie v0.272. Six captures comparÃ©es, 40 combinaisons chapitre-faction et 943 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype par le porteur le 29 novembre 2026 (86143952), Ã  brancher. [Fiche et captures](design/Visuels_Fiche_Heroique.md).

**29 novembre â€” Encart de campagne HÃ©roÃ¯que.** Mise en page proposÃ©e en copie v0.272. Neuf captures, 80 cas de mise en page et 943 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© pour le prototype par le porteur le 29 novembre 2026 (66db8930), Ã  brancher. [Fiche et comparaison](design/Visuels_Encart_Heroique.md).

**29 novembre â€” Cartes de bonus hÃ©roÃ¯ques.** Cadre ambre testÃ© en copie v0.272. Six captures de choix comparÃ©es et trois suites ciblÃ©es (55 967 contrÃ´les). ValidÃ© pour le prototype par le porteur le 29 novembre 2026 (fe3b26f3), Ã  brancher. [Fiche et comparaison](design/Visuels_Carte_Bonus_Heroique.md).

**29 novembre â€” Laurier des chapitres hÃ©roÃ¯ques.** Proposition en 16 px dans la liste et 20 px dans lâ€™encart. Essai sur une copie v0.270. Trois suites ciblÃ©es, 989 contrÃ´les rÃ©ussis. ValidÃ© par le porteur le 29 novembre 2026 (a5b137fc), Ã  intÃ©grer par Claude Code. [Fiche et comparaison](design/Visuels_Laurier_Heroique.md).

**29 novembre â€” Seigneur de guerre.** Silhouette fixe du type 49 validÃ©e le 29 novembre 2026 (8cb9733c). Garde animÃ©e validÃ©e le 29 novembre (5534c567). Le porteur Ã©carte le coup de taille 9480fb5f et demande 120 sprites dessinÃ©s image par image. PremiÃ¨re planche de travail de 15 dessins pour une vue de frappe. AprÃ¨s le retour sur la stabilitÃ© et la fluiditÃ© du GIF initial, 24 dessins entiers prÃ©parÃ©s avec une carrure commune et une dÃ©rive maximale dâ€™appui de 1 px de planche. GIF de 27 images temporisÃ©es livrÃ©. AperÃ§u Ã  120 cellules avec intermÃ©diaires calculÃ©s entre sprites entiers, validÃ© techniquement dans la copie et montrÃ© en GIF Ã  vitesse normale et au ralenti. Frappe au sol avec Ã©tincelle devenue projectile validÃ©e pour le prototype le 29 novembre 2026 (15f49bbb). Dix nouvelles poses, planche dâ€™essai de 120 images, 160 captures et 335 contrÃ´les ciblÃ©s rÃ©ussis en copie v0.270. Raccord Ã  la garde v0.272 proposÃ© avec six poses complÃ¨tes et des intermÃ©diaires calculÃ©s. 154 captures, validateur sans problÃ¨me et 313 contrÃ´les ciblÃ©s. Raccord de la frappe validÃ© pour le prototype par le porteur le 29 novembre 2026 (729aebcd), Ã  brancher. Grille 12 Ã— 10 Ã©prouvÃ©e en copie dâ€™essai (267 contrÃ´les ciblÃ©s rÃ©ussis), Ã  intÃ©grer par Claude Code. SÃ©quence complÃ¨te Ã  produire. Cri de guerre validÃ© par le porteur le 29 novembre 2026 (01c05806), Ã  brancher. Planche dâ€™essai de 120 cellules, deux ondulations et un repÃ¨re sur lâ€™alliÃ© renforcÃ©. Raccord du cri Ã  la garde actuelle proposÃ© en copie v0.272, cadence vÃ©rifiÃ©e Ã  Ã—1 et Ã—2, validÃ© pour le prototype par le porteur le 29 novembre 2026 (24119203), Ã  brancher. [Fiche et comparaison](design/Visuels_Seigneur_de_guerre.md).

**29 novembre â€” Paladin du Rempart.** Pose fixe masculine du type 48 validÃ©e le 29 novembre 2026 (8930b81a). Garde validÃ©e le 29 novembre 2026 (74f5a44e). Projection de lumiÃ¨re validÃ©e le 29 novembre 2026 (97edcd02), Ã  intÃ©grer pour defender.alliance.paladin. Elle remplace lâ€™essai de frappe au contact. Trois angles, dÃ©part de la tÃªte du marteau Ã  0,46 s et arrivÃ©e Ã  0,63 s. 146 captures en v0.270, validateur Ã  zÃ©ro problÃ¨me et 334 contrÃ´les ciblÃ©s rÃ©ussis. [Fiche et comparaison](design/Visuels_Paladin_du_Rempart.md).

**29 novembre â€” Crabe pilleur.** Pose fixe validÃ©e le 29 novembre 2026 (5c5be361), Ã  brancher. La dÃ©marche latÃ©rale a Ã©tÃ© validÃ©e (841874c9), puis le porteur a demandÃ© de voir le Crabe de face dÃ¨s son entrÃ©e sur la route. Marche avec entrÃ©e de face validÃ©e le 29 novembre 2026 (2fefd428) et prÃªte Ã  brancher depuis crabe_entree_v0270. Deux cycles rÃ©orientÃ©s selon le dÃ©placement, 450 captures v0.270 sur les missions 171 et 172 dans les deux factions, 2 880 contrÃ´les de contours, validateur et 2 784 contrÃ´les ciblÃ©s rÃ©ussis. Ã‰limination proposÃ©e avec affaissement dans la derniÃ¨re orientation et projection de sable humide (d2afd1f7). [Fiche et captures](design/Visuels_Crabe_Pilleur.md).

**28 novembre â€” Taupe des galeries.** Pose en surface validÃ©e le 28 novembre 2026 (786499f8), Ã  brancher. 80 captures avant-aprÃ¨s sur v0.270 avec et sans passage sous terre sur les missions 131 et 134 dans les deux factions. Trois suites ciblÃ©es rÃ©ussies (6 987 contrÃ´les). Marche validÃ©e le 29 novembre 2026 (98444613), Ã  brancher. Deux cycles de 64 poses, 512 captures retenues en combat et les quatre suites ciblÃ©es rÃ©ussies. Passage sous terre validÃ© le 29 novembre 2026 (720f1976), Ã  brancher. Planches dâ€™entrÃ©e, de monticule et de sortie. 544 captures v0.270, validateur et quatre suites ciblÃ©es rÃ©ussis. Ã‰limination validÃ©e le 29 novembre 2026 (2e73e8ce), Ã  brancher. Affaissement en surface et poussiÃ¨re grise. 216 captures sur v0.270, validateur et quatre suites ciblÃ©es rÃ©ussis. [Fiche et captures](design/Visuels_Taupe_Galeries.md).

**28 novembre â€” Scorpion des dunes.** Pose fixe validÃ©e par le porteur le 28 novembre 2026 (270afb28), Ã  brancher. 56 captures avant-aprÃ¨s sur v0.270, missions 111 et 114 en Alliance et Horde avec et sans rafale. Les trois suites ciblÃ©es totalisent 6 017 contrÃ´les rÃ©ussis. Course validÃ©e par le porteur le 28 novembre 2026 (5c40a3ae), Ã  brancher. 120 poses, 384 captures v0.270 avec accÃ©lÃ©ration Ã—2 mesurÃ©e en rafale, dos en montÃ©e et validateur Ã  zÃ©ro problÃ¨me. Ã‰limination validÃ©e le 28 novembre 2026 (acac6997), Ã  brancher. Affaissement bref et poussiÃ¨re de sable, 192 captures dans et hors rafale sur v0.270, validateur et quatre suites ciblÃ©es rÃ©ussis. [Fiche et captures](design/Visuels_Scorpion_Dunes.md).

**28 novembre â€” Silhouettes du Golem de magma et de la Braise.** Deux PNG pour les profils 14 et 15, 56 captures v0.264 dans les deux factions et suites ciblÃ©es rÃ©ussies. Deux Braises gÃ©nÃ©rÃ©es Ã  chaque Ã©clatement. Leurs appuis ne sont sÃ©parÃ©s que de 9 px sur une ligne droite et les silhouettes se recouvrent. Poses fixes validÃ©es le 28 novembre 2026 (419f6446). Marche du Golem rÃ©visÃ©e aprÃ¨s le retour du porteur. Planche de face initiale reprise Ã  lâ€™identique, genoux et appuis retravaillÃ©s dans la vue de dos. 448 nouvelles captures sur deux virages de la mission 71 (v0.264), validateur et trois suites ciblÃ©es rÃ©ussis. Marche validÃ©e par le porteur le 28 novembre 2026 (9c4ae96e), Ã  brancher sur le Golem. Course de la Braise validÃ©e le 28 novembre 2026 (78fb84a8), Ã  brancher. Ã‰clatement du Golem validÃ© dans sa version actuelle par le porteur le 28 novembre 2026 (f70b7100), Ã  brancher. Planche de 32 poses, ouverture visuelle des deux Braises, 208 captures des deux factions sur v0.270, validateur et quatre suites ciblÃ©es rÃ©ussis. Ã‰limination de la Braise validÃ©e le 28 novembre 2026 (67de7243), Ã  brancher. Extinction au sol en 0,30 s, effet mutualisÃ© pour les Ã©liminations proches et 192 captures v0.270. Validateur et quatre suites ciblÃ©es rÃ©ussis. [Fiche et captures](design/Visuels_Golem_Braise.md).

**28 novembre â€” Ã‰limination du Bouquetin.** Fondu de la derniÃ¨re posture et poussiÃ¨re mutualisÃ©e pour les chutes groupÃ©es. 152 captures v0.264, validateur Ã  zÃ©ro problÃ¨me, 318 contrÃ´les ciblÃ©s rÃ©ussis. Ã‰limination validÃ©e le 28 novembre 2026 (9ce24ce7). PrÃªte Ã  intÃ©grer. [GIF et fiche](design/Visuels_Bouquetin_Cretes.md#Ã©limination--poussiÃ¨re-au-sol).

**28 novembre â€” Charge du Bouquetin.** Posture de charge et retour Ã  la marche, essayÃ©s en combat sur v0.264. 492 captures, 11 520 contours contrÃ´lÃ©s, validateur et 2 492 contrÃ´les ciblÃ©s rÃ©ussis. Charge validÃ©e le 28 novembre 2026 (3fd547c7). PrÃªte Ã  intÃ©grer. Mort Ã  produire. [GIF et fiche](design/Visuels_Bouquetin_Cretes.md#charge--mise-en-mouvement-et-rÃ©cupÃ©ration).

**28 novembre â€” Marche du Bouquetin des crÃªtes.** Deux planches de 60 images, foulÃ©e de 16 px et inclinaison de 13,3Â° Ã  lâ€™essai. 432 captures v0.263, 2 880 contrÃ´les de contour sans fragment, validateur et 1 781 contrÃ´les ciblÃ©s rÃ©ussis. Marche validÃ©e le 28 novembre 2026 (6b9c4c9b). PrÃªte Ã  intÃ©grer. Charge et mort Ã  produire. [GIF et fiche](design/Visuels_Bouquetin_Cretes.md#marche--120-poses).

**28 novembre â€” Silhouette du Bouquetin des crÃªtes.** Pose fixe transparente de profil 13, essayÃ©e sur les missions 31 et 37 dans les deux factions. 48 captures v0.263 et 1 241 contrÃ´les ciblÃ©s rÃ©ussis dans la copie dâ€™essai. Silhouette validÃ©e le 28 novembre 2026 (f3c95498). Marche, charge et mort Ã  produire. [Fiche et captures](design/Visuels_Bouquetin_Cretes.md).

**28 novembre â€” IcÃ´nes et aura des champions hÃ©roÃ¯ques.** Douze pictogrammes de 11 px et aura segmentÃ©e. Les douze traits ont Ã©tÃ© contrÃ´lÃ©s Ã  taille native dans les deux factions. 182 captures v0.263 et 3 851 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur le 28 novembre 2026. PrÃªt Ã  brancher par Claude Code (d7a5ed24). [Planche et comparaison](design/Visuels_Champions_Heroiques.md).

**28 novembre â€” Habillage des Courants ascendants.** Quatre planches pour `effect.updraft`. Essai de bond visuel Ã  0,34 s sur les routes, ombre au sol et reprise de la marche. 153 captures v0.263, dont le rappel hÃ©roÃ¯que de la mission 166. Validateur et 1 428 contrÃ´les ciblÃ©s rÃ©ussis. En attente dâ€™avis du porteur et de branchement. [GIF et fiche](design/Visuels_Courants_Ascendants.md).

**24 novembre â€” Habillage du Cor dâ€™alarme.** Cinq planches pour `effect.alarm`, cor dans le bandeau, bouclier dorÃ© compact, Ã©clats dâ€™application et de rupture. 159 captures v0.248 sur quatre missions dans les deux factions. Validateur Ã  zÃ©ro problÃ¨me et 6 669 contrÃ´les ciblÃ©s rÃ©ussis. Premier jet validÃ© par le porteur, avec lisibilitÃ© des boucliers Ã  affiner ensuite. Lot 1ceb2750 prÃªt Ã  brancher. [GIF et fiche](design/Visuels_Cor_Alarme.md).

**24 novembre â€” Habillage des Vapeurs toxiques.** Deux planches pour `effect.miasma`, Ã©mises depuis les bassins puis autour des pieds des dÃ©fenseurs. 151 captures v0.248 sur quatre cartes (41, 48, 51 et 58) dans les deux factions. Validateur et 1 393 contrÃ´les ciblÃ©s rÃ©ussis. Premier jet validÃ© par le porteur le 24 novembre 2026. PrÃªt Ã  brancher par Claude Code (5069d4fd). [GIF et fiche](design/Visuels_Vapeurs_Toxiques.md).

**24 novembre â€” Habillage de la Crue du GuÃ©.** Deux planches pour `effect.flood`. Eau au centre des routes, Ã©cume qui suit les tronÃ§ons et retrait progressif. 145 captures des missions 2, 4, 11 et 20 dans les deux factions. Validateur Ã  zÃ©ro problÃ¨me, 1 392 contrÃ´les ciblÃ©s rÃ©ussis. PremiÃ¨re version validÃ©e par le porteur le 24 novembre 2026. PrÃªte Ã  brancher par Claude Code (1220a07b). [GIF et fiche](design/Visuels_Crue_Gue.md).

**24 novembre â€” Habillage du Drain dâ€™Ã¢mes.** Cinq planches pour `effect.souldrain`. Volutes de lisiÃ¨re et transfert violet vers lâ€™ennemi soignÃ©. Essai dâ€™un et trois soins, plus un dÃ©clenchement par les dÃ©fenseurs. 95 captures, validateur Ã  zÃ©ro problÃ¨me et 7 753 contrÃ´les ciblÃ©s rÃ©ussis. ValidÃ© par le porteur le 24 novembre 2026. Lot prÃªt Ã  brancher par Claude Code (666c6ac9). [GIF et fiche](design/Visuels_Drain_Ames.md).

**24 novembre â€” Chute et dÃ©gagement de lâ€™Ã‰boulement.** Le porteur retient le dÃ©gagement de lâ€™amas. La chute a Ã©tÃ© reprise en cinq arrivÃ©es successives (41 images en 0,68 s). Essai en combat sur les missions 121 et 134 dans les deux factions. Les temps de rÃ©ouverture sont identiques. Validateur et suites ciblÃ©es rÃ©ussis. Le porteur valide aussi la chute rÃ©visÃ©e le 24 novembre 2026. Lot prÃªt Ã  brancher par Claude Code (ff4df682). [GIF et raccords](design/Visuels_Transitions_Eboulement.md).

**24 novembre â€” ContrÃ´le des cinq affixes Ã©tendus.** 50 missions en v0.244, puis 13 reprises en v0.247 dans les deux factions. Sur les mines 121, 122, 125 et 128, les deux premiers ours sortent Ã  17,0 et 17,3 s et se chevauchent. Les marches approuvÃ©es de lâ€™Ours et de la Tortue ainsi que lâ€™inclinaison de 13,3Â° sont intÃ©grÃ©es en v0.247. [Bilan et captures](design/Visuels_Affixes_Controles_v0247.md).

**23 novembre â€” Ours sauvage, fragments de pattes corrigÃ©s.** Le dÃ©coupage source des deux pattes avant dupliquait des griffes. RÃ©partition exclusive sous le ventre, 120 poses et 2 880 contours testÃ©s Ã  taille native, 1 188 captures en combat et quatre suites ciblÃ©es. Angle de 13,3Â° conservÃ©. Le porteur valide les planches corrigÃ©es le 23 novembre 2026 (5a9e4c1e). PrÃªtes pour intÃ©gration par Claude Code. [Fiche](design/Visuels_Marche_Ours.md#correction-des-fragments-de-pattes).

**23 novembre â€” Ours sauvage, quatre appuis et angle validÃ©.** Le porteur valide 13,3Â° et demande de reprendre les pattes. Deux planches de 60 images, foulÃ©e de 19 px, comparÃ©es sur 1 188 captures et quatre suites ciblÃ©es au vert. La dÃ©marche attend lâ€™avis du porteur. [Fiche et vidÃ©os](design/Visuels_Marche_Ours.md#marche-reprise-Ã -partir-des-quatre-appuis).

**23 novembre â€” Ours sauvage, patte avant et inclinaison.** Correction locale sur 19 images et comparaison de la mÃªme marche Ã  plat et inclinÃ©e Ã  13,3Â°. 864 captures sur copie v0.244 en ligne droite, en virage et en montÃ©e. ContrÃ´les ciblÃ©s rÃ©ussis. En attente du porteur. [Fiche et vidÃ©os](design/Visuels_Marche_Ours.md#correction-de-la-patte-avant-et-essai-dinclinaison).

**23 novembre â€” Marche de lâ€™Ours sauvage.** Cycle de 60 images essayÃ© en combat sur la mission 1 Ã  Ã—1 et Ã—2 dans les deux factions. 412 captures sur copie v0.244, validateur Ã  zÃ©ro problÃ¨me et 5 015 contrÃ´les ciblÃ©s. Proposition en attente de lâ€™avis du porteur. [Fiche et vidÃ©os](design/Visuels_Marche_Ours.md).

**23 novembre â€” Tortue gardienne, inclinaison sur le chemin.** DÃ©marche Ã  60 images jugÃ©e satisfaisante, test demandÃ© sur lâ€™angle. Comparatif 0Â°, 13,3Â° et 26,6Â° sur copie v0.244, 864 captures et quatre suites ciblÃ©es. Le porteur valide 13,3Â° le 23 novembre 2026. Marche de 60 images (d5ed8d75) et rÃ©sultat de lâ€™essai (a6951c04) prÃªts pour intÃ©gration par Claude Code. [Fiche](design/Visuels_Marche_Tortue_Gardienne.md#inclinaison-suivant-le-chemin).

**23 novembre â€” Tortue gardienne, dÃ©marche dâ€™origine Ã  60 images.** Le porteur prÃ©fÃ¨re le mouvement dâ€™origine. Les douze poses clÃ©s sont conservÃ©es et la planche compte 60 images. Comparatifs Ã  60 et 120 IPS sur 1 040 captures, validateur et quatre suites ciblÃ©es au vert. Planche dâ€™origine retenue avec lâ€™inclinaison de 13,3Â°. [Fiche](design/Visuels_Marche_Tortue_Gardienne.md#dÃ©marche-dorigine-avec-60-images-par-foulÃ©e).

**23 novembre â€” Tortue gardienne, dÃ©marche reconstruite autour des appuis.** Le porteur souhaitait encore plus de fluiditÃ© aprÃ¨s lâ€™essai 36â€“48. Cycle continu par patte, avec deux planches de 48 images. 936 captures comparÃ©es Ã  Ã—1 et Ã—2 en ligne droite, au premier virage et sur une diagonale montante. Validateur Ã  zÃ©ro problÃ¨me, quatre suites ciblÃ©es au vert. Proposition en attente du porteur. [Comparatifs](design/Visuels_Marche_Tortue_Gardienne.md#marche-reconstruite-autour-des-appuis-au-sol).

**23 novembre â€” Tortue gardienne, comparatif 36 et 48 images.** Sur 624 captures Ã  pas de 1/60 s Ã  Ã—1 et Ã—2, la version Ã  48 rÃ©duit les rÃ©pÃ©titions de poses Ã  Ã—1 et les variations frÃ©quentes Ã  Ã—2. Validateur Ã  zÃ©ro problÃ¨me et quatre suites ciblÃ©es au vert. Planche proposÃ©e, intÃ©gration en attente de lâ€™avis du porteur. [Comparatif](design/Visuels_Marche_Tortue_Gardienne.md#comparatif-entre-36-et-48-images-par-foulÃ©e).

**23 novembre â€” Marche lissÃ©e de la Tortue gardienne.** Le porteur souhaitait plus de fluiditÃ©. Cycle Ã  36 images, foulÃ©e de 13 px conservÃ©e, 576 captures Ã  Ã—1 et Ã—2 dans les deux factions. Validateur Ã  zÃ©ro problÃ¨me et quatre suites ciblÃ©es au vert. Proposition en attente de lâ€™avis du porteur. [Comparatifs](design/Visuels_Marche_Tortue_Gardienne.md#cycle-lissÃ©-sur-retour-du-porteur).

**23 novembre â€” Marche de la Tortue gardienne des berges.** Premier cycle de douze dessins, essayÃ© dans les deux factions Ã  Ã—1 et Ã—2 sur copie v0.243. 146 captures, validateur Ã  zÃ©ro problÃ¨me et quatre suites ciblÃ©es au vert. Vue de trois quarts avec miroir en virage. Proposition en attente du porteur. [Fiche et GIF](design/Visuels_Marche_Tortue_Gardienne.md).

**23 novembre â€” RelÃ¨ve du Revenant redessinÃ©e.** AprÃ¨s le retour du porteur sur lâ€™ancienne gestuelle, nouvelle planche Ã  16 dessins complets proposÃ©e. Vue en combat sur copie v0.243 Ã  la mission 191, dans les deux factions, avec 84 captures et trois suites ciblÃ©es. Le porteur trouve la nouvelle gestuelle meilleure. ContrÃ´le supplÃ©mentaire de cadence rÃ©ussi Ã  Ã—1 et Ã—2 dans les deux factions, avec un arrÃªt du temps dans lâ€™atelier. ValidÃ©e par le porteur le 23 novembre 2026 (lot cfb41268), prÃªte pour intÃ©gration. [Fiche et GIF](design/Visuels_Releve_Revenant_Dessinee.md).

**23 novembre â€” Appui du Revenant lors de la relÃ¨ve.** Comparatif sur copie v0.241, en ligne droite et en virage dans les deux factions. 248 captures et trois suites rÃ©ussies. Le point dâ€™appui reste fixe pendant 0,15 s puis rejoint sa position Ã  0,72 s. Essai antÃ©rieur Ã  la demande de redessiner la relÃ¨ve. [Fiche et GIF](design/Visuels_Appui_Releve_Revenant.md).

**23 novembre â€” DÃ©cor du GuÃ©, missions 1 Ã  20.** Cinq piÃ¨ces pour dix plateaux, plus riviÃ¨re et pont pour les missions 1 et 11. 48 captures en combat et trois suites ciblÃ©es rÃ©ussies sur copie v0.241. Lot 3feb9b09 validÃ© par le porteur le 23 novembre 2026, Ã  intÃ©grer par Claude Code. [Fiche](design/Visuels_Gue_01_20.md).

**22 novembre â€” DÃ©cor des Ardoises, missions 21 Ã  40.** Six piÃ¨ces pour onze plateaux, avec 48 captures en combat dans les deux factions sur copie v0.241. 2 021 vÃ©rifications dâ€™emprise sur les onze cartes et quatre suites ciblÃ©es rÃ©ussies, soit 14 397 contrÃ´les. Lot 6ecb5d3 validÃ© le 22 novembre 2026, Ã  intÃ©grer par Claude Code. [Fiche](design/Visuels_Ardoises_21_40.md).

**22 novembre â€” Ã‰clat dâ€™Ã©limination de la Garnison.** Planche commune de 12 images sur 0,25 s pour les deux capitaines. 20 sÃ©quences, 280 images comparÃ©es dans les quatre diagonales et avec trois Ã©liminations simultanÃ©es, sur copie v0.241. Validateur Ã  zÃ©ro problÃ¨me sur 64 dossiers et 480 contrÃ´les ciblÃ©s rÃ©ussis. Lot 17c7c760 validÃ© par le porteur le 22 novembre 2026, Ã  brancher par Claude Code. [Fiche](design/Visuels_Garnison.md#Ã©clat-au-sol-commun-aux-deux-capitaines).

**22 novembre â€” Aigle des cimes et Revenant, v0.241.** Portraits, vol, marche et relÃ¨ve prÃ©sents et vÃ©rifiÃ©s. Essai de filtrage comparÃ© en jeu, les dÃ©tails du Revenant sâ€™adoucissent. RÃ©glages publiÃ©s conservÃ©s. AprÃ¨s un coup fatal le revenant rÃ©cupÃ¨re 50 % de ses PV et avance de 19,6 px pendant sa relÃ¨ve, ce qui produit un glissement. Constat transmis Ã  Claude Code. Six suites et 8 784 contrÃ´les rÃ©ussis. [Fiche](design/Visuels_Aigle_Revenant_V0241.md).

**22 novembre â€” Effets de boutique sur v0.241.** Sept captures aprÃ¨s des tirs rÃ©els, quatre mises en place pour les auras et explosions et quatre comparatifs dâ€™Ã©tats simultanÃ©s. Les cercles actuels sâ€™occultent en groupe dense. RangÃ©es compactes validÃ©es par le porteur le 22 novembre 2026 (815fc15). Transition progressive contrÃ´lÃ©e au rapprochement et Ã  lâ€™Ã©loignement dans les deux factions sur 340 captures en atelier, Ã  brancher par Claude Code. 157 contrÃ´les des effets rÃ©ussis. Bandeau fixe vÃ©rifiÃ© sur le jeu exportÃ© en 36, 39 et 180. [Fiche](design/Visuels_Effets_Boutique.md).

**22 novembre â€” Marais, missions 51 Ã  60.** 39 bassins dÃ©coratifs redessinÃ©s. 58 captures sur copie v0.240, dont rÃ©gÃ©nÃ©ration dans lâ€™eau en 51 et trajet central sec au Carrefour en 58, dans les deux factions. 18 479 contrÃ´les ciblÃ©s rÃ©ussis. Lot 933da20 validÃ© par le porteur le 22 novembre 2026, Ã  intÃ©grer par Claude Code. [Fiche](design/Visuels_Marais_51_60.md).

**22 novembre â€” Marais, missions 46 Ã  50.** Dix-huit bassins adaptÃ©s et quatre piÃ¨ces rÃ©utilisÃ©es du lot 41â€“45, dont le pan de mur effondrÃ© pour la Nef. Vingt-quatre vues de combat sur copie v0.240, dont quatre Ã  13 s aux jonctions de 47 et 50 dans les deux factions. 4 448 contrÃ´les du chapitre et 13 580 du dÃ©cor rÃ©ussis. Lot 65638f3 validÃ© par le porteur le 22 novembre 2026, Ã  intÃ©grer par Claude Code. [Fiche](design/Visuels_Marais_46_50.md).

**22 novembre â€” Marais, missions 41 Ã  45.** Vingt bassins redessinÃ©s dans leurs limites, saule, roseaux et deux ruines dont lâ€™arche compacte du CloÃ®tre. Vingt captures en combat sur copie v0.240, avec et sans lâ€™habillage dans les deux factions. 4 448 contrÃ´les du chapitre et 13 580 du dÃ©cor rÃ©ussis. Lot 5ae3c06 validÃ© par le porteur le 22 novembre 2026, Ã  brancher par Claude Code. [Fiche](design/Visuels_Marais_41_45.md).

**22 novembre â€” DÃ©gÃ¢ts des forteresses.** Six calques pour lâ€™Alliance et la Horde, trois degrÃ©s de dÃ©gÃ¢ts par faction. Essai sur copie v0.240, vingt captures dont quatre aprÃ¨s des arrivÃ©es dâ€™ennemis calculÃ©es par le modÃ¨le. 36 contrÃ´les de condition et 438 contrÃ´les des Ã©vÃ©nements royaux rÃ©ussis. Lot c81b52a validÃ© par le porteur le 22 novembre 2026, Ã  intÃ©grer par Claude Code dans `_draw_fortress`. [Fiche](design/Visuels_Degats_Forteresses.md).

**22 novembre â€” Vents contraires, missions 31 Ã  40.** Rafales au sol proposÃ©es, boucle de 60 images Ã  24 ips. VÃ©rifiÃ©es sur copie de la v0.240 dans les deux factions, Ã  Ã—1 et Ã—2 et en pause dans lâ€™atelier. 63 dossiers dâ€™animation sans problÃ¨me et 6 870 contrÃ´les ciblÃ©s rÃ©ussis. Chevauchement Brume marineâ€“EntrÃ©e 1 corrigÃ© en 174 et 180. Le bandeau permanent de Vents contraires passe sur la chaussÃ©e en 36 et 39, signalement Ã  Claude Code. Lot 208a6aa validÃ© par le porteur le 22 novembre 2026, Ã  brancher par Claude Code. [Fiche](design/Visuels_Vents_Contraires.md).

**22 novembre â€” Nouveaux tracÃ©s du littoral et de la nÃ©cropole, missions 161 Ã  200.** 200 placements adaptÃ©s. 88 captures en combat Ã  Ã—1 dans les deux factions sur une copie de la v0.238. Brume marine vÃ©rifiÃ©e sur 171 Ã  180, avec annonce et dissipation Ã©chantillonnÃ©es en 174 et 180. Revenants prÃ©sents sur les vingt vues de 191 Ã  200. 19 230 contrÃ´les de gÃ©omÃ©trie et 25 045 contrÃ´les des chapitres et mÃ©canismes passent. Chevauchement bandeauâ€“entrÃ©es signalÃ© Ã  Claude. Avis du porteur attendu avant activation. [Littoral](design/Visuels_Cotes_Recifs.md#dÃ©cors-sur-les-nouveaux-tracÃ©s-des-missions-161-Ã -180) Â· [NÃ©cropole](design/Visuels_Necropole.md#dÃ©cors-sur-les-nouveaux-tracÃ©s-des-missions-181-Ã -200).

**22 novembre â€” ÃŽles des aigles, missions 151 Ã  160.** 50 emplacements adaptÃ©s et vingt vues de la vague 3 avec aigles dans les deux factions sur copie v0.238. Tours dÃ©placÃ©es en 158 et 160 et captures reprises. 11 390 contrÃ´les de dÃ©cor, 5 786 du chapitre et 1 278 du mouvement des ennemis rÃ©ussis. Avis du porteur attendu avant activation. [Captures](design/Visuels_Iles_Flottantes.md#dÃ©cor-sur-les-nouveaux-tracÃ©s-des-missions-151-Ã -160).

**22 novembre â€” ÃŽles flottantes, missions 141 Ã  150.** 50 emplacements adaptÃ©s aux nouveaux tracÃ©s. Vingt captures en combat dans les deux factions sur copie v0.238, dont deux reprises aprÃ¨s dÃ©placement des rochers en 147. 11 390 contrÃ´les dÃ©cor incluant les Ã®les et 5 580 contrÃ´les du chapitre rÃ©ussis. Lot 60d2efe validÃ© par le porteur le 22 novembre 2026, Ã  activer par Claude Code. [Captures](design/Visuels_Iles_Flottantes.md#dÃ©cor-sur-les-nouveaux-tracÃ©s-des-missions-141-Ã -150).

**22 novembre â€” Ã‰boulement, dÃ©cors des missions 131 Ã  140.** 50 emplacements adaptÃ©s aux nouveaux tracÃ©s. 34 captures en combat dans les deux factions sur copie v0.238, dont les blocages des trois entrÃ©es de la VoÃ»te Instable. 12 000 contrÃ´les dÃ©cor incluant les mines, 498 contrÃ´les Ã‰boulement et 5 746 du chapitre rÃ©ussis. Chevauchement bandeauâ€“Ã©tiquettes confirmÃ© en 134 et 140, consignÃ© pour Claude. Lot f2a2d99 validÃ© par le porteur le 22 novembre 2026, Ã  activer par Claude Code. [Captures](design/Visuels_Biome_Mines.md#dÃ©cor-sur-les-nouveaux-tracÃ©s-des-missions-131-Ã -140).

**22 novembre â€” Mines, missions 121 Ã  130.** 50 emplacements adaptÃ©s sur les nouveaux tracÃ©s et vingt captures en combat dans les deux factions sur copie v0.238. Retouches de lisibilitÃ© en 124 et 127. 11 130 contrÃ´les dÃ©cor incluant les mines et 5 024 contrÃ´les du chapitre rÃ©ussis. Lot 23713fc validÃ© par le porteur le 22 novembre 2026, Ã  activer par Claude Code. [Captures](design/Visuels_Biome_Mines.md#dÃ©cor-sur-les-nouveaux-tracÃ©s-des-missions-121-Ã -130).

**22 novembre â€” TempÃªte de sable, dÃ©cors des missions 111 Ã  120.** 50 emplacements adaptÃ©s et 28 captures en combat sur copie v0.238. Les 20 scÃ¨nes en rafale couvrent les deux factions. 11 010 contrÃ´les de dÃ©cor, 78 de tempÃªte et 4 776 du chapitre rÃ©ussis. Chevauchement bandeau de tempÃªte et EntrÃ©e 1 sur 116, 117 et 120 signalÃ© Ã  Claude Code. Lot f438dd5 validÃ© par le porteur le 22 novembre 2026, Ã  activer par Claude Code. [Captures](design/Visuels_Biome_Desert.md#dÃ©cor-sur-les-nouveaux-tracÃ©s-des-missions-111-Ã -120).

**22 novembre â€” DÃ©cor du dÃ©sert, missions 101 Ã  110.** 50 emplacements adaptÃ©s aux nouveaux tracÃ©s, avec citerne Ã  Lâ€™Oasis AssÃ©chÃ©e et au Puits Perdu et sarcophage Ã  la NÃ©cropole Ancienne. Vingt captures Ã  la vague 5 dans les deux factions sur copie v0.238, dont deux reprises aprÃ¨s le dÃ©placement dâ€™un rocher en 101. 11 240 contrÃ´les dÃ©cor et 4 714 contrÃ´les du chapitre rÃ©ussis. Lot a317885 validÃ© par le porteur le 22 novembre 2026, prÃªt Ã  activer par Claude Code. [Captures](design/Visuels_Biome_Desert.md#dÃ©cor-sur-les-nouveaux-tracÃ©s-des-missions-101-Ã -110).

**22 novembre â€” DÃ©cors des citadelles, missions 91 Ã  100.** Les 53 emplacements des tours, portails, remparts et Ã©tendards ont Ã©tÃ© contrÃ´lÃ©s sur les nouveaux tracÃ©s des deux factions. Vingt captures sur la vague 5, dont deux refaites aprÃ¨s dÃ©placement de lâ€™Ã©tendard de Lâ€™Armurerie. 11 418 contrÃ´les de dÃ©cor et 4 474 contrÃ´les de Garnison rÃ©ussis sur copie v0.238 avec les dix cartes activÃ©es. Avis du porteur attendu avant levÃ©e du masquage de garrison_* par Claude Code. [Captures](design/Visuels_Citadelles.md#dÃ©cors-adaptÃ©s-aux-nouveaux-tracÃ©s-des-missions-91-Ã -100).

**22 novembre â€” Chef de guerre vÃ©tÃ©ran, type 45.** Quatre nouvelles poses au retour du bras aprÃ¨s le retour du porteur. 64 images dont 63 distinctes, en 64/60 s. Poses jusquâ€™au lÃ¢cher Ã  0,40 s conservÃ©es. Marges transparentes rÃ©duites, origine ajustÃ©e de 4 pixels sur la planche pour garder le mÃªme ancrage Ã  lâ€™Ã©cran. Six tirs en mission 94 sur copie v0.238, Ã  gauche et Ã  droite Ã  Ã—1 et Ã—2 avec pause. 60 dossiers valides, 201 contrÃ´les dâ€™animation, 77 dâ€™effets dâ€™unitÃ©s et 135 de boutique rÃ©ussis. [Planche et captures](design/Visuels_Boutique_Chef_Guerre_Veteran.md#lancer-de-la-hache). Lot 2199f08 validÃ© pour cette version par le porteur le 22 novembre 2026, Ã  intÃ©grer.

**22 novembre â€” Gobelin des braises, type 44.** Seize poses de la main et de lâ€™avant-bras sur 60 images et 0,96 s. La braise facettÃ©e se forme au creux de la main et part Ã  0,40 s, index 25. Ã€ la demande du porteur, la pointe est alignÃ©e sur le segment de vol. Axe de lâ€™image dans lacher.json. Sur la copie v0.236, lâ€™Ã©toile de volatilitÃ© apparaÃ®t Ã  lâ€™impact, renouvellement continu et impact sans vol vÃ©rifiÃ©s. Six tirs Ã  gauche et Ã  droite, Ã  Ã—1 et Ã—2 avec pause en mission 94, vers le haut Ã  droite et vers le bas Ã  gauche. Dix directions testÃ©es pour la rotation de la pointe. 56 dossiers valides, 197 contrÃ´les dâ€™animation, 77 des effets et 93 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Gobelin_Kamikaze.md#formation-et-lancer-de-la-braise). Lot d9fea47 validÃ© le 22 novembre 2026, Ã  intÃ©grer par Claude Code.

**22 novembre â€” Baliste de guerre, type 43.** ChÃ¢ssis et servant sur un dessin fixe, 60 images sur 0,96 s (59 distinctes). Corde continue, mouvement du poignet et carreau en couches. DÃ©part Ã  0,32 s sur le rail vide, index 20. Quatre tirs en mission 94 sur v0.236, dans les deux sens Ã  Ã—1 et Ã—2 avec pause. Multiplicateurs de progression vÃ©rifiÃ©s. 56 dossiers valides, 197 contrÃ´les dâ€™animation, 77 des effets et 93 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Baliste_Guerre.md#tir-et-rÃ©armement). Lot 8372ff5 validÃ© le 22 novembre 2026, Ã  intÃ©grer par Claude Code.

**22 novembre â€” Poseur de mines, type 42.** Huit poses intermÃ©diaires ajoutÃ©es Ã  la demande du porteur. Vingt poses distinctes, 60 images sur 0,96 s. Disque runique lÃ¢chÃ© Ã  0,40 s, index 25. Genou, appui avant et caisse calÃ©s. Disque orange en rotation sur lâ€™arc de 15 px existant. Cinq tirs en mission 94 sur copie v0.236, dans les deux sens Ã  Ã—1 et Ã—2 avec pause. Multiplicateurs de progression vÃ©rifiÃ©s. 56 dossiers valides, 197 contrÃ´les dâ€™animation, 77 des effets et 93 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Poseur_Mines.md#lancer-du-disque). Lot 9aae568 validÃ© le 22 novembre 2026, Ã  intÃ©grer par Claude Code.

**22 novembre â€” Pillard gobelin, type 41.** Douze poses, 48 images sur 0,96 s. Jeton de bronze Ã  trois encoches lancÃ© Ã  0,36 s, sur lâ€™arc existant. Sac et appuis calÃ©s. Six tirs en mission 94 Ã  gauche et Ã  droite, Ã  Ã—1 et Ã—2 avec pause. Badge et bonus de pillage vÃ©rifiÃ©s. 49 dossiers valides, 190 contrÃ´les dâ€™animation, 77 des effets et 28 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Pillard_Gobelin.md#lancer-du-jeton). Lot 0ab5281 validÃ© le 22 novembre 2026. Le porteur demande le badge Ã  lâ€™impact. Raccord visuel vÃ©rifiÃ© sur copie locale, Ã  intÃ©grer par Claude Code.

**21 novembre â€” VÃ©tÃ©ran royal, type 40.** Douze poses, 48 images sur 0,96 s. Carreau Ã  0,36 s Ã  la sortie de lâ€™arbalÃ¨te, puis rÃ©armement. Taille et appuis calÃ©s. Un dÃ©tail bleu reste visible au rail aprÃ¨s le tir dans la planche dâ€™essai. Six tirs en mission 94 Ã  Ã—1 et Ã—2 avec pause dans les deux sens. Bonus de vagues vÃ©rifiÃ©. 49 dossiers valides, 190 contrÃ´les dâ€™animation, 77 des effets et 28 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Veteran_Royal.md#tir-et-rÃ©armement). Lot 20550ee validÃ© par le porteur, Ã  intÃ©grer par Claude Code.

**21 novembre â€” Alchimiste gnome, type 39.** Quatre intermÃ©diaires ajoutÃ©s autour du lÃ¢cher, du repli et de la recharge. Quinze poses distinctes, 48 images sur 0,96 s. Fiole lÃ¢chÃ©e Ã  0,40 s sur la premiÃ¨re main ouverte (image 20 Ã  partir de zÃ©ro). Appuis et hauteur calÃ©s. Fiole ambrÃ©e en rotation sur lâ€™arc existant. Six tirs en mission 94 sur copie v0.235, Ã  gauche et Ã  droite, Ã  Ã—1 et Ã—2 avec pause. VolatilitÃ© et Ã©toile vÃ©rifiÃ©es. 49 dossiers valides, 190 contrÃ´les dâ€™animation, 77 des effets et 28 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Alchimiste.md#lancer-de-la-fiole). Lot 02cb36d validÃ© le 21 novembre 2026, Ã  intÃ©grer par Claude Code.

**21 novembre â€” Balliste royale, type 38.** Le porteur a relevÃ© lâ€™instabilitÃ© du chÃ¢ssis et du servant aprÃ¨s lâ€™ajout de poses intermÃ©diaires. Le cycle de 36 images sur 0,96 s est reconstruit Ã  partir dâ€™un dessin fixe, avec mouvement local du poignet, dâ€™une corde continue et du carreau. Les appuis, la plaque et les lunettes sont calÃ©s. Carreau libÃ©rÃ© Ã  0,32 s sur le rail vide (image 12 Ã  partir de zÃ©ro), nouveau repÃ¨re dans lacher.json. Quatre tirs en mission 94, Ã  gauche et Ã  droite, Ã  Ã—1 et Ã—2 avec pause, en visÃ©e quasi horizontale. 49 dossiers valides, 190 contrÃ´les dâ€™animation, 77 des effets et 28 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Balliste_Royale.md#recul-et-rÃ©armement). Lot 6b93bd1 validÃ© le 21 novembre 2026, Ã  intÃ©grer par Claude Code.

**21 novembre â€” PiÃ©geur nain, type 37.** Lancer par le bas en huit poses, 22 images sur 0,88 s. Cartouche au bois brun et Ã  sangle orange, dÃ©part Ã  0,36 s sur la main ouverte, trajectoire en cloche et rotation. Six tirs vÃ©rifiÃ©s en mission 94 v0.235 dans les deux sens, Ã  Ã—1 et Ã—2 avec pause. Multiplicateurs de progression vÃ©rifiÃ©s. 49 dossiers valides, 190 contrÃ´les dâ€™animation, 77 des effets dâ€™unitÃ©s et 28 de boutique rÃ©ussis. [Planche et capture](design/Visuels_Boutique_Piegeur_Nain.md#lancer-de-la-cartouche). Lot 4fb5e10 validÃ© par le porteur le 21 novembre 2026, Ã  intÃ©grer par Claude Code.

**21 novembre â€” Marchand mercenaire, type 36.** Essai du lancer de piÃ¨ce. Huit poses distinctes sur 22 images et 0,88 s. PiÃ¨ce lÃ¢chÃ©e Ã  0,40 s Ã  lâ€™ouverture des doigts. Six tirs en mission 94 sur copie v0.235, Ã  gauche et Ã  droite, Ã  Ã—1 et Ã—2 avec pause. Le trajet rectiligne, le badge de pillage et son bonus de +120 % sont vÃ©rifiÃ©s. 49 dossiers valides, 190 contrÃ´les dâ€™animation, 77 des effets dâ€™unitÃ©s et 28 de la boutique rÃ©ussis. [Essai et planche](design/Visuels_Boutique_Marchand_Mercenaire.md#lancer-de-la-piÃ¨ce). Lot bcf83a3 validÃ© le 21 novembre 2026, Ã  intÃ©grer par Claude Code.

**21 novembre â€” Ancien des tribus, type 35.** Huit poses de frappe au tambour. DÃ©part de lâ€™onde cuivrÃ©e au contact Ã  0,36 s. Six tirs vÃ©rifiÃ©s en mission 94 v0.235, aux deux vitesses et dans les deux sens avec pause. Aura de +40 % vÃ©rifiÃ©e sur le Lanceur de haches voisin. 49 dossiers valides, 190 contrÃ´les dâ€™animation et 77 des effets rÃ©ussis. [Essai en jeu](design/Visuels_Boutique_Ancien_Tribus.md#frappe-du-tambour). Lot b1b0f16 validÃ© par le porteur, Ã  intÃ©grer par Claude Code.

**21 novembre â€” Totem de guerre, type 34.** Essai de charge de la gemme, impulsion rose Ã  0,30 s et apparition du premier losange Ã  lâ€™arrivÃ©e Ã  0,42 s. Dix tirs vÃ©rifiÃ©s en mission 94 v0.235, gauche et droite Ã  Ã—1 et Ã—2 avec pause. 49 dossiers valides, 190 contrÃ´les dâ€™animation, 77 des effets dâ€™unitÃ©s et 28 des effets de boutique rÃ©ussis. [Capture et repÃ¨res](design/Visuels_Boutique_Totem_Guerre.md#charge-de-la-gemme-et-impulsion). Lot b36a4eb validÃ©, prÃªt Ã  intÃ©grer.

**21 novembre â€” Chaman des marais, type 33.** Geste validÃ©. Six dessins intermÃ©diaires ajoutÃ©s Ã  la demande du porteur. 14 poses distinctes sur 33 images, formation et dÃ©part du mÃªme feu follet Ã  0,40 s. Dix tirs en mission 94 v0.235 dans les deux sens Ã  Ã—1 et Ã—2 avec pause. Ralentissement et malÃ©diction vÃ©rifiÃ©s sur la cible. 49 dossiers valides, 190 contrÃ´les dâ€™animation et 77 des effets rÃ©ussis. [Essai et repÃ¨res](design/Visuels_Boutique_Chaman_Marais.md#rituel-du-feu-follet). Les intermÃ©diaires ont Ã©tÃ© validÃ©s. AprÃ¨s le retour du porteur sur quatre poses, reprise du contour et du raccord dâ€™origine de la main. La volute passe derriÃ¨re la main. Lot a89ce33 validÃ©, prÃªt Ã  intÃ©grer.

**21 novembre â€” PrÃªtre guerrier, type 32.** Essai du tir dorÃ© en neuf poses, dÃ©part Ã  0,32 s et livre calÃ© Ã  la hanche. Six tirs en mission 94 sur copie v0.234, Ã  Ã—1 et Ã—2 avec pause. BÃ©nÃ©diction de +40 % vÃ©rifiÃ©e sur lâ€™archer Ã  portÃ©e. Validateur Ã  zÃ©ro problÃ¨me sur 48 dossiers, 189 contrÃ´les dâ€™animation et 77 des effets rÃ©ussis. Geste de rÃ©fÃ©rence validÃ©. Deux visÃ©es supplÃ©mentaires ajoutÃ©es et contrÃ´lÃ©es sur 18 tirs en mission 94 v0.235. La bÃ©nÃ©diction reste vÃ©rifiÃ©e Ã  +40 %. [Captures des trois visÃ©es](design/Visuels_Boutique_Pretre_Guerrier.md#trois-inclinaisons-de-tir). Le porteur a signalÃ© une troisiÃ¨me main sur la planche dâ€™essai Ã©cartÃ©e. Le contrÃ´le des 15 poses distinctes du lot c2d19e8 confirme deux bras et deux mains dans toutes les vues. Le porteur a validÃ© le rÃ©sultat du contrÃ´le. Les fichiers du lot c2d19e8 sont ceux de lâ€™essai rejouÃ© en v0.235. [ContrÃ´le des poses](design/essais/gestes_combat/pretre_guerrier/Controle_toutes_les_poses.png).

**21 novembre â€” Ã‰claireur-observateur, type 31.** Signal au fanion Ã  0,32 s. Le porteur a retenu le geste et demandÃ© davantage de fluiditÃ©. Le recalage de la tÃªte, du buste et des deux appuis rÃ©duit les dÃ©placements involontaires. Deux poses intermÃ©diaires de plus au passage du fanion prÃ¨s de la verticale. 16 dessins distincts sur 28 images, signal maintenu Ã  0,32 s. AprÃ¨s retour du porteur, le pointage reste visible 0,288 s et la capture montre un cycle complet aux deux vitesses. Dix marquages en mission 94 v0.233, dans les deux sens Ã  Ã—1 et Ã—2 avec pause. 48 dossiers valides, 189 contrÃ´les dâ€™animation et 77 des effets rÃ©ussis. [Capture et repÃ¨res](design/Visuels_Boutique_Observateur.md#signal-au-fanion). Geste validÃ© par le porteur. Lot 88784cf prÃªt Ã  intÃ©grer par Claude Code.

**21 novembre â€” Mage de givre, type 30.** Essai en huit dessins entiers, formation et dÃ©part du mÃªme Ã©clat Ã  0,36 s. Dix tirs en mission 94 v0.233 dans les deux sens Ã  Ã—1 et Ã—2 avec pause. Le ralentissement est appliquÃ© dans la simulation. 47 dossiers valides, 188 contrÃ´les dâ€™animation et 77 des effets rÃ©ussis. Le porteur a validÃ© le geste de rÃ©fÃ©rence. Deux visÃ©es ajoutÃ©es, âˆ’32Â° et +22Â°. 18 tirs sur les missions 93 et 94, pause et ralentissement vÃ©rifiÃ©s. [Captures des trois visÃ©es](design/Visuels_Boutique_Mage_Givre.md#trois-inclinaisons-de-tir). Le porteur a donnÃ© son feu vert pour poursuivre. Lot 43b95a7 prÃªt Ã  intÃ©grer.

**21 novembre â€” Sarbacane gobeline, type 29.** Le porteur a retenu le geste presque horizontal. Deux angles ajoutÃ©s, environ âˆ’22Â° et +16Â°. 18 tirs en mission 94 v0.233, des deux cÃ´tÃ©s Ã  Ã—1 et Ã—2 avec pause. Validateur Ã  zÃ©ro problÃ¨me sur 46 dossiers, 187 contrÃ´les dâ€™animation et 77 des effets rÃ©ussis. [Captures des trois visÃ©es](design/Visuels_Boutique_Sarbacane.md#trois-inclinaisons-de-tir). Le porteur a donnÃ© son feu vert pour poursuivre. Lot 112ffcd prÃªt Ã  intÃ©grer.

**21 novembre â€” Lanceur de masse orc, type 28.** Le porteur a retenu la direction des six poses entiÃ¨res et a demandÃ© plus de poses intermÃ©diaires. Six dessins sâ€™ajoutent aux six originaux. La main sâ€™ouvre Ã  0,56 s et les bottes restent alignÃ©es. La pose qui prÃ©cÃ¨de le lÃ¢cher ne dure plus quâ€™une image aprÃ¨s le retour du porteur sur la cadence. AprÃ¨s le signalement dâ€™un clignotement, la palette du cuir et du tissu de la pose masse levÃ©e a Ã©tÃ© harmonisÃ©e. Angle neutre retenu par le porteur, dÃ©clinÃ© Ã  âˆ’12Â°, +12Â°, +24Â° et +36Â°. 20 tirs en mission 94 v0.233, dans les deux sens Ã  Ã—1 et Ã—2 avec pause. ZÃ©ro problÃ¨me sur 45 dossiers, 186 contrÃ´les dâ€™animation et 77 des effets rÃ©ussis. [Captures](design/Visuels_Boutique_Lanceur_Masse.md#cinq-inclinaisons-en-poses-entiÃ¨res). Les cinq inclinaisons sont validÃ©es pour cette version. Lot visuel 5238ec8 prÃªt Ã  intÃ©grer par Claude Code.

**17 novembre â€” Lanceur double troll, type 27.** Deux bras alternÃ©s, trois inclinaisons par bras et une hache lancÃ©e Ã  0,48 s. Huit tirs en mission 94 v0.226, Ã  gauche et Ã  droite, Ã—1 et Ã—2, avec pause. ZÃ©ro problÃ¨me sur 43 dossiers, 184 contrÃ´les dâ€™animation et 77 contrÃ´les des effets rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Lanceur_Double.md#deux-bras-alternÃ©s). Retour favorable du porteur le 17 novembre 2026 (Â« ok pas mal Â»). Lot `b779d4d` prÃªt pour lâ€™intÃ©gration.

**17 novembre â€” Hache en chaÃ®ne, type 26.** Cinq inclinaisons, geste depuis la hanche et dÃ©part Ã  0,52 s. Hache Ã  deux lobes rÃ©utilisÃ©e pour les ricochets dans lâ€™ordre des impacts. Dix tirs sur la mission 94 v0.226 Ã  Ã—1 et Ã—2, dans les deux sens, avec pause. Trois ricochets vÃ©rifiÃ©s au premier tir des quatre scÃ©narios. 42 dossiers valides et 183 contrÃ´les de bibliothÃ¨que rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Hache_En_Chaine.md#lancer-de-la-hache-et-ricochets). Lot `f0b6867` validÃ© par le porteur le 17 novembre 2026, Ã  intÃ©grer par Claude.

**16 novembre â€” Fronde elfe, type 25.** Rotation au-dessus de la tÃªte, lÃ¢cher Ã  0,40 s et accompagnement avec la poche vide. Cinq inclinaisons. Dix tirs en mission 94 v0.226, dans les deux sens Ã  Ã—1 et Ã—2, avec pause. Validateur sans problÃ¨me sur 41 dossiers et 182 contrÃ´les de bibliothÃ¨que rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Fronde.md#rotation-et-lÃ¢cher-du-galet). Lot `a683912` validÃ© par le porteur le 16 novembre 2026, Ã  intÃ©grer par Claude.

**16 novembre â€” ArbalÃ¨te lourde, type 24.** VisÃ©e Ã  genou, recul dans lâ€™Ã©paule et six inclinaisons. DÃ©part du carreau Ã  0,44 s. Six tirs en mission 94 v0.226, dont un Ã  bout portant, vÃ©rifiÃ©s Ã  Ã—1 et Ã—2 avec pause. Validateur sans problÃ¨me sur 40 dossiers et 181 contrÃ´les de bibliothÃ¨que rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Arbalete_Lourde.md#tir-Ã -genou-et-recul). Lot `aa7462b` validÃ© par le porteur le 16 novembre 2026, Ã  intÃ©grer par Claude.

**16 novembre â€” Archer double, type 23.** Prise au carquois, relevÃ© de lâ€™arc ivoire et dÃ©part de la flÃ¨che Ã  0,60 s. Cinq inclinaisons, appuis fixes. Six tirs en mission 94 v0.223 Ã  Ã—1 et Ã—2, dans les deux sens, avec pause. Validateur sans problÃ¨me sur 39 dossiers, 180 contrÃ´les rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Archer_Double.md#prise-au-carquois-et-tir). Lot `226ec17` validÃ© par le porteur le 16 novembre 2026, Ã  intÃ©grer par Claude.

**16 novembre â€” Veilleur des cendres, type 16.** Lancer bas avec transfert dâ€™appui et trois inclinaisons, longue-vue Ã  la ceinture. Hachette lÃ¢chÃ©e Ã  0,36 s depuis la main, rotation sur un trajet rectiligne. Six tirs sur la mission 94 Ã  Ã—1 et Ã—2, des deux cÃ´tÃ©s et avec pause. 38 dossiers valides et 179 contrÃ´les rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Guetteurs.md#lancer-du-veilleur-des-cendres). Lot `1779fe3` validÃ© par le porteur le 16 novembre 2026, Ã  intÃ©grer par Claude.

**16 novembre â€” Mage de la foudre, type 22.** Charge bleu pÃ¢le entre les mains, transfert de poids et trois inclinaisons. DÃ©charge depuis la main Ã  0,32 s avec chaÃ®ne vers les cibles touchÃ©es. Six tirs Ã  Ã—1 et Ã—2 dans les deux sens sur la mission 94, avec pause. 37 dossiers valides et 178 contrÃ´les rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Mage_Foudre.md#charge-et-Ã©clair-en-chaÃ®ne). Lot `e90fd72` validÃ© par le porteur, Ã  intÃ©grer par Claude.

**16 novembre â€” BrÃ»leur de cendres, type 21.** PoussÃ©e Ã  deux mains et balancement retardÃ© du brasero. Trois inclinaisons et braise partie de la grille Ã  0,336 s. Vues gauche et droite, Ã—1 et Ã—2, pause, brÃ»lure Ã  lâ€™impact et dÃ©gÃ¢ts pÃ©riodiques vÃ©rifiÃ©s sur la mission 94. 36 dossiers valides et 177 contrÃ´les de bibliothÃ¨que rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Bruleur.md#poussÃ©e-du-brasero). Lot `9eb30c2` validÃ© par le porteur, Ã  intÃ©grer par Claude.

**16 novembre â€” Lance-Ã©pieu orc, type 20.** Estoc Ã  deux mains, transfert de poids et sept variations dâ€™angle et de distance. Contact visuel Ã  0,28 s depuis la pointe de la planche. Six coups contrÃ´lÃ©s Ã  Ã—1 et Ã—2, vers la gauche et la droite, en mission 94 v0.223 avec pause. 35 dossiers valides et 176 contrÃ´les de bibliothÃ¨que rÃ©ussis. [Fiche et vidÃ©o](design/Visuels_Boutique_Lance_Epieu.md#estoc-Ã -deux-mains). Lot `a151adb` validÃ© par le porteur, Ã  intÃ©grer par Claude.

**16 novembre â€” Catapulte gobeline, type 19.** Essai Ã  bras pivotant avec garde vers la route la plus proche et tir orientÃ© vers la cible. Les deux vues diagonales du chÃ¢ssis ont Ã©tÃ© reconstruites en volume aprÃ¨s le retour du porteur. Trois vues, 24 poses par tir et lÃ¢cher Ã  0,50 s. Orientation prÃ©cÃ©dente inversÃ©e dÃ¨s la garde dans les six planches. En E4, servant Ã  gauche. Lâ€™engin complet et le repÃ¨re utilisent la mÃªme direction au rendu. Le bras dÃ©passe le pivot vers la cible avant le lÃ¢cher et la pierre suit la tangente du mouvement. Six tirs sur la mission 94, quatre diagonales Ã  Ã—1 et deux Ã  Ã—2, avec deux impacts secondaires par tir et pause contrÃ´lÃ©e. Validateur sans problÃ¨me et 176 contrÃ´les rÃ©ussis. [Visualisation et repÃ¨res](design/Visuels_Boutique_Catapulte.md#tir-avec-bras-sur-pivot). Le porteur valide le lot `c71b7b3` aprÃ¨s comparaison des quatre diagonales. IntÃ©gration Ã  faire par Claude.

**16 novembre â€” Grenadier gobelin, type 9.** Retour favorable du porteur sur `db3d428`, Ã  intÃ©grer par Claude. Lancer court avec mouvement du buste, suivi du bras et recharge Ã  la ceinture. LÃ¢cher Ã  0,42 s avec sprite assorti. Copie v0.220, mission 94, six tirs dans les deux sens Ã  Ã—1 et Ã—2 avec pause. Validateur sans problÃ¨me et 175 contrÃ´les de bibliothÃ¨que rÃ©ussis. [Animation et repÃ¨res](design/Visuels_Gestes_Combat.md#lancer-du-grenadier-gobelin).

**16 novembre â€” Sentinelle elfe, type 10.** Le porteur approuve le geste de tir et la reprise des appuis et du buste. IntÃ©gration du lot `b9aecf9` Ã  faire par Claude. Trois inclinaisons sur 0,92 s, lÃ¢cher Ã  0,52 s, flÃ¨che rectiligne. Cinq tirs avec pose contrÃ´lÃ©e Ã  temps figÃ© dans les deux sens Ã  Ã—1 et Ã—2 sur la mission 94, copie v0.220. Validateur sans problÃ¨me et 174 contrÃ´les de bibliothÃ¨que rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Guetteurs.md#tir-de-la-sentinelle-elfe).

**15 novembre â€” Chaman orc.** Le porteur valide le geste et accueille favorablement le gabarit corrigÃ© (`59be9cd`). Variante de 28 images Ã  intÃ©grer avec la synchronisation du sort. Garde identique pixel pour pixel. Captures Ã  taille native Ã  Ã—1 et Ã—2 sur copie v0.208 et Ã  temps figÃ©. Ã‰clair calÃ© sur la poussÃ©e du bÃ¢ton, anneau de malÃ©diction Ã  synchroniser cÃ´tÃ© rendu. Validateur : 25 dossiers, 0 problÃ¨me. BibliothÃ¨que : 157 contrÃ´les rÃ©ussis. [Fiche et boucle](design/Visuels_Chaman_Incantation.md).

**15 novembre â€” Sapeur gobelin.** Le porteur valide le lancer retravaillÃ© comme rÃ©fÃ©rence de qualitÃ© pour les autres unitÃ©s. ContrÃ´lÃ© sur copie v0.208 avec un dÃ©calage visuel de 0,12 s. La planche et la synchronisation du projectile doivent Ãªtre intÃ©grÃ©es ensemble par Claude. Validateur : 24 dossiers, 0 problÃ¨me. BibliothÃ¨que : 156 contrÃ´les rÃ©ussis. [Fiche et boucle](design/Visuels_Sapeur_Lancer.md).

**15 novembre â€” Marche des attaquants.** Le porteur juge les appuis resserrÃ©s du Capitaine orc Â« bien mieux Â». Les quatre planches du lot `9fe2608` sont retenues pour le prototype. Les 96 poses sont cadrÃ©es et les axes des jambes restent distincts. ContrÃ´le sur la mission 62 Ã  Ã—1 et Ã—2, y compris Ã  distance figÃ©e, dans la copie v0.208. Tests du rendu ennemi (213) et de la bibliothÃ¨que (157) au vert. Claude peut brancher le lot avec changement direct de vue aux virages et conservation de la phase. Les poses intermÃ©diaires de virage restent Ã  produire. [Cadrage](design/Visuels_Orientation_Attaquants.md).

**15 novembre â€” Orientation des dÃ©fenseurs.** Le porteur demande une garde tournÃ©e vers la route la plus proche. Essai local v0.216 sur 24 emplacements (missions 1 et 94, deux factions), prioritÃ© Ã  la cible en combat. PrÃ©sentation dÃ©fenseurs : 63 contrÃ´les. Branchement Ã  faire par Claude. [Fiche](design/Visuels_Orientation_Defenseurs.md).

**15 novembre â€” Boutique.** Le porteur fixe le plafond Ã  20 unitÃ©s par faction et demande le retrait du Fantassin squelette (46) et du Tirailleur gnome (47). Les travaux artistiques de ces deux unitÃ©s sont arrÃªtÃ©s. Les dessins et lâ€™essai de frappe restent archivÃ©s dans les fiches de design. Le retrait du catalogue et la compatibilitÃ© des profils et rapports sont Ã  traiter par Claude.

**15 novembre â€” Capitaine orc.** Sprite fixe et marche Ã  quatre vues intÃ©grÃ©s. Le porteur retient un signal bref pour lâ€™Ã©limination. Pour le Capitaine, flexion et fondu, huit poses en 0,25 s cÃ´tÃ© sud-est. ComparÃ©e Ã  la chute de 0,82 s en mission 94, Ã  Ã—1 et Ã—2, avec trois Ã©liminations simultanÃ©es, cinq survivants et temps figÃ©. Validateur : 26 dossiers, 0 problÃ¨me. BibliothÃ¨que : 167 contrÃ´les. Le rendu commun reste Ã  intÃ©grer par Claude. [Fiche](design/Visuels_Garnison.md#signal-bref-dÃ©limination).

**LisibilitÃ© plateau, deux camps et neutres.** 46 dÃ©fenseurs et 19 identitÃ©s dâ€™attaquants capturÃ©s Ã  taille native sur copie v0.202. Mipmaps testÃ©es sur les dÃ©fenseurs et les planches des attaquants, 33 cadrages de boutique Ã  transfÃ©rer. Claude doit mettre Ã  jour le test et vÃ©rifier les textures exportÃ©es. Le Capitaine orc partage encore la silhouette du Chef de guerre. [Audit et preuves](design/Visuels_Lisibilite_Plateau.md).

**Chef de guerre vÃ©tÃ©ran, type 45.** Visuel fixe bien accueilli par le porteur. Portrait, dÃ©blocage, recrutement et premier lancer de hache vÃ©rifiÃ©s sur copie v0.202. 186 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. DerniÃ¨re illustration fixe du catalogue de boutique. [Fiche](design/Visuels_Boutique_Chef_Guerre_Veteran.md).

**Gobelin des braises, type 44.** Nom de remplacement proposÃ© aprÃ¨s le retour du porteur sur Â« Gobelin kamikaze Â». Visuel fixe validÃ© par le porteur le 14 novembre 2026 (`dda92de`), prÃªt Ã  intÃ©grer. Copie v0.202 : portrait, dÃ©blocage, recrutement et premiÃ¨re volatilitÃ© vÃ©rifiÃ©s Ã  Ã—1 et Ã—2. 181 contrÃ´les dâ€™illustration et 49 du lot 4 rÃ©ussis. Geste Ã  animer et effet dâ€™explosion Ã  brancher avec le mÃªme Ã©vÃ©nement que pour lâ€™Alchimiste. [Fiche](design/Visuels_Boutique_Gobelin_Kamikaze.md).

**Poseur de mines, type 42.** Visuel fixe validÃ© par le porteur (`471ebcc`). Copie v0.202 : portrait, dÃ©blocage, recrutement et premier lancer vÃ©rifiÃ©s. 176 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. Sprite et disque prÃªts pour lâ€™intÃ©gration. LÃ¢cher et retour Ã  la caisse Ã  animer. [Fiche](design/Visuels_Boutique_Poseur_Mines.md).

**Baliste de guerre, type 43.** Proposition avec servant squelette bien accueillie. Copie v0.201 : portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s. 171 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. Tir et rechargement Ã  animer. [Fiche](design/Visuels_Boutique_Baliste_Guerre.md).

**Pillard gobelin, type 41.** Visuel fixe bien accueilli. Copie v0.201 : portrait, dÃ©blocage, recrutement et premier pillage vÃ©rifiÃ©s. 166 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. LÃ¢cher Ã  animer. Le porteur propose de reprÃ©senter les morts-vivants de la Horde par un squelette jouable. Piste artistique : servant de la Baliste de guerre. [Fiche](design/Visuels_Boutique_Pillard_Gobelin.md).

**VÃ©tÃ©ran royal, type 40.** Proposition masculine bien accueillie par le porteur. Copie v0.201 : portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s. 161 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. Sprite Ã  intÃ©grer et geste de tir Ã  animer. [Fiche](design/Visuels_Boutique_Veteran_Royal.md).

**Alchimiste, type 39.** TroisiÃ¨me proposition, gnome aux boucles cuivrÃ©es, mieux accueillie par le porteur. Copie v0.200 : portrait, dÃ©blocage, recrutement, premier lancer et Ã©toile de volatilitÃ© vÃ©rifiÃ©s. 141 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. Le rendu de lâ€™explosion Ã  la mort reste Ã  brancher et vÃ©rifier. [Fiche](design/Visuels_Boutique_Alchimiste.md).

**Balliste royale, type 38.** Visuel fixe et servant gnome validÃ©s. Portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s sur copie v0.200. 136 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. Sprite et carreau Ã  intÃ©grer, dÃ©part et rechargement Ã  animer. [Fiche](design/Visuels_Boutique_Balliste_Royale.md).

**PiÃ©geur nain, type 37.** Visuel fixe validÃ©. Portrait, dÃ©blocage, recrutement et premier lancer vÃ©rifiÃ©s sur copie v0.200. 131 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. Sprite et cartouche Ã  intÃ©grer, lÃ¢cher Ã  animer. Le porteur ouvre aussi la recherche dâ€™une nouvelle race pour la Horde. [Fiche](design/Visuels_Boutique_Piegeur_Nain.md).

**Marchand mercenaire, type 36.** Visuel fixe validÃ© le 14 novembre 2026 (`88289fc`), prÃªt Ã  intÃ©grer. Copie v0.199 : portrait, dÃ©blocage, recrutement, premier tir et piÃ¨ces de pillage au-dessus de la cible vÃ©rifiÃ©s. 131 contrÃ´les dâ€™illustrations et 49 du lot 4 rÃ©ussis. Animation du lÃ¢cher Ã  produire. [Fiche](design/Visuels_Boutique_Marchand_Mercenaire.md).

**Ancien des tribus, type 35.** Visuel fixe validÃ©. Sur copie v0.199, portrait, dÃ©blocage, recrutement, premier tir et repÃ¨re dâ€™aura au pied du seul alliÃ© proche vÃ©rifiÃ©s. 126 contrÃ´les dâ€™illustrations et 41 contrÃ´les du lot 3 rÃ©ussis. Sprite, onde et aura Ã  intÃ©grer. Geste Ã  animer, libellÃ© de famille Ã  corriger. [Fiche](design/Visuels_Boutique_Ancien_Tribus.md).

**Totem de guerre, type 34.** Visuel fixe validÃ©. Sur copie v0.199, portrait, dÃ©blocage, recrutement et premier marquage vÃ©rifiÃ©s. 121 contrÃ´les dâ€™illustrations et 41 contrÃ´les du lot 3 rÃ©ussis. Sprite et repÃ¨re Ã  intÃ©grer. LibellÃ© de rebonds Ã  corriger. [Fiche](design/Visuels_Boutique_Totem_Guerre.md).

**Chaman des marais, type 33.** Visuel fixe validÃ©. Copie v0.199 : portrait, dÃ©blocage, recrutement et repÃ¨re au sol lors du premier ralentissement vÃ©rifiÃ©s. 116 contrÃ´les dâ€™illustrations et 41 contrÃ´les du lot 3 rÃ©ussis. Sprite et repÃ¨re Ã  intÃ©grer, dÃ©part de la volute Ã  animer. Le porteur a rappelÃ© que lâ€™Alliance comprend des gnomes, dÃ©sormais inscrits dans la file visuelle. [Fiche](design/Visuels_Boutique_Chaman_Marais.md).

**PrÃªtre guerrier, type 32.** Visuel fixe validÃ©. Copie v0.199 : portrait, dÃ©blocage, recrutement, premier tir et repÃ¨re dâ€™aura au pied du seul Archer proche vÃ©rifiÃ©s. 111 contrÃ´les dâ€™illustrations et 41 contrÃ´les du lot 3 rÃ©ussis. Sprite et repÃ¨re Ã  intÃ©grer, libellÃ© de combat Ã  corriger et geste de tir Ã  animer. [Fiche](design/Visuels_Boutique_Pretre_Guerrier.md).

**Ã‰claireur-observateur, type 31.** Visuel fixe validÃ©. Portrait, dÃ©blocage, recrutement et affichage de la premiÃ¨re marque vÃ©rifiÃ©s sur copie v0.199. 106 contrÃ´les dâ€™illustrations rÃ©ussis. Sprite et repÃ¨re Ã  intÃ©grer, pose de repos et transition Ã  produire. [Fiche](design/Visuels_Boutique_Observateur.md).

**Mage de givre, type 30.** Visuel fixe bien accueilli par le porteur. Comparatif Ã  E2, portrait, dÃ©blocage, recrutement et premier tir avec Ã©clat cyan vÃ©rifiÃ©s sur copie v0.198. 121 contrÃ´les dâ€™illustrations rÃ©ussis. IntÃ©gration et animation du lÃ¢cher Ã  suivre. [Fiche](design/Visuels_Boutique_Mage_Givre.md).

**Sarbacane gobeline, type 29.** Visuel fixe validÃ© par le porteur le 14 novembre 2026 (`0230eef`), prÃªt Ã  intÃ©grer. Comparatif Ã  E2, portrait, dÃ©blocage, recrutement et premier tir avec un dard dâ€™essai vÃ©rifiÃ©s sur copie v0.198. 116 contrÃ´les dâ€™illustrations rÃ©ussis. [Fiche](design/Visuels_Boutique_Sarbacane.md).

**Lanceur de masse orc, type 28.** Visuel fixe validÃ©. Portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s sur copie v0.198. 111 contrÃ´les dâ€™illustrations rÃ©ussis. Sprite Ã  intÃ©grer. Projectile et geste de lÃ¢cher Ã  rÃ©aliser. [Fiche](design/Visuels_Boutique_Lanceur_Masse.md).

**Lanceur double troll, type 27.** Visuel fixe validÃ©. Comparatif Ã  E2 et contrÃ´le du portrait, du dÃ©blocage, du recrutement et du premier tir sur copie v0.198. 106 contrÃ´les dâ€™illustrations rÃ©ussis. Sprite Ã  intÃ©grer. Alternance des bras et raccords de lÃ¢cher Ã  animer. [Fiche](design/Visuels_Boutique_Lanceur_Double.md).

**Hache en chaÃ®ne, type 26.** Visuel fixe bien accueilli par le porteur. Portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s sur copie v0.198, 101 contrÃ´les dâ€™illustrations rÃ©ussis. Sprite Ã  intÃ©grer. LÃ¢cher, projectile Ã  deux lobes et reprÃ©sentation des rebonds Ã  produire. [Fiche](design/Visuels_Boutique_Hache_En_Chaine.md).

**Fronde elfe, type 25.** Proposition illustrÃ©e et comparÃ©e Ã  lâ€™Archer elfe et Ã  lâ€™Archer double sur le plateau. Copie v0.197 : portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s, 100 contrÃ´les dâ€™illustrations rÃ©ussis. Visuel fixe validÃ© par le porteur le 14 novembre 2026 et prÃªt Ã  intÃ©grer (`37a409a`). Le raccord entre la poche et le galet reste Ã  animer. [Fiche](design/Visuels_Boutique_Fronde.md).

**Effets de boutique.** Six repÃ¨res transparents pour les cinq effets et lâ€™explosion de volatilitÃ©. LisibilitÃ© comparÃ©e sur une maquette Ã  taille rÃ©elle avec trois statuts simultanÃ©s. Branchement et contrÃ´le en combat Ã  faire. [Fiche](design/Visuels_Effets_Boutique.md).

**Piquier, premier essai animÃ©.** Extension Ã  deux mains puis retour Ã  la garde. TestÃ© sur copie v0.197 depuis E1 et E2 Ã  Ã—1 et Ã—2, avec arrÃªt simulÃ©. Validateur Ã  zÃ©ro problÃ¨me sur 25 dossiers et 157 contrÃ´les de bibliothÃ¨que rÃ©ussis. La pointe suit le cÃ´tÃ© de la cible avec un angle fixe. Ã‰tude en attente d'avis du porteur. [Essai](design/Visuels_Boutique_Piquier.md#premier-essai-animÃ©).

**Catapulte, deuxiÃ¨me essai animÃ©.** Retour progressif de la cuillÃ¨re, 20 images sur 0,8 s. Essai sur copie v0.197 au GuÃ©, E1 vers la gauche et E2 vers la droite Ã  Ã—1 et Ã—2. ArrÃªt de simulation vÃ©rifiÃ© sur les quatre captures. ZÃ©ro problÃ¨me sur 24 dossiers et 156 contrÃ´les de bibliothÃ¨que rÃ©ussis. Animation conservÃ©e dans les Ã©tudes, en attente de validation du porteur. [Essai](design/Visuels_Boutique_Catapulte.md#deuxiÃ¨me-essai--retour-de-la-cuillÃ¨re).

**ArbalÃ¨te lourde, type 24.** Visuel approuvÃ© par le porteur (`a19a744`). Portrait, recrutement et premier tir vÃ©rifiÃ©s sur copie v0.197, avec 95 contrÃ´les rÃ©ussis lors de la livraison du sprite. IntÃ©gration Ã  suivre. [Fiche](design/Visuels_Boutique_Arbalete_Lourde.md).

**Revue des gestes dâ€™attaque.** AprÃ¨s le retour du porteur, revue des types 0 Ã  24 face au catalogue, au modÃ¨le et au rendu v0.197. Le document prÃ©cise les appuis, prises, lÃ¢chers et effets pour chacun. Deux poses dâ€™Ã©tude ont Ã©tÃ© dessinÃ©es pour le Piquier et la Catapulte et comparÃ©es Ã  lâ€™Ã©chelle du plateau. Les deux unitÃ©s ont depuis fait l'objet d'essais animÃ©s en jeu. [Revue et comparatif](design/Visuels_Gestes_Combat.md).

**Archer double, type 23.** Apparence bien accueillie par le porteur. Variante dâ€™attente avec arc ivoire abaissÃ© et main au carquois prÃ©sentÃ©e en comparaison sur le plateau. Copie v0.197 : portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s, 90 contrÃ´les dâ€™illustrations rÃ©ussis. [Fiche](design/Visuels_Boutique_Archer_Double.md).

**Mage de la foudre, type 22.** Visuel approuvÃ© par le porteur. Portrait, recrutement et premier tir vÃ©rifiÃ©s sur copie v0.197, 85 contrÃ´les dâ€™illustrations rÃ©ussis. Sprite et rendu de lâ€™Ã©clair en chaÃ®ne Ã  brancher. [Fiche et comparatif](design/Visuels_Boutique_Mage_Foudre.md).

**BrÃ»leur de cendres, type 21.** Apparence au brasero approuvÃ©e par le porteur. Portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s sur copie v0.197, avec 80 contrÃ´les dâ€™illustrations rÃ©ussis. La fiche dÃ©crit une proposition dâ€™animation qui relie appuis, poids du brasero et dÃ©part de la braise. Sprite et rendu du tir Ã  intÃ©grer. [Fiche](design/Visuels_Boutique_Bruleur.md).

**Lance-Ã©pieu orc, type 20.** Visuel validÃ© par le porteur. Comparaison avec le piquier et le javelinier au mÃªme emplacement. Portrait, recrutement et premiÃ¨re attaque vÃ©rifiÃ©s sur copie v0.197, avec 75 contrÃ´les dâ€™illustrations rÃ©ussis. Sprite et rendu du coup dâ€™Ã©pieu Ã  brancher. [Fiche](design/Visuels_Boutique_Lance_Epieu.md).

**Catapulte gobeline, type 19.** Visuel validÃ© par le porteur le 14 novembre 2026 (`9b62adf`). Portrait, dÃ©blocage, recrutement et premier tir vÃ©rifiÃ©s sur copie v0.197, 70 contrÃ´les dâ€™illustrations rÃ©ussis. Sprite et projectile de pierre Ã  intÃ©grer. [Fiche](design/Visuels_Boutique_Catapulte.md).

**Lance-Ã©clats gobelin, type 18.** Visuel fixe validÃ© le 14 novembre. Lancer du cristal validÃ© par le porteur aprÃ¨s correction de la trajectoire. Lot `ad201ec` Ã  intÃ©grer par Claude. Cinq angles sur 0,20 s, lÃ¢cher Ã  0,1125 s avec projectile assorti. Trajet rectiligne et orientation fixe du cristal aprÃ¨s le retour du porteur sur le tir rapprochÃ© Ã  droite. ContrÃ´le en combat dans les deux sens Ã  Ã—1 et Ã—2, avec pause. Validateur sans problÃ¨me et 174 contrÃ´les de rÃ©gression rÃ©ussis. [Fiche et capture](design/Visuels_Boutique_Lance_Eclats.md#lancer-du-cristal).

**16 novembre â€” Pyromancien humain, type 15.** Le porteur valide le geste avec une rotation du buste rÃ©duite dâ€™environ 16Â° Ã  5Â°. Lot `788c066` prÃªt Ã  intÃ©grer. Trois inclinaisons, 20 poses sur 0,64 s et projectile Ã  0,288 s, avec les mÃªmes centres de dÃ©part. Mission 94, copie v0.219, tirs Ã  Ã—1 et Ã—2 et Ã  temps figÃ©. Validateur : 32 dossiers, 0 problÃ¨me. BibliothÃ¨que : 173 contrÃ´les. [Fiche et captures](design/Visuels_Boutique_Pyromancien.md#incantation-et-dÃ©part-de-la-flamme).

**Piquier humain, type 14.** Estoc Ã  deux mains validÃ© par le porteur le 15 novembre. Lot `9a7d3d8` prÃªt Ã  intÃ©grer. 20 poses sur 0,64 s par angle, contact Ã  0,256 s. VÃ©rifiÃ© dans les deux sens sur la mission 94 Ã  Ã—1, Ã—2 et Ã  temps figÃ©. Validateur : 31 dossiers, 0 problÃ¨me. BibliothÃ¨que : 172 contrÃ´les. [Fiche et captures](design/Visuels_Boutique_Piquier.md#estoc-avec-prise-Ã -deux-mains).

**Bombardier nain, type 13.** Le porteur donne un retour favorable au recul et Ã  la remise en batterie. Lot `4ef598e` retenu pour intÃ©gration. 20 poses sur 0,64 s, dÃ©part du boulet Ã  0,160 s. Mission 94, tirs rÃ©els dans les deux sens Ã  Ã—1 et Ã—2 et Ã  temps figÃ©. Validateur : 30 dossiers, 0 problÃ¨me. BibliothÃ¨que : 171 contrÃ´les. [Fiche et captures](design/Visuels_Boutique_Bombardier.md#tir-recul-et-remise-en-batterie).

**ArquebusiÃ¨re naine, type 12.** Visuel fixe intÃ©grÃ©. Retour favorable du porteur sur le recul et le retour en joue, 12 poses sur 0,18 s et planche de repos. Le bout du canon est calÃ© Ã  0,045 s. Captures au GuÃ© en E1 et E2, Ã  Ã—1 et Ã—2, y compris Ã  temps figÃ©. Validateur : 27 dossiers, 0 problÃ¨me. BibliothÃ¨que : 168 contrÃ´les. [Fiche et aperÃ§us](design/Visuels_Boutique_Arquebusiere.md#tir-et-retour-en-joue).

**Veilleur des cendres, type 16.** Le porteur a validÃ© le portrait au guet et la pose de plateau accroupie (`8f328e0`, 14 novembre 2026). Copie v0.197 : rendu en boutique contrÃ´lÃ©, 40 contrÃ´les dâ€™illustrations rÃ©ussis et six passages jusquâ€™au premier tir. Les deux poses sont prÃªtes Ã  brancher. [Comparatif](design/essais/boutique_guetteurs/Troll_haches_javelinier_veilleur.jpg).

**Lanceur de javeline troll, type 17.** Le porteur juge le lancer retravaillÃ© Â« bien mieux Â». Le lot `7e715d8` est retenu pour intÃ©gration, avec transfert de poids, talon arriÃ¨re qui se lÃ¨ve et accompagnement aprÃ¨s le lÃ¢cher. Trois inclinaisons, 20 poses sur 0,64 s, projectile Ã  0,288 s. VÃ©rification Ã  Ã—1, Ã—2 et Ã  temps figÃ© dans les deux sens sur la mission 94. Validateur : 29 dossiers, 0 problÃ¨me. BibliothÃ¨que : 170 contrÃ´les. [Fiche](design/Visuels_Boutique_Guetteurs.md#lancer-du-javelinier-troll).

**Sentinelle et javelinier.** Le porteur a validÃ© la sentinelle (`3e15175`) et le javelinier redessinÃ© (`53ef317`) le 14 novembre. Portrait au guet et sprite de garde de la sentinelle, ainsi que visuel du javelinier avec javeline basse, pan ocre et peau mauve, prÃªts Ã  brancher. Copie dâ€™essai v0.197 : 40 contrÃ´les dâ€™illustrations rÃ©ussis et six passages jusquâ€™au premier tir, dont les deux unitÃ©s de base de rÃ©fÃ©rence. [Comparatif des trolls](design/essais/boutique_guetteurs/Troll_haches_javelinier_veilleur.jpg).

**Tireur dâ€™Ã©lite elfe, type 11.** Le porteur valide le geste et la visÃ©e inclinÃ©e du lot `a2cdab9`, avec sept angles, un dÃ©part dans lâ€™axe de la flÃ¨che et une garde commune. Les essais en jeu couvrent +16Â° Ã  droite et âˆ’8Â° Ã  gauche, Ã  Ã—1, Ã—2 et Ã  temps figÃ© sur la mission 94. Le branchement de la visÃ©e est Ã  faire par Claude. Validateur : 28 dossiers, 0 problÃ¨me. BibliothÃ¨que : 169 contrÃ´les. PrÃ©sentation : 63 contrÃ´les. [Fiche](design/Visuels_Boutique_Guetteurs.md#tir-du-tireur-dÃ©lite-elfe).

**NÃ©cropole 191â€“200 et Revenant.** Cinq placements par carte, trois planches de marche en combat et portrait livrÃ©. 26 passages en vague 4 dans les deux factions. Le validateur couvre 23 dossiers sans problÃ¨me. Sept suites ciblÃ©es passent (31 528 contrÃ´les Godot et 17 tests Python). Le portrait et la relÃ¨ve sont Ã  brancher par Claude Code. La planche de relÃ¨ve a un aperÃ§u isolÃ©. [Fiche](design/Visuels_Necropole.md#chapitre-20--missions-191-Ã -200).

**NÃ©cropole et terres maudites, missions 181â€“190.** Six piÃ¨ces, quatre variantes miroir et brume pÃ©riphÃ©rique. Cinq piÃ¨ces par carte et 26 passages en combat dans les deux factions. Le validateur couvre 22 dossiers sans problÃ¨me. Les trois suites ciblÃ©es passent (24 222 contrÃ´les Godot et 17 tests Python). PrÃªt pour intÃ©gration et avis visuel. Suite : missions 191â€“200 et Revenant. [Fiche](design/Visuels_Necropole.md).

**CÃ´tes et rÃ©cifs 171â€“180 et Brume marine.** Cinq piÃ¨ces par carte et deux planches `effect.seamist` sur le branchement `6b3d706`. 26 passages dans les deux factions, quatre Ã©tats par passage. Le validateur couvre 22 dossiers sans problÃ¨me. Six suites ciblÃ©es passent (30 569 contrÃ´les Godot et 17 tests Python). PrÃªt pour intÃ©gration et avis visuel. Suite : nÃ©cropole et terres maudites. [Fiche](design/Visuels_Cotes_Recifs.md#chapitre-18--missions-171-Ã -180).

**CÃ´tes et rÃ©cifs, missions 161â€“170.** Six piÃ¨ces et quatre variantes, cinq placements par carte et calque de falaises et dâ€™Ã©cume. 26 passages en combat dans les deux factions. Le validateur couvre 21 dossiers sans problÃ¨me. Les quatre suites ciblÃ©es passent (30 356 contrÃ´les Godot et 17 tests Python). PrÃªt pour intÃ©gration et avis visuel. Suite : missions 171â€“180 et Brume marine. [Fiche](design/Visuels_Cotes_Recifs.md).

**ÃŽles flottantes 151â€“160 et Aigle des cimes.** Cinq piÃ¨ces par carte et trois planches de vol. Vague 3 vÃ©rifiÃ©e dans les deux factions (26 passages, 24 poses et trois diagonales), validateur sans problÃ¨me et six suites ciblÃ©es au vert. Portrait statique livrÃ©, association dans le catalogue visuel Ã  faire par Claude Code. Suite de la file : cÃ´tes et rÃ©cifs. [AperÃ§u](design/Visuels_Iles_Flottantes.md#chapitre-16--missions-151-Ã -160).

**ÃŽles flottantes, missions 141â€“150.** Palette bleu ardoise, calque nuages et falaises, cinq piÃ¨ces par carte. 26 passages en combat dans les deux factions, dont 144, 148 et 150 Ã  Ã—1 et Ã—2. Validateur Ã  zÃ©ro problÃ¨me et quatre suites ciblÃ©es au vert (29 238 contrÃ´les Godot et 17 tests Python). PrÃªt pour intÃ©gration et avis visuel. Suite : habillage du chapitre 16 et Aigle des cimes. [Fiche](design/Visuels_Iles_Flottantes.md).

**Mines 131â€“140 et Ã©boulement.** Cinq piÃ¨ces par carte et deux planches `effect.rockfall` pour lâ€™avertissement et le blocage. ContrÃ´le de combat dans les deux factions, 26 passages pour le premier cycle et 12 contrÃ´les du second sur 131, 134 et 140. Validateur Ã  zÃ©ro problÃ¨me, six suites ciblÃ©es au vert (29 196 contrÃ´les Godot, 17 tests Python). PrÃªt pour intÃ©gration et avis visuel. [Fiche](design/Visuels_Biome_Mines.md#chapitre-14--missions-131-Ã -140).

**Marche de Gueule-de-Vase.** Trois planches de 24 poses synchronisÃ©es avec la distance. ContrÃ´le sur les sources de la v0.189 aux Eaux Mortes (vague 2), trois diagonales Ã  Ã—1 et Ã—2 dans les deux factions, pause Ã  Ã—1 et rÃ©gÃ©nÃ©ration dans lâ€™eau. Validateur sans problÃ¨me et cinq suites ciblÃ©es au vert. En attente de retour visuel. [AperÃ§u](design/Visuel_Gueule_de_Vase.md#marche-de-gueule-de-vase).

**Marche des deux boss et du capitaine humain.** Trois planches de 24 poses par unitÃ©. Appuis et armes contrÃ´lÃ©s aux CoulÃ©es FigÃ©es (vague 10, quatre diagonales) et Ã  La BrÃ¨che (vague 5, trois diagonales), Ã  Ã—1 et Ã—2, avec pause de contrÃ´le. Validateur Ã  zÃ©ro problÃ¨me et quatre suites ciblÃ©es au vert. En attente du retour visuel. [Boss](design/Visuels_Marche_Boss.md) Â· [Capitaine](design/Visuels_Garnison.md#marche-du-capitaine-humain).

**Marche du garde noir.** Trois planches de 24 poses sur `enemy.horde.guard`. Ã‰pÃ©e et bouclier gardent leur silhouette, le pan de cape accompagne le pas. Quatre diagonales Ã  Ã—1 et Ã—2 et pause vÃ©rifiÃ©es aux CoulÃ©es FigÃ©es, vague 7. Validateur et trois suites au vert (1 620 contrÃ´les Godot, 17 tests Python). En attente dâ€™un retour visuel. [AperÃ§u](design/Visuel_Garde_Noir.md).

**Marche du garde royal.** Trois planches de 24 poses sur `enemy.alliance.guard`. Ã‰pÃ©e et bouclier gardent leur forme, le cimier suit le pas. Quatre diagonales Ã  Ã—1 et Ã—2 et pause vÃ©rifiÃ©es aux CoulÃ©es FigÃ©es, vague 7. Validateur Ã  zÃ©ro problÃ¨me, trois suites ciblÃ©es au vert (1 619 contrÃ´les Godot, 17 tests Python). En attente du retour visuel du porteur. [AperÃ§u](design/Visuel_Garde_Royal.md).

**Souterrains et mines, missions 121â€“130.** Palette ardoise bleutÃ©e, calque de strates et cinq piÃ¨ces par carte dans `decor.json`. 26 passages en combat avec les deux factions, dont les missions 124, 127 et 130 Ã  Ã—1 et Ã—2. Les routes, les emplacements et les anneaux de portÃ©e restent lisibles. Les bassins du Lac Noir sont dÃ©coratifs. Trois suites ciblÃ©es au vert (22 632 contrÃ´les Godot, 17 tests Python). [Fiche et captures](design/Visuels_Biome_Mines.md).

**Marche du colosse troll.** Trois planches de 24 poses sur `enemy.horde.colossus`. Pas plus amples, Ã©paules et masse solidaires, transfert de poids Ã  lâ€™appui. Quatre diagonales Ã  Ã—1 et Ã—2 et pause vÃ©rifiÃ©es aux CoulÃ©es FigÃ©es (vague 6). Validateur et trois suites ciblÃ©es au vert (1 618 contrÃ´les Godot, 17 tests Python). En attente du retour visuel du porteur. [AperÃ§u](design/Visuel_Colosse_Troll.md).

**Marche du brise-remparts nain.** Trois planches de 24 poses sur `enemy.alliance.siegebreaker`, avec pas plus courts et balancement de la masse. Quatre diagonales, vitesses Ã—1 et Ã—2 et pause de contrÃ´le vÃ©rifiÃ©es sur Les CoulÃ©es FigÃ©es, vague 6. Validateur Ã  zÃ©ro problÃ¨me et trois suites ciblÃ©es au vert (1 617 contrÃ´les Godot, 17 tests Python). Attente du retour visuel du porteur. [AperÃ§u](design/Visuel_Brise_Remparts.md).

**Course de lâ€™Ã©claireur elfe.** Trois planches de 20 poses sur `enemy.alliance.scout`, contrÃ´lÃ©es sur les quatre diagonales Ã  Ã—1 et Ã—2. La pause de contrÃ´le fige le sprite. Validateur Ã  zÃ©ro problÃ¨me et sept suites ciblÃ©es au vert pour le lot elfe et tempÃªte (23 580 contrÃ´les Godot, 17 tests Python). Le porteur a donnÃ© un avis favorable Ã  lâ€™aperÃ§u du gobelin et demande de poursuivre. [AperÃ§u de lâ€™elfe](design/Visuel_Eclaireur_Elfe.md).

**TempÃªte de sable, contrÃ´le v0.182.** Lâ€™effet de la version publiÃ©e a Ã©tÃ© vÃ©rifiÃ© sur lâ€™export Windows (111 et 120) et sur les sources (40 passages, missions 111â€“120, deux factions et deux vitesses). TraÃ®nÃ©es plus lumineuses et voile renforcÃ© proposÃ©s dans deux PNG au mÃªme format. Les 40 passages ont Ã©tÃ© rejouÃ©s avec le nouveau contraste. Les cendres intÃ©grÃ©es ont Ã©tÃ© contrÃ´lÃ©es sur les six emplacements, Ã  Ã—1 et Ã—2 dans les deux factions. [Comparatif](design/Visuels_Biome_Desert.md#contraste-de-la-rafale-sur-la-v0182).

**Course de lâ€™Ã©claireur gobelin.** Le porteur trouve lâ€™aperÃ§u convaincant et souhaite poursuivre. Le test nÃ©gatif de Claude Code utilise dÃ©sormais `enemy.horde.inconnu` (`47eefa5`). Les trois planches sont installÃ©es dans les ressources dâ€™exÃ©cution et intÃ©grÃ©es sur `main` (`332c7f1`). [Fiche et captures](design/Visuel_Eclaireur_Gobelin.md).

**Marche du fantassin humain.** Trois planches de 20 poses vÃ©rifiÃ©es Ã  Ã—1 et Ã—2 sur les quatre diagonales. Le porteur trouve le rÃ©sultat Â« une bonne base Â» et le juge encore perfectible. Le lot `9999fa0` attend son feu vert avant intÃ©gration. [Fiche et capture](design/Visuel_Fantassin_Marche.md).

**Ã‰ruptions, dÃ©sactivation.** Les coins de lâ€™avertissement sont renforcÃ©s. La planche `effect.eruption/disabled` ajoute des cendres autour des bottes et une dissipation sur la fin des cinq secondes. ContrÃ´le sur les six emplacements, dans les deux factions Ã  Ã—1 et Ã—2. Le validateur et les trois suites ciblÃ©es passent (4 173 contrÃ´les Godot, 17 tests Python). La dÃ©sactivation est branchÃ©e dans la v0.182. [AperÃ§u et rÃ©glages](design/Avertissement_Eruptions.md#dÃ©sactivation-par-les-cendres).

**DÃ©sert et ruines, missions 101â€“120.** Les vingt cartes ont cinq piÃ¨ces chacune. Citerne, sphinx, sarcophage et pyramide donnent des repÃ¨res aux missions 115, 116, 118 et 120. Lâ€™effet `effect.sandstorm` affiche un avertissement progressif puis une rafale animÃ©e. La miniature de campagne utilise la palette du dÃ©sert depuis la v0.181. Depuis la v0.182, la rafale suit le temps de combat. ContrÃ´le en combat sur 26 passages (deux factions, vitesses Ã—1 et Ã—2), validateur Ã  zÃ©ro problÃ¨me, cinq suites au vert (21 353 contrÃ´les Godot et 17 tests Python). [Fiche et captures](design/Visuels_Biome_Desert.md).

**Prise de hache du troll.** La hache dâ€™origine reste dans la main jusquâ€™Ã  lâ€™extension du bras, tranchant vers lâ€™avant. La main sâ€™ouvre Ã  la huitiÃ¨me image. Validateur sans problÃ¨me, deux suites ciblÃ©es au vert (199 contrÃ´les Godot, 17 tests Python). Rendu contrÃ´lÃ© sur quatre tirs au GuÃ©, dans les deux sens Ã  Ã—1 et Ã—2. Attendre lâ€™avis du porteur avant intÃ©gration. [Comparatif](design/Visuel_Troll_Lancer.md#prise-de-la-hache-pendant-le-geste).

**Raccords du lancer du troll.** AprÃ¨s le retour sur le clipping, ajout de deux poses intermÃ©diaires, pour la rotation du torse et la remontÃ©e de la hache. DÃ©formation des raccords bornÃ©e, marge minimale de 16 px autour du sprite. Quatre tirs avec rebond vÃ©rifiÃ©s dans les deux sens et aux deux vitesses, validateur et quatre suites ciblÃ©es au vert. IntÃ©gration en attente du retour du porteur. [Comparatif](design/Visuel_Troll_Lancer.md#raccords-du-bras-et-de-la-hache).

**Lancer du troll retravaillÃ©.** Le porteur trouve le premier essai raide. Nouvelle planche Ã  24 images sur 0,80 s sur les sources de la v0.179. Transfert de poids, rotation du torse et reprise basse de la hache. Quatre tirs avec rebond vÃ©rifiÃ©s dans les deux sens Ã  Ã—1 et Ã—2. Validateur et quatre suites ciblÃ©es au vert (511 contrÃ´les Godot, 17 tests Python). Attendre son avis avant intÃ©gration. Les cartes du chapitre 11 sont dÃ©sormais disponibles pour le prochain lot de dÃ©cor. [Comparatif](design/Visuel_Troll_Lancer.md#lancer-retravaillÃ©).

**Lancer de hache du troll.** Planche `defender.horde.axe/attack.png` Ã  douze images sur 0,48 s. Quatre tirs avec rebond contrÃ´lÃ©s dans les deux sens et aux deux vitesses. Validateur et quatre suites ciblÃ©es au vert (511 contrÃ´les Godot, 17 tests Python). Mage, arbalÃ©trier et filtrage du capitaine humain sont fusionnÃ©s dans `main`. Le biome dÃ©sert et ruines est annoncÃ©, en attente des cartes pour lâ€™habillage. [AperÃ§u du troll](design/Visuel_Troll_Lancer.md).

**Lancement du sort du mage.** Planche `defender.alliance.mage/attack.png` Ã  12 images sur 0,40 s. Tirs gauche et droite contrÃ´lÃ©s au GuÃ© Ã  Ã—1 et Ã—2. Le validateur et cinq suites ciblÃ©es passent (12 038 contrÃ´les Godot, 17 tests Python). Le porteur a donnÃ© un retour favorable sur lâ€™aperÃ§u de lâ€™arbalÃ©trier. Les dix calques dâ€™eau et le contrÃ´le de compatibilitÃ© gÃ©omÃ©trique sont fusionnÃ©s dans `main`. [AperÃ§u du mage](design/Visuel_Mage_Incantation.md).

**Tir et rÃ©armement de lâ€™arbalÃ©trier nain.** Planche `defender.alliance.crossbow/attack.png` Ã  18 images sur 0,72 s. DÃ©part du carreau, recul et prise de corde vÃ©rifiÃ©s au GuÃ© dans les deux sens Ã  Ã—1 et Ã—2. Trois cycles enchaÃ®nÃ©s Ã  Ã—2 avec le bonus de cadence. Validateur et quatre suites ciblÃ©es au vert (509 contrÃ´les Godot, 17 tests Python). [AperÃ§u en jeu](design/essais/arbaletrier_tir/README.md#tir-par-planche-sur-les-sources-de-la-v0178).

**Calques dâ€™eau des marais.** Sur les sources de la v0.178, transitions de la 51 et croisement de la 58 vÃ©rifiÃ©s en combat dans les deux factions. Le surlignage passe dÃ©jÃ  devant lâ€™eau. Les huit autres cartes (52â€“57, 59â€“60) sont ajoutÃ©es Ã  `marsh.overlays` et contrÃ´lÃ©es en vague 2. Les dix gÃ©omÃ©tries concordent. Le validateur et les deux suites ciblÃ©es passent (16 130 contrÃ´les Godot, 17 tests Python). [Captures](design/Visuels_Troncons_Inondes.md#contrÃ´le-en-combat-et-extension-sur-la-v0178).

**Rendu du capitaine humain.** Mipmaps activÃ©s pour son sprite fixe afin dâ€™adoucir les contours en combat. Douze comparaisons en vague 5 sur 91, 94, 98 et 100 cÃ´tÃ© Horde. Les tests ciblÃ©s des visuels ennemis et de la Garnison passent (4 741 contrÃ´les Godot, 17 tests Python), validateur dâ€™animations sans problÃ¨me. [Comparatif](design/Visuels_Garnison.md#lisibilitÃ©-du-capitaine-humain-sur-le-plateau).

**Remous de Gueule-de-Vase.** Nouvelle planche Ã  contour sombre et Ã©cume claire pour amÃ©liorer la lecture sur la chaussÃ©e inondÃ©e. Quarante captures comparatives dans les deux factions, Ã  Ã—1 et Ã—2, sur la vague 2 de la mission 51. Les quatre paires au sec sont identiques autour de la crÃ©ature. Le jeu charge la nouvelle planche. Le validateur et deux suites ciblÃ©es passent, avec 4 768 contrÃ´les Godot et 17 tests Python. [Comparatif](design/Visuel_Gueule_de_Vase.md#contraste-des-remous-en-combat).

**Variantes des terres volcaniques.** Basalte Ã©clatÃ© et ruine dâ€™angle dans `assets/decor/volcan/`, 120 placements recomposÃ©s sur 61â€“80. Quarante captures en combat dans les deux factions, douze captures Ã  Ã—2 pour lâ€™alerte sur les six cases de la mission 71. Le validateur et quatre suites ciblÃ©es passent, avec 18 586 contrÃ´les Godot et 17 tests Python. [Variantes et captures](design/Visuels_Biome_Volcanique.md#variantes-et-placements-des-missions-61-Ã -80).

**Extension du dÃ©cor des citadelles.** Les missions 83â€“86 et 88â€“100 ont maintenant leurs piÃ¨ces. ContrÃ´le des 17 cartes en combat dans les deux factions. RÃ©gression ciblÃ©e dÃ©cor et Garnison au vert, 15 779 contrÃ´les Godot et 17 tests Python, validateur dâ€™animations sans problÃ¨me. Les 81 et 87 conservent leurs placements. Le Pont-levis a rejoint les autres cartes dÃ©corÃ©es en v0.178. [Captures et proposition du Pont-levis](design/Visuels_Citadelles.md#extension-aux-chapitres-9-et-10).

**ContrÃ´le des visuels intÃ©grÃ©s Ã  la v0.176.** Travail dans `C:/Projet/For the Fortress! - Codex` sur `art/codex`, synchronisÃ©e avec `main` au commit `bf8c654` pour lâ€™essai. Les captures, la fiche et le retour Ã  Claude sont livrÃ©s sur `art/codex`. Le validateur et les quatre tests ciblÃ©s passent. Le dÃ©tail des essais et leurs limites figurent dans la [fiche de contrÃ´le](design/Visuels_Controle_v0176.md).

- **Gueule-de-Vase et Ã‰ruptions.** RÃ©gÃ©nÃ©ration et remous observÃ©s en vague 2 sur la 51 dans les deux factions. Contraste du remous renforcÃ© dans le lot ci-dessus. La 61 sert de tÃ©moin sans affixe. Sur la 71, alerte et dÃ©sactivation durent 3 s et 5 s Ã  Ã—1, puis 1,5 s et 2,5 s Ã  Ã—2. Les fissures restent partiellement sous les bottes. [Fiche de Gueule-de-Vase](design/Visuel_Gueule_de_Vase.md) Â· [Fiche de lâ€™avertissement](design/Avertissement_Eruptions.md).
- **Citadelles et Garnison.** Trois entrÃ©es lisibles sur la 87 avec les deux dÃ©cors adverses. Capitaine humain visible en vague 5 sur les missions 91â€“100 cÃ´tÃ© Horde. Ses contours Ã  petite Ã©chelle ont Ã©tÃ© retravaillÃ©s par filtrage dans le lot ci-dessus. Lâ€™illustration du capitaine orc attend lâ€™avis du porteur avant la production des animations. [Citadelles](design/Visuels_Citadelles.md) Â· [Garnison](design/Visuels_Garnison.md).
- **Pilote et appuis orcs.** Lâ€™archer et les planches de marche du guerrier orc sont intÃ©grÃ©s. Les quatre diagonales avaient Ã©tÃ© contrÃ´lÃ©es sur la 62 Ã  Ã—1 et Ã—2, avec pause. Le point de dÃ©part des projectiles (`muzzle`) reste Ã  brancher si le dÃ©calage gÃªne. [Pilote](design/Pilote_animations.md) Â· [Appuis du guerrier orc](design/Appuis_Guerrier_Orc.md).
- **Lots artistiques Ã  venir.** Le porteur a donnÃ© un retour favorable sur les captures des variantes volcaniques. Le Pont-levis et les variantes volcaniques sont intÃ©grÃ©s Ã  la v0.178. Garder les anciens sprites jusquâ€™Ã  leur archivage avec mise Ã  jour des rÃ©fÃ©rences.
- **Loup et sanglier.** La marche du loup par maillage reste celle approuvÃ©e. Les Ã©tudes du sanglier sont dans `design/essais/sanglier_peau_continue/` et `design/essais/sanglier_virages/`. Le choix planches ou maillage reste Ã  faire avec le porteur.

