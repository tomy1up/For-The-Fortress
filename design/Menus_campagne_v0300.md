# Menus de campagne : faction, progression et chapitres (v0.300)

**Statut.** Cinq maquettes de Codex, acceptées pour le prototype par le porteur entre le 2 et le 4 décembre 2026, avec les icônes du lot 5B (validées le 2 décembre). Branchement demandé par le porteur le 5 décembre 2026 : « Oui, v0.300 ». Seconde moitié du lot 4 « Menus et campagne » de la revue de lisibilité ; la première moitié est la [v0.299](Menus_campagne_v0299.md). Habillage de prototype : le porteur juge sur la version publiée.

- **Choix de faction.** Chaque faction a sa colonne, sur un fond à ses couleurs : bleu pour l'Alliance, brun pour la Horde. Le bouton de faction porte son emblème de 38 px, et un contour clair marque le focus au clavier. Le bouton des talents prend les mêmes couleurs. Les boutons, leurs places et leurs parcours ne changent pas.
- **Progression de chaque faction.** Sous les portraits, quatre lignes illustrées : PO, PV de la forteresse au départ, talents (points actifs et à placer) et XP vers le prochain point, avec une barre. Au plafond de talents, la ligne d'XP dit « Plafond de talents atteint » et la barre disparaît. Quand des points attendent, le bouton des talents dit « Placer les points » : leur nombre est déjà sur la ligne des talents. Avec une sauvegarde à vérifier ou absente, les anciens libellés restent.
- **Solde et récompenses.** En haut à droite de la campagne, le solde de la faction devient « 0 PO » et « 0 XP », chacun avec son pictogramme. Sur la fiche de mission, les gains de première victoire s'affichent en deux cases, « +60 PO » et « +100 XP », sous le titre « Première victoire ». Ils sont atténués si la mission est verrouillée. Une mission déjà réussie affiche une coche et « Récompenses déjà perçues ». La ligne des vagues ne répète plus « Mission déjà réussie » ni « Première victoire ». Les textes d'avant restent dans trois cas : progression indisponible, mission à venir, difficulté en préparation.
- **Chapitres et biomes.** Chaque ligne de chapitre montre le pictogramme de son biome, une image par paire de chapitres. Viennent ensuite « Chapitre N » et une case par mission, pleine si la mission est réussie. Selon le cas, un cadenas marque une difficulté verrouillée, un sablier une difficulté à venir et un tiret une progression indisponible. Le survol donne le libellé complet et le biome. Le texte d'avant reste dans le bouton, en transparent, pour la navigation assistée.
- **Option de boutique.** La phrase du pied de campagne disparaît : l'état passe sur la quatrième case. Elle affiche un « + » cliquable vers la boutique s'il n'y a pas de choix, une coche pour une unité choisie, une médaille pour l'amélioration héroïque et un cadenas si la progression est indisponible. La cinquième case, celle du héros, porte un laurier. Le détail s'affiche au survol. Le bouton devient « Boutique », avec une infobulle.
- **Perce-armures (H-10).** Dans les offres et les bonus acquis, la pastille « Lourds » passe sur l'effet de dégâts, comme dans la fiche héroïque, à la demande de Codex du 5 décembre 2026.

**Aucune règle ni valeur de jeu ne change.** Les nombres affichés viennent des mêmes données qu'avant ; l'affichage ne modifie jamais le profil.

![Choix de faction et progression, avant et après](essais/menus_v0300/Choix_faction.png)

![Solde de la faction, avant et après](essais/menus_v0300/Solde.png)

![Récompenses de la fiche de mission, avant et après](essais/menus_v0300/Recompenses.png)

![Liste des chapitres, avant et après](essais/menus_v0300/Chapitres.png)

![Option de boutique, avant et après](essais/menus_v0300/Option_boutique.png)

## Maquettes reprises

| Élément | Lot de Codex | Acceptée par le porteur | Fiche (branche `art/codex`) |
|---|---|---|---|
| Choix de faction | 56d60989 | 4 décembre 2026 | `Visuels_Choix_Faction.md` |
| Progression de chaque faction | 5f668ea7 | 4 décembre 2026 | `Visuels_Progression_Faction.md` |
| Solde et récompenses | 76eca11d | 4 décembre 2026 | `Visuels_Recompenses_Campagne.md` |
| Chapitres et biomes | ddeaebbc | 3 décembre 2026 | `Visuels_Chapitres_Biomes.md` |
| Option de boutique | 4d993c42 | 2 décembre 2026 | `Visuels_Option_Campagne.md` |
| Icônes de menus (16 PNG) | 027a146d (lot 5B) | 2 décembre 2026 | `Visuels_Icones_5B.md` |

