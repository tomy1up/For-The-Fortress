# Page de la boutique : statistiques, conditions, solde après achat, pages, quatrième recrue et coche du choix (v0.324)

**Statut.** Six maquettes de Codex (branche `art/codex`) sont branchées dans cette version. Le porteur les a acceptées provisoirement pour le prototype :
- **Statistiques en trois cadres** : commit `7f03353b`, accepté le 12 décembre 2026, fiche `Visuels_Stats_Boutique_v0322.md` ;
- **Conditions de déblocage en jauges** : commit `2d6379e6`, accepté le 12 décembre 2026, fiche `Visuels_Seuils_Boutique_v0322.md` ;
- **Bandeau de la quatrième recrue** : commit `4594c35c`, accepté le 12 décembre 2026, fiche `Visuels_Choix_Boutique_v0322.md` ;
- **Solde après achat** : commit `5a660c50`, accepté le 13 décembre 2026, fiche `Visuels_Solde_Boutique_v0322.md` ;
- **Accès direct aux pages** : commit `9983bb49`, accepté le 13 décembre 2026, fiche `Visuels_Pages_Boutique_v0322.md` ;
- **Coche de la recrue choisie** : commit `867bd4aa`, accepté le 13 décembre 2026, fiche `Visuels_Repere_Choix_v0322.md`.

Le 13 décembre 2026, après la v0.323, le porteur a demandé de brancher la boutique (« Oui, la boutique »). Elle compte 25 maquettes acceptées. Elles arrivent en trois lots, dans l'ordre où elles s'appuient les unes sur les autres : d'abord la page de la boutique (cette version), puis le comparatif (navigation, renfort choisi, déblocage, écarts, barres), enfin les lignes d'effets du comparatif.

**Aucune règle ni valeur de jeu ne change.** Les repères lisent le profil et le catalogue sans les modifier, et les règles d'achat restent celles de `meta_profile.gd`. Libellés, couleurs et tailles sont ceux des ateliers de Codex : ce sont des réglages et habillages de prototype à confirmer. Aucun nouveau fichier d'exécution : tous les pictogrammes existaient déjà.

![Boutique en v0.323 et en v0.324 : Alliance page 5, Horde page 2](essais/boutique_v0324/Boutique_entiere.png)

## Statistiques en trois cadres (7f03353b)

![Cadres des statistiques](essais/boutique_v0324/Statistiques.png)

Chaque carte montre trois cadres dans le même ordre : recrutement en or de combat, dégâts par tir, délai entre deux tirs. Ils font 176 × 46 px, à partir de (24, 201) au pas de 184 px. Leur fond est `192f28`, leur bord `39574b` ; les pictogrammes `or_16`, `degats_16` et `cadence_16` sont placés en (9, 15). Le libellé, en 13 px `b1c8b9`, surmonte une valeur en 16 px : `f4d18a` pour le prix, `f1ecd9` ailleurs.

Les effets particuliers (explosion, rebond, brûlure, malédiction) gardent une ligne en 14 px en (47, 254), avec leur pictogramme de 16 px en (24, 257). Les nombres y sont écrits sans « ,0 » inutile (« 16 dégâts » et non plus « 16,0 dégâts »). Le texte d'avant reste celui de la carte, rendu transparent pour l'accessibilité. Les PO de déblocage restent sur le bouton d'achat.

## Conditions de déblocage (2d6379e6)

![Jauges des conditions](essais/boutique_v0324/Conditions.png)

Pour une recrue encore à acheter, les conditions non remplies remplacent le statut :
- une jauge bleue `b4d7d1` avec le cadenas : missions réussies avec la faction sur le seuil demandé (« 7 / 10 missions réussies ») ;
- une jauge dorée `f6ce83` avec la bourse : solde de la faction sur le prix, avec les PO manquantes (« Il manque 60 PO »).

Chaque jauge mesure 260 × 4 px sur un rail `345247`, et son remplissage s'arrête à 259 px tant que le seuil n'est pas atteint. Une seule condition prend la première place (x = 24) ; deux conditions se partagent la carte (x = 24 et 308). Chaque jauge disparaît dès que sa condition est remplie. Le profil bloqué, les recrues acquises et leurs améliorations gardent le statut d'avant. Le bouton garde le prix total et les mêmes règles d'achat.

## Solde après achat (5a660c50)

![Aperçu du solde](essais/boutique_v0324/Solde_apres_achat.png)

Au survol ou au focus clavier d'un bouton d'achat actif, le solde simple laisse la place à un cadre de 488 × 82 px en (760, 18). Il contient :
- le portrait et le nom de la recrue ;
- le solde de la faction ;
- le solde qui resterait, sous « Après achat » ou « Après amélioration ».

Le dernier dispositif utilisé décide : quand la souris quitte un bouton, le bouton qui a le focus reprend la main, et inversement. Le solde simple revient hors sélection, pendant le comparatif, au changement de page, après un achat et sur un profil bloqué. L'aperçu n'effectue aucune transaction.