Réglages des maquettes, recopiés des scripts de Codex (`menu_marks.gd`) :
- **Choix de faction.** Fond de colonne de 370 × 359 px, décalé de 10 px à gauche et de 9 px au-dessus du bouton, avec un rayon de 9 px. Boutons arrondis à 6 px, marges de 14 px, emblème réduit à 38 px, écart de 10 px, nom à 19 px. Contour de focus de 2 px. Huit teintes par faction.
- **Progression.** Bloc de 350 × 131 px à y = 298. Lignes de 24 px : PO et PV côte à côte, talents à 36 px, XP à 76 px. Libellés à 31 px de l'image, en 15 px. « Prochain point » en 14 px à droite. Barre de 350 × 6 px à 106 px, arrondie à 3 px, à la teinte de la faction.
- **Solde et récompenses.** Cases de 28 px de haut : image de 24 px en (6, 2), montant à 36 px en 16 px. Solde au pas de 174 px. Récompenses de 174 px au pas de 184 px, à 21 px sous le titre « Première victoire » (13 px). Fond et contour plus sombres quand la mission est verrouillée.
- **Chapitres.** Biome de 24 px en (10, 5), à 62 % d'opacité hors d'une difficulté jouable. « Chapitre N » en 13 px. Dix cases de 7 × 5 px au pas de 9 px à partir de (43, 23). Cadenas ou sablier de 12 px en (42, 19), tiret de 11 px.
- **Option de boutique.** Cadre arrondi à 5 px. « + » de 12 px, trait de 2,4 px. Cadenas teinté. Coche, médaille et laurier sur un disque centré en (34, 35).

## Écarts avec les maquettes

- **Portraits.** Les maquettes datent de la v0.294 et montrent le sprite entier. Le jeu affiche les portraits recadrés, acceptés en v0.295, dans les quatrième et cinquième cases du pied de campagne.
- **Choix de faction et progression.** La maquette 56d60989 précède la synthèse de progression 5f668ea7, qui reprend son habillage. Le jeu montre les deux ensemble, comme la seconde.
- **Icônes 5B.** Le lot compte 26 PNG. Le bilan de partie utilise `po_24` depuis la v0.298, et ce lot pose les 16 que ses maquettes emploient. Neuf restent pour des écrans à venir : `alliance_24`, `horde_24`, `heroique_24`, `possedee_24`, `po_16`, `talent_16`, `xp_16` et les deux cors des affixes (`cor_active_24`, `cor_warning_24`).
- **Comparaison zone par zone** avec les captures « après » de Codex, dans les mêmes états : 79 zones comparées, 37 identiques au pixel. 33 diffèrent seulement sur les bords des pictogrammes, d'un à six niveaux de couleur sur 5 à 170 px (emblèmes, PO, XP, talents, biomes) : le jeu lit les images importées, les scripts de Codex les PNG bruts ; l'écart est invisible à taille de jeu. 6 diffèrent par le portrait (quatrième et cinquième cases avec une unité choisie, portraits recadrés depuis la v0.295), 2 par la colonne de faction (la maquette 56d60989 précède la synthèse de progression) et 1 par l'état de survol (la capture de Codex du profil bloqué montre le bouton de l'Alliance survolé).

## Défauts trouvés et corrigés pendant le lot

- La barre d'XP mesurait 30 px de haut au lieu de 6 : sa taille était posée hors de l'arbre, où le thème impose une hauteur minimale. Elle est reposée à l'entrée dans l'arbre.
- La première campagne de défauts volontaires en a laissé passer 13 sur 64. Pour en détecter davantage, le dessin des repères de chapitre et de case est maintenant décrit en liste (`plan`), et le test compare cette liste aux valeurs des maquettes. Une seule fonction, `paint`, en assure le rendu, identique au pixel près sur les 35 écrans de contrôle. Le test vérifie aussi que les repères se redessinent quand leur état change. Il vérifie enfin que chaque partie va à son terme, car une erreur d'exécution arrêtait une partie sans compter d'échec, et que chaque fichier est déclaré tel quel dans les listes d'export.

## Limites

- La fonction de rendu `paint` n'est pas vérifiée par la régression, qui tourne sans rendu. Elle l'est par les écrans de contrôle, comparés aux captures de Codex.
- Trois gardes n'ont pas d'effet aujourd'hui : un chapitre sans contenu, une mission à venir et le seuil du point suivant au plafond de talents. Les 200 missions existent, et au plafond ce seuil vaut déjà « aucun ». Elles servent si le contenu change.
- Les états de survol ne sont pas comparés aux maquettes. Vérifié en 1280 × 800 seulement ; pas encore essayé en jeu par le porteur.

## Code

- `menu_marks.gd` (nouveau, déclaré dans les trois listes d'export avec les 16 PNG et leurs `.import`) : `dress_faction`, `HomeProgress`, `Tag` (cases du solde et des récompenses), `ChapterMark` et `ChoiceMark` (dessin en liste, `plan`, rendu par `paint`), `biome_icon`, `biome_name` et `chapter_tooltip`.
- `main.gd` : colonnes habillées et synthèse `home_progress` au choix de faction (`_build_faction_selector`, `_refresh_home_progress`).
- `campaign_screen.gd` : solde (`balance_tags`), récompenses (`_show_rewards`), état des chapitres (`chapter_state`, `chapter_marks`), option de boutique (`shop_choice`, `choice_marks`, `shop_pick`).
- `bonus_icons.gd` : `CONDITION_ON_SECOND` et `condition_rank`, partagés par les offres, les bonus acquis et la fiche héroïque.

## Contrôles

- Régression complète : 184 suites sur 184, 1 479 965 contrôles Godot, 17 tests Python. Nouveau test `test_menus_v300.gd` (73 963 contrôles) : réglages des maquettes (tailles, positions, teintes, polices) écrits tels quels dans le test, pour qu'une constante modifiée par erreur soit vue. Choix de faction : fond, emblème, couleurs et focus des deux colonnes, parcours vers la campagne et les talents. Progression : chaque nombre de points de 0 à 51, au seuil et juste avant le suivant, dans les deux factions (PO, PV au départ, talents, XP, barre, plafond), puis sauvegarde à vérifier ou absente. Campagne : 6 000 vues (cinq profils par faction, trois difficultés, 200 missions) pour le solde, les récompenses et la liste des chapitres. Option de boutique : chaque unité de boutique de chaque faction, choisie ou améliorée, puis les cases vide, bloquée et du héros. Dessin des repères comparé aux maquettes, redessin quand l'état change, profil jamais modifié, déclarations dans les trois listes d'export.
- Deux tests adaptés : `test_home_progress.gd` (bouton « Placer les points ») et `test_bonus_icons_v297.gd` (pastille « Lourds » sur l'effet de dégâts, 18 905 contrôles).
- **Défauts introduits exprès** : 64, dont 61 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Les trois autres n'ont pas d'effet aujourd'hui (voir « Limites »). La première campagne en avait laissé passer 13, d'où le renforcement du test décrit plus haut.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.299 et en v0.300.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 200 contrôles de sources (33 de plus qu'en v0.299 : le script des repères, les 16 PNG et leurs `.import`), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 914 changent : 490 seulement par le numéro de version affiché, 418 dans les écrans de ce lot (410 écrans de campagne, 4 parcours d'exemple qui passent par la campagne, 4 choix de faction), 6 par une variation d'animation sans lien avec ce lot (3 à 36 px : poussière, drapeau).
- Comparaison visuelle sur le jeu exporté : 243 captures sur 251 identiques aux références. Les 8 autres sont les écrans de campagne des deux factions (profil neuf, mission réussie, dernier chapitre, progression indisponible), changés par ce lot dans la liste des chapitres, le solde, les récompenses et le pied de campagne. Regardées puis renouvelées, elles repassent toutes.
- Écrans de contrôle rendus à taille de jeu dans les mêmes états que les captures « après » de Codex, dans les deux factions : 35 écrans, 79 zones comparées, 37 identiques au pixel, écarts expliqués plus haut. Le dessin en liste rend les 35 écrans identiques au pixel près à l'ancien dessin direct. Captures du paquet regardées (choix de faction, campagne neuve, avancée et bloquée). Planches avant/après dans `design/essais/menus_v0300/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