## Accès direct aux pages (9983bb49) et coche de la recrue choisie (867bd4aa)

![Barre des pages](essais/boutique_v0324/Pages.png)

Le pied de page montre dix boutons de 77 × 48 px, à partir de x = 236 au pas de 81 px. Chacun porte les portraits des deux recrues de sa page et l'ouvre directement, sans rien choisir ni acheter. La page affichée se soulève de 5 px, sur un fond `3b3925` avec un filet doré `ffda7e`. Une autre page qui a le focus clavier prend un filet `aed4be`. L'infobulle donne le numéro de page et les deux noms, puis « Option choisie » si la recrue retenue s'y trouve.

Les boutons voisins raccourcissent : « Sans renfort », « ◀ », « ▶ », « Retour · Échap ». Leur texte d'avant devient leur nom accessible et leur infobulle ; celle de « Sans renfort » dit qu'il retire la quatrième recrue. Sous le comparatif, les pages ne prennent ni le focus ni les clics.

Une coche verte, sous le portrait de la recrue choisie pour la mission, se place dans la paire de sa page, quelle que soit la page affichée. Il n'y en a jamais qu'une, et aucune sans choix, sur un profil bloqué ou pour une simple amélioration.

## Bandeau de la quatrième recrue (4594c35c)

![Bandeau du choix](essais/boutique_v0324/Quatrieme_recrue.png)

Sous le titre, la phrase « Trois types habituels + option choisie… » laisse la place à quatre portraits de 42 × 44 px à partir de (32, 117) : les trois unités habituelles de la faction puis la recrue choisie. La quatrième case reprend les signes de la campagne : + pour une case libre, coche, médaille si l'amélioration héroïque est acquise, cadenas si la progression est indisponible. Le nom de la recrue (« Aucune recrue supplémentaire » sans choix) s'écrit en 17 px `f1d59d`. En dessous vient « Choix fixe pendant la mission » en 14 px `afc8b9`, sauf sur un profil bloqué. La phrase d'avant reste le texte accessible.

## Code

- **`shop_screen.gd`** : les repères sont construits à la première ouverture de la boutique (`_build_page_marks`). Construits avec l'écran de jeu, ils faisaient déborder la file de messages de Godot dans un test qui crée 144 écrans de jeu sans laisser passer d'image (`test_mission_cues_v321.gd`).
  - cadres des statistiques : `_build_stat_tiles`, `_show_stat_tiles`, `detail_line`, `detail_tag` ;
  - jauges des conditions : `gate_conditions`, `_show_gates` ;
  - aperçu du solde : `_build_balance_preview`, `_preview`, `_preview_fallback`, `previewed_card`, `_update_preview` ;
  - barre des pages et coche : `_build_page_bar`, `_refresh_page_bar`, `_open_page`, classe `ChosenCheck` ;
  - bandeau du choix : `_build_choice_band`, `choice_state`, `_refresh_choice_band`.
- **Tests** :
  - nouveau `test_shop_page_v324.gd` ;
  - `test_shop_v302.gd` attend désormais les jauges à la place du statut quand une condition reste à remplir.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Le survol de la souris est vérifié par les signaux des boutons, pas par un vrai déplacement de souris.
- Les 19 autres maquettes acceptées de la boutique sont prévues pour les deux prochains lots. « Rayon et rebonds » et « Aperçu de l'amélioration héroïque » attendent l'avis du porteur.

## Contrôles

- **Régression complète** : 209 suites sur 209, 2 166 236 contrôles Godot, 17 tests Python. Le nouveau `test_shop_page_v324.gd` compte 17 899 contrôles ;
- **défauts introduits exprès** : 64, dont 63 détectés après l'ajout de quatre contrôles (libellés écrits en dur, jauge à 599 PO sur 600, recrue acquise sans missions ni PO, survol sous le comparatif). Le dernier retire la garde du profil bloqué dans l'aperçu du solde : il ne peut pas jouer, puisque les boutons d'achat sont alors inactifs ;
- **ateliers de Codex** rejoués avec le jeu branché, en vérification seule : toutes les assertions passent, avec les mêmes nombres. Les 94 images sont identiques au pixel près à ses maquettes rejouées sur la v0.323 ;
- **paquet** : 1 050 cas sans erreur, 1 232 contrôles de sources. Sur 1 049 captures comparées à la v0.323 :
  - 479 sont identiques et 559 ne diffèrent que par le numéro de version ;
  - 8 changent dans la boutique et ses comparatifs, la page restant visible sous le voile du comparatif ;
  - 3 changent par une image d'animation ;
- **régression visuelle** sur l'export, bureau caché : les 2 boutiques ont changé ; je les ai regardées, puis j'ai mis à jour leurs références. Passage final : 251 captures sans écart.
