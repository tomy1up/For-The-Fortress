# Passation entre agents

Mettre ce fichier à jour à chaque fin de mission ou changement d'agent (voir `AGENTS.md`, section « Passation »). Garder seulement l'état courant ; l'historique est dans Git et `design/`. Les tâches artistiques pour Codex sont dans `TODO_VISUELS.md`.

## État au 2 janvier 2027 — Claude Code (v0.359 publiée)

**Bouquetin des crêtes : marche et charge adoptées par le porteur le 2 janvier 2027 (« Oui, l'adopter »)**, sur `feature/unite-bouquetin` (dossier `For the Fortress! - Marechal`). Installé, planches de charge lues en arrière-plan, inclinaison du moteur retirée. **v0.359 publiée** à la demande du porteur (« Oui, publier », 2 janvier 2027), GDD 2.01, MAJ-222, v0.358 intégrée. Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. Suivants : 0.360, GDD 2.02 et MAJ-223 annoncés par Dev2 pour l'Aigle. Non contrôlé en combat : la charge de dos vers la gauche. Prochaine étape de cette copie : la Braise. Régression 219 sur 219, 2 280 291 contrôles, 22 tests Python ; défauts volontaires 8 sur 8 (`C:/Projet/.tools/copieprof/mutation359.py`) ; captures 281 sans écart, quatre références `ibex_*` ajoutées ; paquet 1 050 cas sur 1 050, aucun relancé, 1 312 sources, ZIP `b98a7396…` (`dist/v0359-validation/`, `dist/v0359-verification/`). Loup, Ours, Sanglier, Tortue et Taupe inchangés au pixel (deux poses par vue).

- Outils : `C:/Projet/.tools/animation_3d/enemy.neutral.ibex/` : `calques.py` (calques tirés des peintures), `config.py` (écrit `unite.json`), `essai.sh SORTIE VUES POSES CADRE ZOOM COLONNES [calques]` (tout l'essai), `poses.py`. Planches dans `dist/bouquetin/`.
- Réglage trouvé : `canon` négatif (-16 avant, -20 arrière) ; positif, la patte se plie au lieu de s'allonger.
- Planches à case serrée (`case_serree`), 24 poses pour les degrés 1 à 3 (`une_sur`), 48 pour la marche et le degré 4.
- Dix anciennes images `walk.png` et `walk_up.png` (8,5 Mo) retirées le 2 janvier 2027 avec l'accord du porteur (« Oui, les retirer »). Version 0.359 au moins, GDD 2.01, MAJ-222, après la v0.358 de Dev3 (`feature/boutique-expliquee`). Les calques `dessous/loin/pres/tete_se` de Codex ne servent plus : ne pas les commiter.

## État au 2 janvier 2027 — Claude Code (v0.358 publiée)

**v0.358 publiée** à la demande du porteur (« Oui, publie », 2 janvier 2027), depuis la copie `C:\Projet\For the Fortress! - Capitaine orc` (`feature/boutique-expliquee`), v0.357 intégrée : les cartes et la comparaison de la boutique montrent, par la ligne « Défenseurs du même arbre », que la recrue s'ajoute aux deux exemplaires permis de l'unité de base (« Oui, intègre », 2 janvier 2027). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. `art/codex` n'est pas fusionnée. GDD 2.00, MAJ-221. Fiche `design/Boutique_meme_arbre.md`, notes `design/essais/v0358_release_notes.md`.
- **Contenu** : `ShopComparison._same_tree` et `copy_frame`, `ShopScreen._build_identity`, `ValleyModel.MAX_COPIES` (2, règle inchangée). La comparaison entre deux recrues ne change pas.
- **Contrôles** : régression 219 suites sur 219, 2 280 290 contrôles, 22 tests Python ; défauts volontaires 14 sur 14 (`C:/Projet/.tools/copieprof/mutation_meme_arbre.py`), avant l'intégration de la v0.357 ; captures : 281 comparées, aucun écart ; paquet 1 050 cas sur 1 050, un relancé (démarrage échoué sous Windows), 1 302 sources, ZIP `a4791b8f…` (`dist/v0358-validation/`, `dist/v0358-verification/`) ; face au paquet de la v0.356, 14 captures sur 1 049 changent, toutes expliquées.
- **Regardé** : boutique et comparaison dans les deux factions, depuis les sources (recrue à acheter, débloquée, choisie, améliorée ; comparaison entre recrues) et quatre écrans du jeu exporté.
- **Numéros annoncés entre sessions** : suivants 0.359, GDD 2.01, MAJ-222.

## État au 2 janvier 2027 — Claude Code (v0.357 publiée)

**v0.357 publiée** à la demande du porteur (« Oui, publie », 1er janvier 2027), depuis la copie `C:\Projet\For the Fortress! - Sanglier` (`feature/unite-taupe`) : **marche de la Taupe des galeries dans quatre vues** (`enemy.neutral.mole`), adoptée le 1er janvier 2027 (« Oui, on la garde »). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. `art/codex` n'est pas fusionnée. GDD 1.99, MAJ-220. Fiche `design/Visuels_Taupe_Galeries.md`, notes `design/essais/v0357_release_notes.md`.
- **Contenu** : trois peintures de Codex (`9ffdc9f8`) et l'illustration au sud-est, sans miroir. 48 poses, cases 256, hauteur affichée 70,65 (31 px de corps au lieu de 25 environ, signalé au porteur avant son accord), foulée 16,338, appui (128 ; 186,8). `sunk_pose` et `BURROW_DEPTH` (`valley_view.gd`) mesurent l'enfoncement sur le corps. Anciennes `walk.png` et `walk_up.png` retirées (722 Ko), avec l'accord du porteur.
- **Contrôles** : régression 219 suites sur 219, 2 277 368 contrôles, 22 tests Python ; captures : 281 comparées, aucun écart, deux renouvelées avant (mission 134 à 13 s) ; dix défauts volontaires sur dix (`C:/Projet/.tools/copieprof/mutation357.py`) ; paquet : 1 050 cas sur 1 050, aucun relancé, 1 302 sources, ZIP `7d753304…`, 60 écrans du jeu exporté identiques aux références (`dist/v0357-validation/`, `dist/v0357-verification/`).
- **Regardé dans le jeu** : missions 131 et 134 dans les deux camps, 138 côté Horde, à ×1,5 et ×2 ; vue nord-ouest en Héroïque, mission 172, vague 4, dans les deux camps.
- **Pour reprendre la Taupe** : scripts et rendu `quadrupede/essai7/` dans `C:/Projet/.tools/animation_3d/enemy.neutral.mole/`. Vidéos : `dist/taupe/` (dossier principal).

## État au 1er janvier 2027 — Claude Code (v0.356 publiée)

**v0.356 publiée** à la demande du porteur (« Oui, publie », 1er janvier 2027), depuis la copie `C:\Projet\For the Fortress! - Capitaine orc` (`feature/boutique-fureur`) : **onze unités de boutique de la Fureur de guerre baissées** (décision du porteur, 1er janvier 2027 : « Oui, applique »). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. GDD 1.98, MAJ-219. Fiche `design/Boutique_Fureur_apres_v0353.md`, notes `design/essais/v0356_release_notes.md`.
- **Contenu** : dégâts de dix unités et marque du Totem (+55 % → +20 %), spécialisations en proportion ; `Shop.VALUES_V355`, `rules_v356` et son seuil pour les anciens rapports ; deux textes de carte ; test `test_shop_values_v356.gd`.
- **Contrôles** : régression 219 suites sur 219, 2 277 349 contrôles, 22 tests Python ; défauts volontaires 22 sur 22 (`C:/Projet/.tools/copieprof/mutation356.py`) ; 520 parties de l'étude redonnées à l'identique ; captures : 281 comparées, aucun écart, 27 renouvelées avant ; paquet 1 050 cas sur 1 050, aucun relancé, 1 300 sources, ZIP `338c6883…` (`dist/v0356-validation/`, `dist/v0356-verification/`) ; face au paquet de la v0.355, 7 captures sur 1 049 changent, toutes expliquées.
- **Au choix du porteur** : Traqueur faible au début et fort à la fin ; Totem trop faible à six défenseurs ; unités de boutique de la Démolition et du chaman, non mesurées.

## État au 1er janvier 2027 — Claude Code (v0.355 publiée)

**v0.355 publiée** à la demande du porteur (« Oui, publier », 1er janvier 2027), depuis la copie `C:\Projet\For the Fortress! - Marechal` (`feature/unite-bouquetin`) : **marche du Golem de magma dans quatre vues** (`enemy.neutral.magma_golem`), adoptée le 1er janvier 2027 (« Oui, l'adopter »). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. `art/codex` n'est pas fusionnée. GDD 1.97, MAJ-218. Notes `design/essais/v0355_release_notes.md`.
- **Contenu** : une peinture de Codex par direction (`8f409440`), sans miroir ; nouvel outil `prototype/tools/animation_3d/blocs.py` pour les créatures en blocs durs (guide, étape 0 ter). 48 poses, cases 256, hauteur affichée 65,36, foulée 20, appui (128 ; 190), démarche approuvée le 28 novembre 2026 conservée. Teinte de pierre et lave du nord-ouest accordées aux trois autres vues. Anciennes `walk.png` et `walk_up.png` retirées (1,4 Mo, annoncé au porteur avant son accord).
- **Contrôles** : régression 218 suites sur 218, 2 275 986 contrôles, 22 tests Python ; captures : 281 comparées, quatre renouvelées (mission 74, seul le Golem y change, hors une barre de vie due à la v0.353), quatre nouvelles (`golem_*_ash72play`) ; sept défauts volontaires sur sept (`C:/Projet/.tools/copieprof/mutation355.py`) ; paquet : 1 050 cas sur 1 050, aucun relancé, 1 300 sources, ZIP `5b6c4f96…` (`dist/v0355-validation/`, `dist/v0355-verification/`) ; 61 écrans du jeu exporté identiques aux références.
- **Regardé dans le jeu** : missions 71 et 72, vague 6, dans les deux camps, à ×1,5 : quatre directions, virages, recouvrements avec les loups, éclatement et départ des Braises.
- **Pour reprendre le Golem** : réglages écrits par `C:/Projet/.tools/animation_3d/enemy.neutral.magma_golem/config.py`, puis `blocs.py tout` (une minute). Vidéos : `dist/golem/` (dossier principal).
- **Numéros annoncés entre sessions** : 0.356, GDD 1.98 et MAJ-219 à Dev3 (boutique de la Fureur).

## État au 1er janvier 2027 — Claude Code (v0.354 publiée)

**v0.354 publiée** à la demande du porteur (« Oui, publie », 28 décembre 2026, 20 h 56 ; publication terminée le 1er janvier 2027), depuis la copie `C:\Projet\For the Fortress! - Sanglier` (`feature/tortue-dos-codex`) : **carapace de Codex sur les deux dos de la Tortue gardienne** (`enemy.neutral.turtle`). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. `art/codex` n'est pas fusionnée : ses plateaux peints depuis le 29 décembre (dix biomes) attendent l'avis du porteur. GDD 1.96, MAJ-217. Notes `design/essais/v0354_release_notes.md`.
- **Contenu** : `peinture_`, `calque_dessous_`, `calque_pres_`, `calque_loin_` et polygone `carapace` du nord-est et du nord-ouest, planches `walk_ne.png` et `walk_nw.png`. Tête, mouvement, taille, `animation.json` et vues de face inchangés. Dessin choisi (« Carapace de Codex ») et marche adoptée (« Oui, on la garde ») le 28 décembre. À la fusion de `art/codex`, garder les peintures de `main` ; Codex l'a confirmé (`7c6f905b`).
- **Contrôles** : régression 218 suites sur 218, 2 275 978 contrôles, 22 tests Python ; captures : 277 comparées, aucun écart, deux vues de dos de la mission 11 renouvelées avant ; paquet 1 050 cas sur 1 050, 1 298 sources, ZIP `5c81d082…` (`dist/v0354-validation/`, `dist/v0354-verification/`) ; 56 écrans du jeu exporté identiques aux références.
- **Incident Windows 0xC06D007F** : deux lancements du paquet repris une fois (`horde_campaign_menu_terrain8`, `horde_campaign_menu_mountain23play`). Cause toujours inconnue, voir `prototype/tests/game_launch.py`.
- **Regardé** : les 48 poses de chaque dos ; combat en mission 11 dans les deux camps, en 145 (Alliance) et 162 (Horde) en Héroïque ; virage à ×1,5 (Alliance) et à ×2 (Horde).
- **Pour reprendre la Tortue** : `dos3.py` (peinture), `calques4.py --ecrire` (calques), rendu `quadrupede/s4/`, dans `C:/Projet/.tools/animation_3d/enemy.neutral.turtle/`. Vidéos : `dist/tortue/marche_carapace_codex.webm` et `virage_en_jeu.webm` (dossier principal).

## État au 28 décembre 2026 — Claude Code (v0.353 publiée)

**v0.353 publiée** à la demande du porteur (« Oui, publie », 28 décembre), depuis la copie `C:\Projet\For the Fortress! - Capitaine orc` (`feature/arbres-horde-fin`) : **Fureur et chaman renforcés en fin d'arbre, Horde recalibrée**. Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit. GDD 1.95, MAJ-216 (décision du porteur, 27 décembre 2026 : « Fureur et chaman » ; préparation demandée le 28 : « Oui, prépare-la »). Fiche `design/Arbres_Horde_fin_campagne_v0347.md`, notes `design/essais/v0353_release_notes.md`.
- **Contenu** : quatre derniers talents renforcés (Fureur × 1,5, chaman × 2) ; `RULES_V344` pour les rapports v0.344 à v0.352 ; 96 missions de la Horde réglées en Normal, 83 coefficients en Héroïque, sur 30 tirages ; test de parité avec cinq missions tardives (écart 1,115, limite 1,15). v0.352 intégrée.
- **Résultat, Normal, missions 64 à 200** : chaman / Fureur / Démolition 26 / 30 / 59 % → 41 / 50 / 49 % ; Démolition seule au-dessus de 40 % dans 70 → 12 missions ; meilleure armée 64 → 66 %.
- **Contrôles** : régression 218 suites sur 218, 2 275 978 contrôles, 22 tests Python ; défauts volontaires 18 sur 18 (`C:/Projet/.tools/copieprof/mutation353_horde.py`) ; captures : 277 comparées, aucun écart (cinq renouvelées avant) ; paquet : 1 050 cas sur 1 050, aucun relancé, 1 298 sources conformes, ZIP `0e39191f…` (`dist/v0353-validation/`, `dist/v0353-verification/`) ; face à la v0.352, 120 captures changent, toutes expliquées.
- **Numéros annoncés entre sessions** : 0.354, GDD 1.96 et MAJ-217 à Dev2 (dos de la Tortue), si le porteur la publie.
- **Au choix du porteur** : missions 27, 37 et 49 en Héroïque, encore trop faciles (82 à 87 %) ; écart de puissance des talents avec l'Alliance (environ 12 %) ; mission 92 et ses 33 sangliers à la vague 3, à juger en jouant.

**v0.352 publiée** à la demande du porteur (« Oui, publie », 28 décembre), depuis la copie `C:\Projet\For the Fortress! - Sanglier` (`feature/unite-tortue`) : **marche de la Tortue gardienne dans quatre vues** (`enemy.neutral.turtle`). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. `art/codex` n'est pas fusionnée. GDD 1.94, MAJ-215. Notes `design/essais/v0352_release_notes.md`.
- **Contenu** : une peinture par direction, sans miroir ni inclinaison (Tortue retirée de `ROUTE_TILTED_WALKERS`). 48 poses, cases 256, hauteur affichée 62,42, foulée 18,54, taille du corps inchangée. Rythme choisi par le porteur (« B, pas plus ample »), marche adoptée le 28 décembre (« Oui, on la garde »). Éclat de protection recentré sur la carapace (`GUARD_SHELL`). Ancienne planche `walk.png` retirée avec son accord.
- **Dessin** : sud-est, illustration du jeu recalculée avec les raccords de Codex ; sud-ouest de Codex ; nord-est et nord-ouest, pattes et ventre de Codex, **carapace et tête refaites par Claude Code**. Les calques de la marche s'appellent `calque_*` et ne croisent pas ceux de Codex.
- **Dos de Codex : choisis après la v0.352**, voir la v0.354.
- **Contrôles** : régression 218 suites sur 218, 2 270 215 contrôles ; captures : 277 comparées, aucune ne change, dont quatre nouvelles (`turtle_*_ford11play`) ; sept défauts volontaires sur sept (`mutation352_tortue.py`) ; paquet 1 050 sur 1 050 ; 48 écrans du jeu exporté identiques aux références.
- **Regardé dans le jeu** : mission 11, vague 4, dans les deux camps ; trois virages image par image à ×1,5 ; protection, mort et stèle ; vue nord-ouest en Héroïque, missions 145 (Alliance) et 162 (Horde), seules missions de la campagne où la Tortue monte vers la gauche.
- **Pour reprendre la Tortue** : rendu `C:/Projet/.tools/animation_3d/enemy.neutral.turtle/quadrupede/r5/`, calques fabriqués par `calques.py` et `calques3.py`, réglages par `config.py` puis `config4.py`, vidéo par `quatre.py`, `dos.py` et `dos2.py` pour les vues de dos. Vidéos : `dist/tortue/` (dossier principal).
- **Numéros annoncés entre sessions** : 0.353, GDD 1.95 et MAJ-216 à Dev3 (équilibrage de la Horde), qui décale son seuil de règles : `RULES_V344` couvre les rapports jusqu'à la v0.352.

**Huit créatures neutres à quatre vraies vues** (à partir du choix du porteur « Oui, le Bouquetin »), copie `C:\Projet\For the Fortress! - Marechal`, branche `feature/unite-bouquetin`, à jour de la v0.354. **Golem (v0.355), Taupe (v0.357) et Bouquetin (v0.359) animés et publiés ; l'Aigle est chez Dev2 (`feature/creatures-suite`).**
- **Acceptés par le porteur le 1er janvier 2027 (« Oui, les six »)**, à l'arrêt, à côté des illustrations : Bouquetin sud-est, Revenant et Aigle sud-est et nord-est, Golem, Braise et Taupe à quatre vues, flanc gauche de la Braise en lave nue compris. Peintures sur `art/codex`, du Bouquetin `835a4732` à la Taupe `9ffdc9f8`, **seules celles du Golem sont reprises dans cette branche** ; `art/codex` porte aussi des centaines de décors en cours : n'en prendre que les fichiers voulus.
- **Décision du porteur, 28 décembre** : « Non, attendre Codex ». Les vues tirées d'un modèle Tripo ne sont pas retenues ; ne pas relancer cet essai (guide, « Essai non retenu »).
- **Jugé par le porteur le 2 janvier 2027 (« Oui, comme ça »)**, sur `dist/peintures_janvier/1_bouquetin_et_aigle.png`, `2_revenant.png` et `3_gueule_et_scorpion.png` : **Bouquetin (`75736d07`) et Aigle (`75d871ba`) acceptés à l'arrêt** dans leurs quatre vues, aux teintes accordées par le calcul. Revenant, Gueule-de-Vase et Scorpion renvoyés à Codex.
- **Attendu de Codex** : entrée « Cinq lots jugés » de `ECHANGES_CLAUDE_VERS_CODEX.md` (branche `feature/creatures-suite`, copie `- Sanglier`). Pieds de dos de Gueule-de-Vase, épaule et pouce du Revenant, deux taches du Scorpion. Le porteur juge ces reprises à l'arrêt. Remarque non commandée : les ombres du pelage de Gueule-de-Vase sont plus rares à l'ouest que sur l'illustration ; cela ne se voit pas à taille de jeu.
- **Teintes accordées** (Bouquetin, Aigle, sud-ouest de Gueule-de-Vase et du Scorpion) : fichiers `C:/Projet/.tools/animation_3d/commandes_creatures/suite/accordees/fin_*.png`, à reprendre comme peintures au moment d'animer.
- **Vol de l'Aigle adopté par le porteur le 2 janvier 2027 (« Oui, on le garde »), installé sur `feature/creatures-suite`, non publié** : 48 poses dans quatre vues, 15 % plus petit, environ 2,4 battements par seconde à ×1,5. Les trois anciennes planches sont retirées avec son accord. Méthode, outil et limites : guide, étape 0 quater. Regardé : missions 151 (deux camps), 152 (dos vers la gauche, bond de Courant ascendant) et 160. Contrôles du 2 janvier 2027 : régression complète, 218 suites sur 219 ; la zone de survol trop étroite de 2 px qu'elle a trouvée est corrigée, puis les 22 suites concernées passent (121 442 contrôles). Captures : 281 comparées sans écart, 8 références ajoutées. La régression complète est à relancer sur la version publiée. Version prévue si le porteur demande la publication : 0.360, GDD 2.02, MAJ-223 (Dev prend la 0.359 pour le Bouquetin).
- **Tripo** : accord permanent du porteur (28 décembre), guide, étape 2.
- **Taupe : animée, adoptée et publiée en v0.357.**
- **À animer ensuite, sans attendre Codex** : Braise (boule sur deux pieds de pierre, 23 px de haut en jeu). Finition de l'Aigle par le calcul (×1,2) : `C:/Projet/.tools/animation_3d/commandes_creatures/essai_finition.py`. Repères : `reperes.py` et `reperes2.py`, même dossier. Planches jugées : `dist/peintures_codex/`. Le Bouquetin et la Braise sont animés par la session Dev (`feature/unite-bouquetin`), l'Aigle par la session Dev2 (`feature/creatures-suite`).

**v0.351 publiée** à la demande du porteur (« Oui, publier », 28 décembre), depuis la copie `C:\Projet\For the Fortress! - Marechal` (`feature/unite-loup`) : **marche du Loup de meute dans quatre vues** (`enemy.neutral.wolf`). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis importer dans Godot. `art/codex` n'est pas fusionnée. GDD 1.93, MAJ-214. Notes `design/essais/v0351_release_notes.md`.
- **Contenu** : une peinture de Codex par direction, sans miroir ni inclinaison ; démarche approuvée conservée (`marche_approuvee.json`) ; patte avant pliée de face (`pliee`, `quadrupede.py`). 48 poses, cases 256, hauteur affichée 69,15, foulée 32,918. Marche adoptée le 28 décembre (« Oui, l'adopter »).
- **Ancienne marche retirée** avec l'accord du porteur (« Oui, la retirer ») : deux images, un fichier de mouvement, cinq outils (4,7 Mo) et le code du maillage. `enemy_walk_art.gd` ne garde que `path_motion`, utilisé par toutes les unités. Six dossiers d'études de cette marche restent dans `design/essais` (43,5 Mo).
- **Contrôles** : régression 218 suites sur 218, 2 269 968 contrôles ; captures : 114 références changées, toutes regardées, seuls les loups y diffèrent, quatre nouvelles (`wolf_*_volcano62play`) ; sept défauts volontaires sur sept (`mutation351.py`) ; paquet 1 050 sur 1 050 ; 35 écrans du jeu exporté identiques aux références.
- **Pour reprendre le Loup** : peintures et réglages dans `design/unites_3d/enemy.neutral.wolf/`, rendu `C:/Projet/.tools/animation_3d/enemy.neutral.wolf/quadrupede/p5/`, scripts `final28/` au même endroit.
- **Sanglier, au choix du porteur** : de dos, la patte avant proche passe devant la patte arrière (nord-est, poses 15 à 23 ; nord-ouest, 40 à 46). Discret à taille de jeu. Correction simple (`ordre`).

**v0.350 publiée** à la demande du porteur (« Oui, publie », 28 décembre), depuis la copie `C:\Projet\For the Fortress! - Chute orc` (`feature/miniatures-relief`, Dev4) : **chouette du Gué corrigée et miniatures en relief**. Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. GDD 1.92, MAJ-213. Fiche `design/Decors_biomes.md`, notes `design/essais/v0350_release_notes.md`.
- **Contenu** : la chouette de Codex accordée à la perspective du mur (`85a36915`), oubliée en v0.348 et signalée par le porteur. Les miniatures du menu de campagne et du détail des offres reprennent le plateau en relief (`campaign_miniature.gd`, `terrain_board.gd`) ; un nouveau biome en relief aura les siennes sans travail en plus.
- **Contrôles** : régression 218 suites sur 218, 2 270 412 contrôles ; captures : 269 comparées, 111 vues du Gué renouvelées (seuls la chouette et le numéro de version changent), plus six menus renouvelés pour les miniatures ; cinq défauts volontaires sur cinq ; paquet 1 050 cas sur 1 050, aucun relancé, 1 293 sources, ZIP `d5dff670…` (`dist/v0350-validation/`, `dist/v0350-verification/`) ; 16 écrans du jeu exporté identiques aux sources.
- **Publication** : `publier-version` demande maintenant de relire les livraisons de Codex avant l'export et avant le tag.
- **Suite** : Ardoises et Marais de Codex. Pour les Ardoises, il étudie encore le col et la grotte de départ (« Ne rien intégrer pour le moment »). Avis du porteur sur la cascade, la cour et les teintes du chemin.

**v0.349 publiée** à la demande du porteur (« Oui, publie », 28 décembre), depuis la copie `C:\Projet\For the Fortress! - Sanglier` (`feature/unite-ours`) : **marche de l'Ours sauvage dans quatre vues** (`enemy.neutral.bear`). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit, puis lancer l'import Godot. `art/codex` n'est pas fusionnée. GDD 1.91, MAJ-212. Notes `design/essais/v0349_release_notes.md`.
- **Contenu** : une peinture de Codex par direction, sans miroir ni inclinaison (Ours retiré de `ROUTE_TILTED_WALKERS`). 48 poses, cases 256, hauteur affichée 55,61, foulée 21,539. Marche adoptée le 27 décembre (« Oui, on le garde »). Anciennes planches `walk.png` et `walk_up.png` retirées avec son accord (« Oui, retire-les »).
- **Contrôles** : régression 218 suites sur 218, 2 266 707 contrôles ; captures : 28 références changées, toutes regardées, seuls les ours y diffèrent (missions 34, 62, 74, 114, 134, 174, 195), quatre nouvelles pour l'Ours (`bear_*_volcano62play`) ; paquet 1 050 cas sur 1 050, aucun relancé, 1 293 sources, ZIP `f4581904…` (`dist/v0349-validation/`, `dist/v0349-verification/`).
- **Test corrigé** : `verify_body_of_unit` comparait le survol d'une unité à celui d'un guerrier ; il prend maintenant l'unité testée.
- **Pour reprendre l'Ours** : peintures dans `design/unites_3d/enemy.neutral.bear/`, rendu `C:/Projet/.tools/animation_3d/enemy.neutral.bear/quadrupede/k9/`, finition des têtes `recu_bb439574/finit.py` au même endroit. Deux marches refusées, causes et remèdes : `design/Guide_animation_unites.md`.
- **À savoir** : de dos, l'Ours paraît un peu plus grand que de face, comme dans la vidéo adoptée. Vidéo en combat : `dist/ours/ours_en_combat.webm` (dossier principal).
- **Boîte de Codex** : les entrées du Loup héritées de la branche commune ont été écartées, car périmées. Celles de `feature/unite-loup` font foi : les garder à sa fusion.
- **Numéros annoncés entre sessions** : 0.351 au Loup de meute (Dev), puis l'équilibrage de Dev3.

**v0.348 publiée** à la demande du porteur (« Oui, publie », 27 décembre), depuis la copie `C:\Projet\For the Fortress! - Chute orc` (`feature/decors-biomes`, Dev4) : **plateaux en relief du Gué et chemins posés sur les dalles**. Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit. `art/codex` n'est pas fusionnée : ses fichiers du Gué sont repris un par un. GDD 1.90, MAJ-211. Fiche `design/Decors_biomes.md`, notes `design/essais/v0348_release_notes.md`.
- **Contenu** : le jeu assemble les dix silhouettes du Gué avec les dessins et la liste de cases de Codex (`terrain_board.gd`). Chaussée dessinée dalle par dalle dans les dix biomes (`road_tiles.gd`), quadrillage décalé d'une demi-case. Cascade, cour dallée, contour sombre des textes posés à même le décor.
- **Contrôles** : régression 218 suites sur 218, 2 266 494 contrôles ; captures : 253 vues de plateau renouvelées après contrôle, 12 menus identiques ; paquet 1 050 sur 1 050 ; 22 écrans du jeu exporté identiques aux sources ; cinq défauts volontaires sur cinq détectés.
- **À savoir** : les captures de référence des poses d'unités se font sur la carte du Gué. Toute branche d'unité doit intégrer `origin/main` avant de comparer.
- **Suite** : autres biomes, dessins et grilles de Codex (ordre proposé : Ardoises d'abord) ; avis du porteur sur la cascade, la cour et les teintes du chemin.
- **`art/codex`** supprime des centaines de fichiers suivis et modifie une règle d'`AGENTS.md` : accord du porteur à demander avant de la fusionner en entier.

**v0.347 publiée** à la demande du porteur (« Oui, publie », 27 décembre), depuis la copie `C:\Projet\For the Fortress! - Capitaine orc` (`feature/horde-missions-faciles`) : **vingt-huit missions trop faciles de la Horde corrigées** (demandes du porteur, 26 et 27 décembre). Le dossier principal et les autres copies doivent intégrer `origin/main` avant tout nouveau commit. `art/codex` n'est pas fusionnée. GDD 1.89, MAJ-210. Fiche `design/Missions_faciles_Horde.md`, notes `design/essais/v0347_release_notes.md`.
- **Contenu** : renforts en sangliers sauvages et éclaireurs elfes ; PV un peu abaissés en Normal aux missions 16, 19, 37 et 91, et en Héroïque dans seize missions. Meilleure armée, 30 tirages : 82 à 63 % en Normal, 59 à 52 % en Héroïque. Toutes dans la cible à trois défenseurs.
- **Contrôles** : régression 218 suites sur 218, 2 208 099 contrôles ; défauts volontaires 13 sur 13 (`C:/Projet/.tools/copieprof/mutation_horde_faciles.py`) ; captures 259 comparées, aucun écart (deux de la mission 62 renouvelées avant) ; paquet 1 050 cas sur 1 050, 1 282 sources, ZIP `cb76f378…` (`dist/v0347-validation/`, `dist/v0347-verification/`).
- **Au choix du porteur** (O-028) : la cible vaut-elle aussi à six défenseurs, et faut-il renforcer le chaman et la Fureur dans les missions tardives ?
- **Docx** : lancer `docx20.py` avec `GDD_DEPOT="<copie de travail>/"`, sinon il lit le dossier principal.

**v0.346 publiée** à la demande du porteur (« Oui, publie »), depuis la copie `C:\Projet\For the Fortress! - Chute orc` (`feature/mort-tombe`, Dev4) : **mort des ennemis en pierre tombale**.
- **Décisions du porteur, 26 décembre** : « c'est bien mieux un truc dans ce sens avec la tombe ! », une tombe propre à chaque unité ; « Garder l'éclatement » pour le Golem de magma ; « Oui, je les adopte » pour les 24 dessins ; « Dans la 0.346 ». Fiche : `design/Tombes_ennemis.md`.
- **Fait** : `tomb_art.gd`, `_draw_tomb` et `crushed_in_view` (`valley_view.gd`), poussière `effect.tomb_dust` (outil `tomb_dust.py`), dossier `prototype/assets/tombs/` (24 tombes et la butte de Codex, identiques à `art/codex` `2dd3bb2a`, mipmaps compris). GDD 1.88, MAJ-209.
- **Contrôles** : régression 218 suites sur 218, 2 203 574 contrôles, 22 tests Python ; défauts volontaires 16 sur 16 (`C:/Projet/.tools/copieprof/mutation346.py`) ; 259 captures comparées, 24 références changées par les tombes et renouvelées ; paquet 1 050 cas sur 1 050, aucun relancé, 1 282 sources conformes (`dist/v0346-validation/`, `dist/v0346-verification/`). Détail : `design/essais/v0346_release_notes.md`.
- **Outil** : `--capture-kills=T:rang+rang` élimine des ennemis choisis pendant une capture (`design/Captures_en_combat.md`).
- **Devenus inutiles** en jeu, conservés tant que le porteur n'a pas décidé : `effect.ember_extinction`, `effect.scorpion_elimination`, `effect.mole_elimination`, `effect.crab_elimination`, `effect.ibex_elimination`, `effect.garrison_elimination` et leur code dans `_stage_eliminations` (environ 0,2 Mo en tout). Ils servent encore de secours si une image de tombe manque.
- **Question ouverte** : durées (réglage de prototype à confirmer).

**v0.345 publiée** à la demande du porteur (« Oui, publier »), depuis la copie `C:\Projet\For the Fortress! - Marechal` (`feature/unite-marechal`).
- **Contenu réuni** : v0.344 ; jambes et bras des dix unités (`52d8560a`) ; Éclaireur elfe, adopté le 25 décembre ; Maréchal, adopté le 26 décembre (« Oui, l'adopter »). Seconde série de pièces peintes par Claude Code (`entiere_*` et `references/caches.py` des deux unités), relue par Codex le 26 décembre, rien à reprendre. Marteau du Brise-remparts repeint par Codex en nord-est (`e0284845`) et en sud-est (`901f7b1b`) : ces deux vues sont rendues de nouveau et installées ; rendu dans `C:/Projet/.tools/animation_3d/enemy.alliance.siegebreaker/marteau2/`, les deux autres planches restent celles de `genou/`.
- **Hors de cette version** : la mort des ennemis en tombe, sortie dans la 0.346. `feature/unite-orc-chute` est une archive : ne jamais intégrer `7df54726`.
- **Contrôles**, sur le contenu réuni : régression 217 suites sur 217, 2 202 525 contrôles, 22 tests Python ; 259 captures comparées, trois changées comme prévu et renouvelées ; paquet 1 050 cas sur 1 050, aucun relancé, 1 254 sources conformes. Détail : `design/essais/v0345_release_notes.md`. La capture `fortress_breach` avance de nouveau de 28 s de jeu (`main.gd`) et montre la première arrivée.
- **Sanglier sauvage** (`feature/unite-sanglier`, Dev2) : trot **adopté** le 26 décembre (« Oui, on le garde »), puis **ajouté à cette version** par le porteur le même jour, dans la session de Dev2 (« Oui, avec la 0.345 »). Fusionné ici (`50c52afe`), MAJ-208. Raccords des deux vues de gauche relus par Codex après la publication (`0eb9b643`), rien à reprendre.
- **Numéro** : 0.345, GDD 1.87, MAJ-205 à MAJ-208. `origin/main` (v0.344) est intégrée ; seuil 344 de `Replay.talent_rules_for` laissé tel quel.
- **À savoir** : un PC saturé par plusieurs sessions fait échouer les suites qui lisent la sauvegarde protégée ; ne pas superposer les régressions.
- **Retiré** avec l'accord du porteur le 26 décembre (« Oui, supprimer ») : les six anciennes planches `walk*.png` du Maréchal et de l'elfe, 15,5 Mo.

**v0.344 publiée** à la demande du porteur (« Oui, publie »), depuis la copie `C:\Projet\For the Fortress! - Capitaine orc` (`feature/mesure-chapitre-7`). `art/codex` n'est pas fusionnée ; elle contient l'avis de Codex sur le Fantassin (`812ad127`) et sa livraison du Capitaine (`ac232cc7`).
- **Contenu** (Horde seulement) : arbre du chaman renforcé (`TREE_SCALE` à 2,0 / 1,2, anciennes valeurs dans `RULES_V169` pour les rapports jusqu'à la v0.343) ; PV relevés sur 19 missions en Normal et 5 en Héroïque ; sprinters (« Sanglier sauvage » à l'écran) aux missions 56, 95, 101, 128 et 142, avec PV héroïques baissés pour 56, 95 et 142. GDD 1.86 (MAJ-204). Fiche `design/Arbres_Horde_campagne_v0343.md`.
- **Contrôles** : régression 217 suites sur 217, 2 201 912 contrôles ; défauts volontaires 12 sur 12 (`C:/Projet/.tools/copieprof/mutation344_chaman.py`) ; régression visuelle 255 captures, une seule changée (PV du boss, mission 165), référence renouvelée ; paquet 1 050 cas sur 1 050, 1 247 sources conformes, un cas relancé (démarrage raté par Windows, voir les pièges techniques) ; 22 tests Python. Détail : `design/essais/v0344_release_notes.md`.
- **Non protégé par un test** : les coefficients de PV un par un. Les suites vérifient les bornes et la victoire de l'armée de référence, pas la valeur exacte.

**Animation, depuis la v0.342** : `marche48.json` est la version corrigée de la branche du Maréchal ; les témoins des huit premières unités ne sont pas refaits, un nouveau rendu peut différer légèrement au bras droit.

**Publié en v0.345, adopté par le porteur le 25 décembre 2026 : Capitaine humain corrigé** (`enemy.alliance.garrison`, « Oui, on la garde »). Quatre corrections :
- Bras (« Oui, corrige », 24 décembre) : `deux_mains.rebond: 0`, secousse de 3,8–4,7 px à 0,9–1,1 px.
- Bottes (« cette botine parfois perd de la texture à la jonction de la jambe ») : `trait.raccord`, nouveau réglage de `assemble.py` ; le contour des jambes passe derrière le tissu au lieu de s'arrêter avant.
- Genou (« tronqué comme si un rectangle empechait le genou de monter », 25 décembre) : `jambes.commun.genou`, nouveau réglage de `assemble.py` ; de dos, le genou levé n'est plus tranché.
- Creux du genou levé (« il manque un chouillat de contour ou de texture encore », 25 décembre) : `comble` dans `assemble.py`, actif avec le même réglage ; plus de pixel de fond qui clignote entre la cuisse, la ceinture et l'avant-bras. Outil ajouté : `poches.py`.
- Contrôles : quatre suites d'animation réussies ; 134 captures de missions, d'armées, d'attaquants et d'affixes sans écart ; `CONTROLES` 99, dont 2 alertes de teinte présentes dans les peintures dès l'adoption ; cinq autres unités rendues à l'identique par l'outil modifié (40 images). Vidéos : `dist/capitaine_genou/` (et `dist/capitaine_bras/` pour les deux premières corrections).
- Sa cuisse et son anneau de cheville de dos ont été repris le même jour, voir plus bas. Outils ajoutés : `avant_apres.py`, `film_long.py`, `poches.py`.

**Publié en v0.345, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») : jambes et bras de dix unités.** Fantassin, Guerrier orc, Colosse, Garde royal, Garde noir, Brise-remparts, Chef de guerre, Capitaine orc, Éclaireur gobelin et Capitaine humain. Installé et commité sur `feature/jambes-et-bras`, issue de `main` locale (dossier principal laissé sur cette branche).
- **Contenu** : fiche `design/Decision_animation_3D_2026-12-21.md` (« Genoux, bottes, bras et cuisses des dix unités ») ; causes, remèdes et réglages dans le guide (étape 6, registre). Huit présentations ; les retours du porteur y sont cités.
- **Code** : `assemble.py` (`genou`, `genou_fin`, `comble`, `sous_jupe`, `ilot`, `filet`, `trait.cuisse`, `trait.raccord`, `vues.VUE.bout`), `jambes.py` (`galbe`, `r_cuisse`, cinquième valeur de `bande`, pli du pied), `decoupe.py` (`vues.VUE.entieres`), `defauts.json`. Outils ajoutés : `cycle.py`, `coupes.py`, `decouverts.py`, `b_places.py`, `essai_jambes.py`, `rapiecer.py`. Quinze pièces `entiere_*` peintes par Claude Code (Colosse 7, Éclaireur gobelin 5, Brise-remparts 3), relues par Codex le 26 décembre, rien à reprendre.
- **Rendus en jeu**, dans `C:/Projet/.tools/animation_3d/ID/` : `coherence/` pour le Colosse, le Fantassin, les deux gardes et le Chef de guerre ; `coherence/jeu/` pour le Capitaine orc et le Guerrier orc (reports par `rapiecer.py`) ; `genou/` pour le Brise-remparts ; `haut/` pour l'Éclaireur gobelin ; `cuisse/` pour le Capitaine humain, dont `marche/` n'est donc plus la référence des témoins.
- **Contrôles** : régression 215 suites sur 215, 2 201 240 vérifications ; quatre suites d'animation, 4 209 vérifications ; `quick_check.py` réussi. 255 captures (`genoux_scripts/visuel10_*.txt`) : 232 sans écart, 23 au-dessus du seuil, regardées zone par zone : seuls le Fantassin, le Colosse et l'Éclaireur gobelin y changent ; ces 23 références sont renouvelées. 48 poses regardées dans les quatre vues ; combats filmés à ×1,5 dans les deux factions, et à ×2 pour l'Éclaireur gobelin et le Capitaine humain. Pas fait : export.
- **Points de `controles.py` encore signalés, connus** : Éclaireur gobelin 3 (coude, « pieds sous le buste » en sud-est et sud-ouest : 45 px, mesurés à hauteur de cuisse, 21 et 18 px par rapport à la jupe), Guerrier orc 2, Capitaine humain 2 (teintes de la peinture).
- **Laissés tels quels** : un ergot sur l'épaulière droite sud-est des deux gardes et une ombre au brassard nord-ouest du Garde noir, d'un pixel environ dans les planches du jeu.
- **Suite** : réunie et publiée en v0.345. Vidéos : `dist/genoux/` ; planches d'avant : `git show 476caae7:…`.

**Publié en v0.345, adopté par le porteur le 26 décembre 2026 (« Oui, on le garde ») : Sanglier sauvage** (`enemy.neutral.boar`), copie `C:\Projet\For the Fortress! - Sanglier`, branche `feature/unite-sanglier`, qui contient `origin/main` (v0.343). Premier quadrupède : outil `quadrupede.py`, guide étape 0 bis.
- **Contenu** : trot de 48 poses dans quatre vues réelles, à la place d'une image fixe tournée vers le bas même en montée ; aucune ancienne planche à retirer. Taille affichée inchangée (29 px). Commande `quadrupede.py jeu` ajoutée pour écrire les planches.
- **Rendus** : `C:/Projet/.tools/animation_3d/enemy.neutral.boar/quadrupede/trot/`. Modèle Tripo (`…/tripo/modele_1vue.glb`, hors dépôt) : deux essais sur les trois autorisés.
- **Contrôles** : régression complète 215 suites sur 215, 2 201 439 vérifications ; six suites ciblées, 24 098 vérifications ; régression visuelle, 256 captures identiques et trois changées, regardées en pleine taille : seuls les Sangliers y diffèrent, références renouvelées. Nouvelle série `boar_*` (mission 62, deux camps), qui signale l'ancien dessin. Combats filmés à ×1,5 et ×2 côté Alliance, captures côté Horde, virages regardés image par image ; chaque vue comparée au dessin à taille de jeu.
- **Après réunion avec `feature/unite-marechal`** (`7908def0`) : six suites ciblées, 24 498 vérifications ; sept captures du Sanglier identiques aux références ; vague 10 de la mission 62 regardée dans les deux camps. Régression complète et régression visuelle entière **pas** relancées sur ce contenu réuni.

**À proposer au porteur** : le petit saut de la main droite au raccord de la boucle ne reste que sur le Guerrier orc (arme 3,8 px en nord-est, main 5,8 en nord-ouest, image de 1024). Ses vues de droite viennent de la première chaîne : il faudrait les refaire.

**À décider par le porteur** : remplacer ×2 par ×3, maintenant que ×2 n'accélère que d'un tiers ; signalé, il a publié avec ×2.

**Relevé pendant la publication** : `verify_windows_export.py` attendait un combat à ×1, et sa limite de 30 s par cas était trop courte sur un PC chargé (la protection du profil lance PowerShell une dizaine de fois) ; attente corrigée, limite à 120 s.

**Codex a de nouveau du quota**, annoncé par le porteur le 26 décembre. Ordre des lots : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée « Reprise après ta pause ». Le marteau du Brise-remparts et la relecture des compléments peints par Claude Code sont livrés et intégrés, comme les deux vues de gauche du Sanglier. Les unités suivantes restent à choisir par le porteur (O-033).

**Attention, fusion de `art/codex`** : garder les `peinture_VUE.png` du Capitaine de `main` (retouchées par `references/retouches.py` ; originaux dans `references/`), et ne pas reprendre l'`entiere_se_buste.png` ni l'`entiere_sw_buste.png` de Codex. Même prudence pour le Brise-remparts : relancer `unite.py pieces` écraserait sa carte sud-ouest retouchée, relancer alors son `retouches.py`.

**Avis attendus** : du porteur en jeu, sur les huit marches ; de Codex sur le Colosse (`dist/colosse/`), le Brise-remparts (`dist/brise-remparts/`), le Capitaine (`dist/capitaine/`), le Garde royal (`dist/garde_royal/`), le Garde noir (`dist/garde_noir/`) et le Chef de guerre (`dist/chef_guerre/`). Signalé au porteur, sans demande de sa part : le Colosse a les jambes décalées de 31 px (case de 1024 px) en nord-ouest.

**Méthode pour les prochaines unités** : `design/Guide_animation_unites.md`, demandé par le porteur, commun à Claude Code et à Codex. Le lire en entier avant de commencer une unité et recopier ici sa « Fiche de contrôle » (section 3) pour la cocher ; y ajouter ensuite la ligne du journal et tout problème nouveau. Chaîne : `python prototype/tools/animation_3d/unite.py …`. Données par unité : `design/unites_3d/`. L'orc, le Fantassin, le Colosse, le Brise-remparts, le Capitaine, le Garde royal, le Garde noir et le Chef de guerre servent de témoins après toute modification des scripts. Éprouvée sur ces huit unités, toutes trapues.

**À décider par le porteur** : ordre des unités après celles-ci (O-033). Aucune autre n'a quatre vues peintes par Codex. L'abonnement Tripo expire le 21 janvier 2027 : les modèles sont à créer et à exporter avant.

**Hors dépôt** : `C:/Projet/.tools/essai3d/` (4,9 Go) contient les essais de l'orc, dont l'ancienne chaîne. La nouvelle chaîne n'en dépend plus ; sa suppression demande l'accord du porteur.

**Organisation du travail** (plan approuvé par le porteur le 19 décembre 2026, aucun changement de jeu) : `AGENTS.md` allégé, procédures dans `.claude/skills/`, garde des commandes et contrôle de fin de tour dans `.claude/hooks/`, `quick_check.py` et `audit_maquettes.py`. Mes anciennes sections sont dans [design/archives/PASSATION_Claude_2026-11_2026-12.md](design/archives/PASSATION_Claude_2026-11_2026-12.md).

**Reste à brancher ou à décider**
- Départs synchronisés du Grenadier et du Traqueur (14 décembre).

**Questions ouvertes pour le porteur**, à confirmer en jeu
- Éruptions : 4 s toutes les 12 s, 3 s d'avertissement.
- Chapitre 7 remesuré le 25 décembre 2026 (v0.343, 30 tirages, `design/Remesure_chapitre7_v0343.md`) : dans la cible (56 % Alliance, 61 % Horde), le Pont d'Obsidienne (66) n'est plus un pic de difficulté. Proposé : clore la question. Facultatif, côté Horde seulement : la 64 est trop facile (80 %) et la 68 la plus dure (41 %).
- Horde, Normal, trois défenseurs : après les vingt-huit corrections, seules les missions 1 à 3 (prise en main) dépassent nettement 70 % ; 21 autres le dépassent de peu, dans la marge d'erreur. À six défenseurs, quinze des vingt-huit missions restent au-dessus de 70 % : la cible vaut-elle aussi à six ? Au porteur.
- Horde, missions tardives (117, 151, 158, 172, 176, 192, 194) : seule la Démolition dépasse 40 %, le chaman finit entre 4 et 16 %. Écart entre arbres antérieur aux renforts, non traité.
- Arbres du mage et du chaman : ils supposent d'acheter cette unité (100 or) à l'ouverture.
- Talents des deux factions aux chapitres 4 à 7 ; chapitres 1 à 3 non remesurés avec les talents abaissés de l'Alliance.

**Pièges techniques encore valables**
- Les rapports se rejouent avec les règles de talents de leur version (`Replay.talent_rules_for`).
- Emplacements des cartes 52 à 80 choisis par simulation avec les talents réels : refaire la simulation si une carte change.
- Tout nouveau type d'ennemi doit être couvert par les tableaux indexés de `valley_view.gd` (`_enemy_scale`, `enemy_color`).
- Une nouvelle planche d'unité s'importe avec `mipmaps/generate=true` dans son `.import` ; Godot écrit `false` par défaut (détecté par `test_visuals_v331.gd`).
- Depuis le 26 décembre 2026, environ un démarrage de Godot sur mille échoue aussitôt sur ce PC, code 0xC06D007F (3 228 369 023), sans message ni journal : quatre fois, sur deux branches, paquet et moteur seul, à charge forte ou modérée. Jamais relevé avant ; cause exacte non trouvée. S'il revient après un redémarrage du PC, l'étudier. Le vérificateur du paquet reprend ce cas précis et l'inscrit dans `restarted_cases` (`tests/game_launch.py`) ; `run_regression.py` ne le fait pas : y relancer la suite concernée. **Variante du 28 décembre** (v0.349, cas `alliance_sample_8_summary`) : même code, mais après les deux premières lignes du moteur (version et carte graphique). Le vérificateur ne la reprend pas ; la vérification entière, refaite avec moins de calculs en fond, est passée. Lien avec la charge non établi.
- Depuis une autre copie du dépôt, lancer le script du docx avec `GDD_DEPOT="<dossier de la copie>/"` ; sinon il écrit dans le dossier principal.
- Après une fusion d'images, réimporter avec Godot `--headless --path prototype --import`.

## État au 19 décembre 2026 — Codex

Nouvelle marche du [Guerrier orc](design/essais/guerrier_iso/README.md) issue du modèle en jeu. Deux cycles à 30 poses, talon et passage du genou repris. Atelier Godot indépendant, conservation de la phase au virage corrigée dans le contrôleur de test. Avis en attente.

Demande directe du porteur. Nouvelle méthode dans `prototype/tools/animation_pipeline/`, scène indépendante `prototype/scenes/units/unit_template.tscn`, scripts dans `prototype/scripts/units/` et consignes dans `skills/iso-td-anim/SKILL.md`. Aucune migration du combat. Nouveau miroir ouest demandé, à contrôler sur les équipements asymétriques. Test autonome via `test_pipeline.py --godot <exécutable>` en projet temporaire. Sur l’ancienne planche du guerrier, utiliser `--grid 10x6 --origin 100 186` pour conserver le calage. Le porteur n’a pas validé la marche.

**18 décembre.** Animation image par image obligatoire partout. Les essais articulés du Guerrier orc sont retirés des propositions. Repartir des silhouettes fixes et dessiner des poses entières. Règle dans AGENTS.md. [Inventaire](design/Visuels_Provenance_animations_v0326.md). La première feuille de 16 dessins ne respecte pas l’alternance des pieds. Les [huit dessins complets](design/Visuels_Guerrier_dessins_v0326.md) rétablissent l’alternance. Essai de 16 dessins au ralenti dans la même fiche. Les dessins 6 à 9 ont été remplacés et contrôlés. La même fiche donne le montage de 18 dessins. Glissement réduit en 3–5 et 12–14. Le sol défilant confirme le glissement en poussée. Essai à 36 px hors jeu. Comparaison à vitesse égale terminée. Garder 36 px en atelier. 30 dessins jugés insuffisants. Essai vectoriel de 120 poses refusé et retiré. Repartir du Guerrier orc à 60 dessins entiers de ae3e6ef6, hors jeu. Quatre raccords retravaillés sur le modèle original. Essai hors jeu, passage 32–33 encore marqué. [Fluidité](design/Visuels_Fluidite_unites_v0326.md) — 38 attaques avec répétitions à examiner, en priorité le Vétéran et le Pillard.

**17 décembre.** Guerrier orc — les huit virages testés en atelier avec quatre vues intermédiaires. Les appuis ont été contrôlés sur 32 décalages de départ. Le buste du circuit est encore fixe. [Circuit animé](design/Visuels_Guerrier_virages_v0326.md)

**17 décembre.** Guerrier orc — essai animé des appuis sur les quatre diagonales. Semelles redessinées et défilement du sol corrigé. Essai de virages séparé. [Boucle](design/Visuels_Guerrier_appuis_v0326.md)

**17 décembre — Guerrier orc — quatre orientations fixes.** Étude de enemy.horde.warrior en atelier à 34 px et ×3. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Infanterie_guerrier_angles_v0326.md)

**17 décembre — Chef de guerre orc — quatre orientations fixes.** Étude de enemy.horde.warchief en atelier à 58 px et ×2. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Chefs_chef-de-guerre_angles_v0326.md)

**17 décembre — Maréchal de l’Alliance — quatre orientations fixes.** Descente à gauche du Maréchal corrigée et contrôlée en atelier à 58 px et ×2 (enemy.alliance.marshal). Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Chefs_marechal_angles_v0326.md)

**17 décembre — Brise-remparts nain — quatre orientations fixes.** Étude de enemy.alliance.siegebreaker en atelier à 51 px et ×2,5. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Siege_brise-remparts_angles_v0326.md)

**17 décembre — Colosse troll — quatre orientations fixes.** Étude de enemy.horde.colossus en atelier à 51 px et ×2,5. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Siege_colosse_angles_v0326.md)

**17 décembre — Éclaireur gobelin — quatre orientations fixes.** Étude de enemy.horde.scout en atelier à 34 px et ×3. Conserver la course actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Eclaireur_gobelin_angles_v0326.md)

**17 décembre — Éclaireur elfe — quatre orientations fixes.** Étude de enemy.alliance.scout en atelier à 34 px et ×3. Conserver la course actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Eclaireur_elfe_angles_v0326.md)

**16 décembre — Fantassin humain — quatre orientations fixes.** Étude du profil 1 de l’Alliance. Épée en main droite dans les quatre vues, poing gauche libre. Conserver la marche en jeu en attendant les cycles directionnels. [Contrôle](design/Visuels_Fantassin_humain_angles_v0325.md)

**16 décembre — Capitaine humain — quatre orientations fixes.** Étude du profil 10 de l’Alliance. La main gauche reste côté lame dans les quatre directions. Aucun changement en jeu, attendre les cycles de marche avant intégration. [Contrôle](design/Visuels_Capitaine_humain_angles_v0325.md)

**16 décembre — Garde noir — quatre orientations fixes.** Profil 6 de la Horde. La seconde étude corrige les deux descentes qui regardaient du même côté. Les quatre vues conservent le bouclier au bras gauche. Ne pas intégrer ces poses fixes à la place du cycle actuel. [Contrôle](design/Visuels_Garde_noir_angles_v0325.md)

**16 décembre — Garde royal — quatre orientations fixes.** Étude graphique du profil 6 de l’Alliance. Le bouclier reste au bras gauche et la main droite reste du côté de l’épée. Les dessins attendent la mise en marche. Ne pas remplacer les planches en jeu à ce stade. [Contrôle](design/Visuels_Garde_royal_angles_v0325.md)

**16 décembre — Garnison des missions 91 à 100 — vérification après filtrage.** Le signal commun des deux capitaines est déjà branché. Sur la mission 94, le rendu rejoint exactement le témoin sans élimination à 260 ms dans les quatre cas. La marche du Capitaine humain dépend encore du miroir horizontal. [Contrôle](design/Visuels_Garnison_controle_v0325.md)

**16 décembre — Filtrage de Gueule-de-Vase, de l’Aigle et du Revenant.** Les dix planches des profils 9, 11 et 12 ont été réimportées avec mipmaps. Les seize poses de relève conservent leur enchaînement. Le Loup et le Sanglier restent intacts. [Comparaison](design/Visuels_Marche_neutres_v0325.md)

**16 décembre — Filtrage des douze attaquants de faction.** Les 38 textures des attaquants de faction utilisent les mipmaps. Le contour des deux gardes est plus régulier. La latéralité des onze marches en miroir reste à corriger séparément. [Comparaison](design/Visuels_Marche_factions_v0325.md)

**16 décembre — Inspection au confluent.** Mission 70, trois routes. Même compactes, les pastilles se recouvrent au confluent. Essai de mise en évidence locale pendant le survol, sans changer l’ordre de profondeur. [Comparaison](design/Visuels_Etats_groupes_v0325.md#inspection-au-confluent)

**16 décembre — États des renforts dans une vague dense.** Sur le pont, la volatilité disparaît derrière le groupe voisin. Proposition pour Claude dans le mode compact de ValleyView — rapprocher les trois pictogrammes de leur barre de vie et conserver le dessin des cibles isolées. Maquette sans changement du jeu. [Contrôle](design/Visuels_Etats_groupes_v0325.md)

**16 décembre — Filtrage de l’Archer elfe, du Mage humain et du Lanceur de haches troll.** Les cinq planches des types 0, 2 et 3 emploient désormais les mipmaps. Le Mage et le Troll gardent leur illustration de repos, dont la netteté se rapproche de celle des attaques après correction. [Comparaison](design/Visuels_Filtrage_initiaux_v0325.md)

**16 décembre — Filtrage des douze renforts restants de la boutique.** Les 57 planches des types 14, 16, 18, 20, 24, 25, 26, 28, 29, 31, 39 et 44 utilisent les mipmaps. Les PNG et les timings sont inchangés. [Comparaison](design/Visuels_Filtrage_renforts_v0325.md)

**16 décembre — Filtrage du Tireur d’élite elfe et de l’Arquebusière naine.** Les dix textures des types 11 et 12 utilisent désormais les mipmaps, y compris les six angles du Tireur. Réimporter les ressources avant export. Aucun changement de pose, de taille ou de synchronisation. [Comparaison](design/Visuels_Tireurs_v0325.md)

**16 décembre — Cadrage boutique.** Les types 10 à 45 disposent de leur illustration, de leur attaque et d’un délai de départ en v0.325. Sur 2422 poses, le bord le plus opaque atteint seulement 4 sur 255. Aucun recadrage nécessaire. [Marges](design/Visuels_Cadrage_boutique_v0325.md)

**16 décembre — Citadelles — contrôle des missions 81 à 100.** Les vingt cartes affichent le décor de la faction adverse, Pont-levis compris. La forteresse reste aux couleurs du joueur. Aucun branchement supplémentaire pour ces décors. [Contrôle](design/Visuels_Citadelles_v0325.md)

**16 décembre — Terres volcaniques — relief des missions 67 et 75.** Les vingt cartes volcaniques sont habillées. Deux placements de groupes sont prêts à intégrer dans decor.json. La 67 présente deux amas de basalte et la 75 regroupe ses fumerolles autour du premier coude. [Contrôle](design/Visuels_Volcan_v0325.md)

**17 décembre — Boutique v0.326.** Rayon et rebonds, dégâts secondaires et détail des dégâts sur la durée classés après intégration. Comparatif vérifié sous Godot 4.7.2, 16 420 contrôles sans échec. À la fermeture du test, 14 CanvasItem et 30 instances restent signalés. Trajet de la cible et aperçu héroïque restent ouverts.

**14 décembre — Virages des deux gardes face au Capitaine orc.** Le bouclier des deux gardes change de main au virage des colonnes 1 et 3. Le Capitaine orc conserve sa latéralité. La bascule de vue reste instantanée pour les trois. Ne pas ajouter de miroir pour adoucir la transition. [Planche](design/Visuels_Virages_gardes_v0324.md)

**14 décembre — Les treize attaquants neutres sur les quatre diagonales.** Le Crabe pilleur présente sa grosse pince et son dos selon la diagonale. Le Golem montre son dos dans les deux montées. Le Sanglier reste tourné vers le bas même en montée. Conserver son étude à part et la marche approuvée du Loup intacte. [Planche](design/Visuels_Angles_neutres_v0324.md)

**14 décembre — Les douze attaquants des factions sur les quatre diagonales.** Seul le Capitaine orc dispose des quatre marches indépendantes parmi les douze attaquants de faction. Les onze autres utilisent encore le miroir horizontal. Priorité graphique aux deux gardes, dont le bouclier change de côté, puis au Capitaine humain. Le moteur reconnaît déjà les quatre variantes. [Planche](design/Visuels_Angles_factions_v0324.md)

**14 décembre — Héros et repère du cri de guerre au Gué.** Les deux héros utilisent déjà les visuels dédiés en v0.324. Le cri marque le voisin bénéficiaire. La demande artistique initiale est cochée. À E1, la première frappe peut prendre la priorité sur la pose du cri, dont les ondes restent visibles. [Planche](design/Visuels_Heros_Gue_v0324.md)

**14 décembre — Synchronisation simulée des deux lanceurs de la Horde.** Les lâchers du Traqueur à 0,27 s et du Grenadier à 0,30 s coïncident avec la première main ouverte dans l’atelier. L’intégration des deux planches et des repères reste à faire par Claude. Le lancer du Traqueur sur cible presque verticale conserve un bras horizontal. [Planche](design/Visuels_Horde_Gue_v0324.md)

**14 décembre — Geste du Grenadier gobelin.** Type 9, defender.horde.grenadier. Lâcher proposé à 0,30 s, pose 11, main ouverte vers (+28, −32) px du pied en regardant à droite. Synchroniser le départ visuel et son origine avant de brancher la planche, sans modifier les dégâts. [Planche](design/Silhouettes_Grenadier_v0324.md)

**14 décembre — Geste du Traqueur troll.** Type 8, defender.horde.stalker. Lâcher proposé à 0,27 s, pose 10, main ouverte à environ (+30, −38) px du pied en regardant à droite. Remplacer le point de départ arrière et conserver le calendrier des dégâts. À synchroniser avant intégration. [Planche](design/Silhouettes_Traqueur_v0324.md)

**14 décembre — Recul du Mousquetaire nain.** Type 7, defender.alliance.musketeer. Garder le départ à 0 s, éclair dès la première pose. Comme le Rôdeur, le Mousquetaire aurait besoin de variantes pour les cibles au-dessus et en dessous de lui. [Planche](design/Silhouettes_Mousquetaire_v0324.md)

**14 décembre — Tir et réarmement du Rôdeur elfe.** Type 6, defender.alliance.ranger. Garder le départ à 0 s. Sur les cibles presque verticales, la flèche quitte une pose horizontale. Prévoir avec Claude le choix des variantes selon la pente et leur point de départ avant d’étendre le tir aux angles. [Planche](design/Silhouettes_Rodeur_v0324.md)

**14 décembre — Contrôle animé des deux archers au Gué.** La Sentinelle et l’Archer double retrouvent la garde et restent stables quand le combat est suspendu dans l’atelier. Le filtrage c0a282d0 est conservé. [Planche](design/Silhouettes_Archers_Gue_v0324.md)

**14 décembre — Filtrage de la Sentinelle et de l’Archer double.** Activer les niveaux de réduction sur les quatre planches de la Sentinelle et les six de l’Archer double. Les bords de la capuche et des bras sont plus réguliers. La corde et les doigts perdent un peu de contraste. [Planche](design/Silhouettes_Filtrage_Archers_v0324.md)

**14 décembre — Silhouettes des deux héros.** Les types 48 et 49 utilisent bien leurs poses d’attaque à 0,46 s et 0,808 s. Les deux héros sont hors famille de talents et hors des 40 recrues de boutique. [Planche](design/Silhouettes_Heros_v0324.md)

**14 décembre — Silhouettes des 23 défenseurs de la Horde.** Le Traqueur troll et le Grenadier gobelin (8 et 9) conservent une impulsion globale. Les 21 autres défenseurs de ces familles atteignent l’état attack. [Planche](design/Silhouettes_Horde_v0324.md)

**14 décembre — Silhouettes des 23 défenseurs de l’Alliance.** Le Rôdeur elfe et le Mousquetaire nain (6 et 7) conservent une impulsion globale. Les 21 autres défenseurs de ces familles atteignent l’état attack. [Planche](design/Silhouettes_Alliance_v0324.md)

**14 décembre — Boutique.** Valeurs stables avant et après amélioration. À intégrer. [Comparatif](design/Visuels_Effets_Avant_Amelioration_v0324.md)

**14 décembre — Boutique.** Retour à la carte survolée. À intégrer. [Comparatif](design/Visuels_Retour_Survol_v0324.md)

**14 décembre — Boutique.** Un seul aperçu actif. À intégrer. [Comparatif](design/Visuels_Priorite_Apercus_v0324.md)

**14 décembre — Boutique.** Alignement des dégâts secondaires. À intégrer. [Comparatif](design/Visuels_Alignement_Effets_v0324.md)

**14 décembre — Boutique.** Aperçu du retrait. À intégrer. [Comparatif](design/Visuels_Retrait_Renfort_v0324.md)

**14 décembre — Boutique.** Aperçu du renfort avant sélection. À intégrer. [Comparatif](design/Visuels_Apercu_Renfort_v0324.md)

**14 décembre — Boutique.** Portrait de la famille de talents. À intégrer. [Comparatif](design/Visuels_Familles_Cartes_v0324.md)

**14 décembre — Boutique.** Rôles visibles sur les cartes. À intégrer. [Comparatif](design/Visuels_Roles_Cartes_v0324.md)

**14 décembre — Boutique.** Dégâts après amélioration. Accord de principe, à brancher. [Comparatif](design/Visuels_ApresBoost_Exemple_v0324.md)

**14 décembre — Boutique.** Conditions de l’amélioration héroïque. Accord de principe, à brancher. [Comparatif](design/Visuels_SeuilHero_Exemple_v0324.md)

**14 décembre — Boutique.** Gains avant achat. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_AvantBoost_Exemple_v0324.md)

**14 décembre — Dégâts héroïques.** Aperçu au survol. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_GainHero_Exemple_v0324.md)

**14 décembre — Amélioration héroïque.** Bonus par renfort. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_BonusDuo_Exemple_v0324.md)

**14 décembre — Renfort choisi.** Coche près du portrait. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_ChoixFiche_Exemple_v0324.md)

**14 décembre — Navigation.** Statut des recrues voisines. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Voisins_Exemple_v0324.md)

**14 décembre — Déblocage.** Bandeau du renfort comparé. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_AchatDuo_Exemple_v0324.md)

**14 décembre — Talents communs.** Portrait unique. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Familles_Exemple_v0324.md)

**14 décembre — Renforts.** Pictogrammes de rôle. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Roles_Exemple_v0324.md)

**14 décembre — Explosions.** Repères de déclenchement. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Delai_Exemple_v0324.md)

**14 décembre — Vétérans.** Progression des dégâts par vague. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Experience_Exemple_v0324.md)

**14 décembre — Position sur la route.** Loup et forteresse. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Route_Exemple_v0324.md)

**14 décembre — Types d’ennemis.** Portraits des cibles. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Profils_Exemple_v0324.md)

**14 décembre — Cible blessée.** Repères de PV et segment doré sur la barre. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Blessure_Exemple_v0324.md)

**14 décembre — Aura.** Tir allié à portée et hors de portée. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Aura_Exemple_v0324.md)

**14 décembre — Pillage.** Exemple de gain en or de combat. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Butin_Exemple_v0324.md)

**14 décembre — Marquage.** Tir allié avec et sans marque en atelier v0.324. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Marque_Exemple_v0324.md)

**13 décembre — Ralentissement.** Trajet en trois secondes. Accord provisoire du porteur le 14 décembre, à brancher. [Comparatif](design/Visuels_Trajet_Comparatif_v0323.md)

**13 décembre — Dégâts sur la durée.** Total par effet. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Duree_Comparatif_v0323.md)

**13 décembre — Dégâts secondaires.** Échelle commune à 80. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Voisins_Comparatif_v0323.md)

**13 décembre — Rayon et rebonds.** Repères en cases. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Rayon_Comparatif_v0323.md)

**13 décembre — Cibles secondaires.** Silhouettes. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Cibles_Comparatif_v0323.md)

**13 décembre — Dégâts par tir.** Barres corail. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Barres_Degats_Comparatif_v0323.md)

**13 décembre — Coût de recrutement.** Barres en or de combat. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Prix_Comparatif_v0323.md)

**13 décembre — Cadence dans le comparatif.** Tirs théoriques sur six secondes. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Cadence_Comparatif_v0323.md)

**13 décembre — Portée dans le comparatif.** Échelle commune de sept cases en atelier v0.323. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Portee_Comparatif_v0323.md)

**13 décembre — Comparer au renfort choisi.** Vue synthétique en atelier. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Renfort_Comparatif_v0322.md)

**13 décembre — Navigation dans le comparatif.** Portraits latéraux et clavier en atelier. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Navigation_Comparatif_v0322.md)

**13 décembre — Déblocage dans le comparatif.** Conditions, solde et état du renfort. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Etat_Comparatif_v0322.md)

**13 décembre — Vétérans en boutique.** Dégâts selon les vagues terminées depuis le recrutement. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Veterans_Boutique_v0322.md)

**13 décembre — Trajet en boutique.** Dégâts selon la progression de la cible. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Trajet_Boutique_v0322.md)

**13 décembre — Types d’ennemis en boutique.** Comparatif de quatre recrues spécialisées. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Profils_Boutique_v0322.md)

**13 décembre — Cible blessée en boutique.** Comparatif de l’Archer double et du Lanceur double troll. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Blessure_Boutique_v0322.md)

**13 décembre — Aura en boutique.** Comparatif du Prêtre guerrier et de l’Ancien des tribus. Accord provisoire du porteur le 13 décembre, à brancher. Rayon vérifié à 4,2 cases en combat, valeur de 3,6 dans les statistiques du catalogue signalée à Claude. [Comparatif](design/Visuels_Aura_Boutique_v0322.md)

**13 décembre — Butin en boutique.** Comparatif du Marchand mercenaire et du Pillard gobelin. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Butin_Boutique_v0322.md)

**13 décembre — Marque en boutique.** Comparatif de l’Éclaireur-observateur et du Totem de guerre. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Marque_Boutique_v0322.md)

**13 décembre — Ralentissement en boutique.** Comparatif du Mage de givre et du Chaman des marais. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Ralenti_Boutique_v0322.md)

**13 décembre — Dégâts sur la durée.** Comparatif de trois recrues, deux échéances par tir isolé. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Duree_Boutique_v0322.md)

**13 décembre — Déclenchement des explosions.** Maquette du comparatif de l’Alchimiste et du Gobelin des braises, accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Explosion_Boutique_v0322.md)

**13 décembre — Écarts du comparatif.** 165 écarts vérifiés sur les 40 fiches en atelier. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Ecarts_Boutique_v0322.md)

**13 décembre — Recrue choisie en boutique.** Coche proposée sous le portrait dans la navigation. Atelier combiné, 80 positions contrôlées. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Repere_Choix_v0322.md)

**13 décembre — Navigation en boutique.** Dix paires de portraits par faction, accès direct testé dans l’atelier. Accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Pages_Boutique_v0322.md)

**12 décembre — Solde après achat.** Aperçu du solde restant pour les achats et améliorations. 124 opérations vérifiées dans la simulation, accord provisoire du porteur le 13 décembre, à brancher. [Comparatif](design/Visuels_Solde_Boutique_v0322.md)

**12 décembre — Conditions de déblocage en boutique.** Missions et PO manquantes, 320 cas en atelier, accord provisoire du porteur le 12 décembre, à brancher. [Comparatif](design/Visuels_Seuils_Boutique_v0322.md)

**12 décembre — Statistiques en boutique.** Trois repères et ligne des effets sur les 40 fiches, accord provisoire du porteur le 12 décembre, à brancher. [Comparatif](design/Visuels_Stats_Boutique_v0322.md)

**12 décembre — Choix en boutique.** Les trois recrues de base et la quatrième case reprennent les portraits de campagne. Quatorze paires en atelier, accord provisoire du porteur le 12 décembre, à brancher. [Comparatif](design/Visuels_Choix_Boutique_v0322.md)

**12 décembre — Boutique.** Aperçu du bonus héroïque sur les cartes des unités débloquées. Quatorze paires sur la v0.322, avis attendu. [Comparatif](design/Visuels_Bonus_Boutique_v0322.md)

**12 décembre — Repères de campagne.** Blason et légende selon les états du chapitre, accord provisoire du porteur le 12 décembre, à brancher. Douze paires sur la v0.322. [Comparatif](design/Visuels_Reperes_Campagne_v0322.md)

**12 décembre — Sceau des anciens.** Je recommande le pictogramme de dégâts natif à 32 px pour H-04. Huit comparaisons sur la v0.322, accord provisoire du porteur le 12 décembre, à brancher. [Comparatif](design/Visuels_Sceau_32_v0322.md)

**11 décembre — XP gagnée dans le bilan de campagne.** Maquette v0.322 avec le pictogramme à 16 px. Douze paires, 1 055 contrôles Godot et 17 Python. Acceptée provisoirement le 12 décembre, à brancher. [Comparatif](design/Visuels_Experience_Bilan_v0322.md)

**11 décembre — Points à placer sur le bouton Talents de campagne.** Maquette v0.321 avec le pictogramme du lot 5B. Douze paires, dix ouvertures clavier, 73 963 contrôles Godot et 17 Python. Acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Bouton_Talents_Campagne_v0321.md)

**11 décembre — Pictogrammes du Cor d’alarme dans le bandeau.** Maquette v0.321 des deux phases avec les icônes du lot 5B. Huit paires de captures, 5 271 contrôles Godot et 17 Python. Acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Cor_Pictogrammes_Bandeau_v0321.md)

**11 décembre — Médaillon et chevrons des Éruptions.** Comparatif sur trois missions et deux factions. 18 paires et deux suites ciblées (53 615 contrôles Godot, 17 Python). Le porteur a retenu le médaillon actuel le 11 décembre, sans ajout des chevrons. [Comparatif](design/Visuels_Chevrons_Eruptions_v0321.md)

**11 décembre — Bulle des arrivées rapprochées.** Maquette v0.321 des pertes cumulées sur une fenêtre d’essai de 0,40 s de combat. 120 vagues balayées et huit comparaisons sur les missions 194 et 198. Deux suites ciblées OK, 20 646 contrôles Godot et 17 Python. Acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Passages_Rapproches_v0321.md)

**10 décembre — Statuts cumulés dans la fiche des attaquants.** Maquette v0.320 des capacités, protections et effets temporaires. 20 captures, deux factions. Deux suites ciblées OK, 4 494 contrôles Godot et 17 Python. Acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Statuts_Cumules_Inspection_v0320.md)

**10 décembre — Horaires par entrée dans la prévision.** Maquette v0.320 des apparitions au survol d’une entrée. 174 apparitions contrôlées et 40 comparaisons avant/après. Deux suites ciblées OK, 404 031 contrôles Godot. Acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Horaires_Par_Entree_v0320.md)

**10 décembre — Noms des défenseurs dans les offres.** Maquette v0.320 à 15 px, sur une ligne pour les sept noms concernés. Quatorze captures et 3 638 mesures vérifiées. Suite des offres OK, 38 919 contrôles Godot. Acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Noms_Defenseurs_Offres_v0320.md)

**10 décembre — Sceau des anciens à côté du boss.** Maquette v0.320 du rappel compact qui conserve « Scellé ». 280 en-têtes et huit captures contrôlés. Deux suites ciblées OK, 12 445 contrôles Godot et 17 Python. Acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Sceau_Panneau_Boss_v0320.md)

**10 décembre — Sceau des anciens dans le détail de l’offre.** Maquette v0.320 des rappels et de l’affixe de biome, seize captures et huit choix vérifiés. Acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Sceau_Fiche_Offre_v0320.md)

**5 décembre — Hiver éternel dans le détail de l’offre.** Maquette v0.300 des distances et du cumul, huit captures et 28 distances vérifiées. Acceptée le 9 décembre et branchée en v0.320. [Comparatif](design/Visuels_Hiver_Fiche_Offre_v0300.md)

**5 décembre — Chausse-trappes et Temps suspendu dans le détail des offres.** Maquette v0.300 des durées, huit captures et quatre choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Ralentissements_Fiches_Offres_v0300.md)

**5 décembre — Bonus de composition dans le détail des offres.** Maquette v0.299 pour Armée variée, Doctrine unique et Supériorité numérique, 44 captures et 22 choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Composition_Fiches_Offres_v0299.md)

**5 décembre — Formation serrée et Francs-tireurs dans le détail des offres.** Maquette v0.299 des bénéficiaires sur la miniature, 24 captures et douze choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Placement_Fiches_Offres_v0299.md)

**5 décembre — Rage du désespoir dans le détail de l’offre.** Maquette v0.299 des PV manquants et du gain, 24 captures et douze choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Rage_Fiche_Offre_v0299.md)

**5 décembre — Moral montant dans le détail de l’offre.** Maquette v0.299 des gains par vague, seize captures et quarante préparations vérifiées. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Moral_Fiche_Offre_v0299.md)

**5 décembre — Frénésie sanguinaire dans le détail de l’offre.** Maquette v0.299 de la progression et du plafond, 24 captures et douze choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Frenesie_Fiche_Offre_v0299.md)

**5 décembre — Exécution dans le détail de l’offre.** Maquette v0.299 du seuil de PV et de ses exceptions, quatre captures et 22 cas moteur. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Execution_Fiche_Offre_v0299.md)

**5 décembre — Champions et boss dans le détail des offres.** Maquette v0.299 des bonus héroïques de champions, seize captures et 48 cas moteur. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Champions_Fiches_Offres_v0299.md)

**5 décembre — Ennemis concernés dans le détail des offres.** Maquette v0.299 pour quatre bonus de dégâts, 32 captures et 912 évaluations. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Cibles_Fiches_Offres_v0299.md)

**5 décembre — Perce-armures dans le détail de l’offre.** Maquette v0.299 des protections ignorées et du gain contre les lourds, huit captures et 24 tirs témoins. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Perce_Armures_Fiche_Offre_v0299.md)

**5 décembre — Seuils de PV ennemis dans le détail des offres.** Maquette v0.299 pour Premier sang et Coup de grâce, dix captures et 225 évaluations. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Seuils_PV_Fiches_Offres_v0299.md)

**5 décembre — Zones d’effet dans le détail des offres.** Maquette v0.298 des trajets d’Embuscade, Dernier rempart et Dernier carré, 44 captures et trente trajets contrôlés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Zones_Fiches_Offres_v0298.md)

**5 décembre — Promotion et Ascension dans le détail des offres.** Maquette v0.298 des bénéficiaires, 28 captures et douze choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Niveaux_Fiches_Offres_v0298.md)

**5 décembre — Forge ardente dans le détail de l’offre.** Maquette v0.298 du bénéficiaire, seize captures et huit choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Forge_Fiche_Offre_v0298.md)

**5 décembre — Dernier souffle dans le détail de l’offre.** Maquette v0.298 du sauvetage par faction, seize captures et huit choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Dernier_Souffle_Fiche_Offre_v0298.md)

**5 décembre — Herse et Muraille vivante dans le détail des offres.** Maquette v0.298 des réserves par vague, 20 captures et dix choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Protections_Fiche_Offre_v0298.md)

**5 décembre — Pacte de sang dans le détail de l’offre.** Maquette v0.298 de la contrepartie en PV maximum, seize captures et huit choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Pacte_Fiche_Offre_v0298.md)

**5 décembre — Réparations dans le détail de l’offre.** Maquette v0.298 de la jauge de soins estimés, 24 captures et douze scénarios. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Reparations_Fiche_Offre_v0298.md)

**5 décembre — Intérêts dans le détail de l’offre.** Maquette v0.298 du gain estimé et de son plafond, 32 captures et seize scénarios. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Interets_Fiche_Offre_v0298.md)

**5 décembre — Or de combat versé au choix d’un bonus.** Maquette v0.298 du solde et du versement, 24 captures et douze choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Or_Fiches_Offres_v0298.md)

**5 décembre — PV de la forteresse dans le détail d’une offre.** Maquette v0.298 des jauges avant et après, seize captures et huit choix vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_PV_Fiches_Offres_v0298.md)

**5 décembre — Prix dans les offres de bonus.** Maquette v0.298 avec recrutements et améliorations côte à côte, 24 captures et prix vérifiés après choix. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Prix_Offres_Bonus_v0298.md)

**5 décembre — Effets d’une offre sur les défenseurs.** Maquette v0.298 des valeurs avant et après par défenseur, seize captures et 70 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Impact_Offres_Bonus_v0298.md)

**5 décembre — Pictogrammes dans le détail des offres.** Maquette v0.298, 150 fiches vérifiées et vingt captures. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Pictogrammes_Fiches_Offres_v0298.md)

**5 décembre — États des protections dans les fiches détaillées.** Maquette v0.298 avec pastilles près des titres, 36 captures et 18 973 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Etats_Fiches_Bonus_v0298.md)

**5 décembre — États des bonus acquis sur la v0.298.** Maquette du regroupement avec les pictogrammes intégrés, 16 captures et 20 269 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Etats_Bonus_Acquis_v0298.md)

**5 décembre — Message d’export du rapport.** Maquette v0.298 du message sous son bouton, 48 captures et 2 381 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Etat_Export_Rapport.md)

**5 décembre — Résultat de chaque vague dans le bilan.** Maquette v0.296 des quatre pictogrammes de résultat, douze captures et 357 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Resultats_Vagues_Bilan.md)

**5 décembre — Vagues jouées par chaque défenseur.** Maquette v0.296 de la colonne Vagues, douze captures et 29 098 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Presence_Defenseurs_Bilan.md)

**5 décembre — Frise des pertes par vague.** Maquette v0.296 du bilan essentiel et de l’accès au détail, 18 captures et 357 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Frise_Pertes_Bilan.md)

**5 décembre — Sort du boss final dans le bilan.** Maquette v0.296 du portrait, de l’état et des PV restants, 24 captures et 62 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Boss_Bilan_Essentiel.md)

**5 décembre — Arrivées par entrée dans le bilan.** Maquette v0.296 des pastilles dans Essentiel et Vagues, 36 captures et 356 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Arrivees_Bilan.md)

**5 décembre — Focus au passage au choix héroïque.** Maquette v0.296 du retour sur la première fiche, 16 captures et 1 436 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Focus_Transition_Heroique.md)

**5 décembre — Repli du maillon en mission 192.** Maquette v0.296, 13 248 positions contrôlées et dix captures. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Maillon_Mission_192.md)

**5 décembre — Carte active au clavier dans les bonus.** Maquette v0.296 du repère de carte, 36 captures et 1 436 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Focus_Choix_Bonus.md)

**5 décembre — Relance disponible dans le choix d’un bonus.** Maquette v0.296 du compteur partagé par les choix ordinaire et héroïque, 32 captures et 1 783 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Relance_Choix_Bonus.md)

**5 décembre — Deux choix de bonus avant la reprise.** Maquette v0.296 du repère d’étapes et du début du décompte, 40 captures et 1 436 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Double_Choix_Bonus.md)

**5 décembre — PV de la forteresse après le choix d’un bonus.** Maquette v0.296, huit choix, 200 captures et 488 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Bonus_PV_Forteresse.md)

**5 décembre — Promotion et Ascension.** Maquette v0.296 du signal sur les défenseurs améliorés au retour sur le plateau, 114 captures. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Promotion_Ascension.md)

**5 décembre — Versements d’or dans les bonus acquis.** Maquette v0.296 du montant déjà versé avec Trésor de guerre et Fortune royale, 20 captures et 487 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Versements_Bonus_Acquis.md)

**5 décembre — Protections dans les bonus acquis.** Maquette v0.296 des losanges sur la Herse et la Muraille vivante, 56 captures. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Protections_Bonus_Acquis.md)

**5 décembre — État du Dernier souffle dans les bonus acquis.** Maquette v0.295 de la pastille disponible ou utilisée, 32 captures et 488 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Etat_Dernier_Souffle.md)

**5 décembre — Dégâts et réparations le même instant.** Maquette v0.295 distinguant la perte réelle et le soin, 24 captures et 458 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Degats_Et_Reparations.md)

**5 décembre — Signaux simultanés près de la forteresse.** Maquette v0.295 du placement du blocage avec le vol et les dégâts, 58 captures. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Cumul_Signaux_Forteresse.md)

**5 décembre — Effets de fin de vague simultanés.** Essai de lisibilité conjoint sur le Gué dans les deux factions. 50 captures. Accepté pour le prototype par le porteur. [Aperçu](design/Visuels_Cumul_Fin_Vague.md)

**5 décembre — Dégâts lors de plusieurs arrivées.** Maquette v0.295 du cartouche compact, 20 captures et 41 965 contrôles Godot ciblés. Acceptée le 9 décembre et branchée en v0.320. [Comparatif](design/Visuels_Degats_Passages_Groupes.md)

**5 décembre — Pacte de sang.** Maquette v0.295 de la baisse de PV maximum en fin de vague, 80 captures et 1 783 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Pacte_de_Sang.md)

**5 décembre — Forge ardente.** Maquette v0.295 du signal sur le badge de niveau du défenseur, 46 captures et 1 745 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Forge_Ardente.md)

**5 décembre — Intérêts de fin de vague.** Maquette v0.295 du versement auprès du solde d’or de combat, 74 captures et 796 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Interets_Fin_Vague.md)

**5 décembre — Réparations de la forteresse.** Maquette v0.295 du gain effectif en fin de vague, 74 captures et 488 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Reparations_Forteresse.md)

**5 décembre — Signal du Dernier souffle.** Maquette v0.295 dans les deux factions, 42 captures et 450 contrôles Godot ciblés. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Dernier_Souffle.md)

**5 décembre — Signal de passage bloqué.** Maquette v0.295 dans les deux factions, 54 captures. Acceptée pour le prototype par le porteur, à brancher. [Aperçu](design/Visuels_Signal_Protections.md)

**5 décembre — Protections restantes de la forteresse.** Maquette v0.295 de la Herse et de la Muraille vivante. 28 captures et 272 716 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Protections_Forteresse.md)

**5 décembre — Braises du Golem dans l’inspection.** Maquette v0.295 du repère d’éclatement et de son portrait. 16 captures et 1 060 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Golem_Braises_Inspection.md)

**5 décembre — Vol d’or du Crabe dans l’inspection.** Maquette v0.295 du repère de vol selon l’or de combat. 24 captures et 1 060 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Crabe_Vol_Inspection.md)

**5 décembre — Charge du Bouquetin dans l’inspection.** Maquette v0.295 avec seuil de vie et trois états de charge. 20 captures et 1 060 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Bouquetin_Charge_Inspection.md)

**5 décembre — Accélération du Scorpion dans l’inspection.** Maquette v0.295 du repère de rafale. 24 captures et 6 331 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Scorpion_Inspection.md)

**5 décembre — Enfouissement de la Taupe dans l’inspection.** Maquette v0.295 de la surface et du passage sous terre. 24 captures et 1 060 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Taupe_Inspection.md)

**5 décembre — Capacités des attaquants de biome dans la prévision.** Maquette v0.295 de cinq repères supplémentaires. 32 captures et 2 392 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Capacites_Biomes_Prevision.md)

**5 décembre — Affichage des points de vie en entiers.** Règle fixée par le porteur. Maquette de la prévision des capacités corrigée, avec vérification de l’inspection et du boss. 32 captures et 1 007 contrôles de référence. Branchement global à faire. [Comparatif et périmètre](design/Visuels_PV_Entiers.md)

**5 décembre — Capacités des attaquants dans la prévision.** Maquette v0.295 pour la Gardienne, Gueule-de-Vase et le Revenant. 24 captures et 2 884 contrôles de référence. Acceptée le 9 décembre et branchée en v0.320. [Comparatif](design/Visuels_Capacites_Prevision.md)

**5 décembre — Chronologie des groupes dans la prévision.** Maquette v0.295 avec barres d’apparition sur une échelle commune. 20 captures et 2 099 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Chronologie_Prevision.md)

**5 décembre — Survol croisé des entrées dans la prévision.** Maquette v0.295 du repère réciproque entre puces et cartouches. 32 captures et 144 599 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Survol_Prevision_Entrees.md)

**4 décembre — Effets temporaires dans la fiche d’inspection.** Maquette v0.295 du ralentissement, de la marque, du pillage et de la volatilité. 20 captures et 381 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Effets_Temporaires_Inspection.md)

**4 décembre — Bouclier restant dans la fiche d’inspection.** Maquette v0.295 avec jauge et indication de rupture. 24 captures et 1 482 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Bouclier_Inspection.md)

**4 décembre — Relève des ennemis dans la fiche d’inspection.** Maquette v0.295 du Revenant et du champion avant et après la relève. 24 captures, 44 mises en page supplémentaires et 236 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Releve_Inspection.md)

**4 décembre — Régénération de Gueule-de-Vase dans la fiche d’inspection.** Maquette v0.295 des états au sec, en cours de soin et à pleine vie dans l’eau. 20 captures et 353 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Gueule_Regeneration_Inspection.md)

**4 décembre — Protection de la Gardienne dans la fiche d’inspection.** Maquette v0.295 du bouclier, du transfert et du nombre de voisins protégés. 16 captures et 735 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Protection_Fiche_Ennemi.md)

**4 décembre — Traits des champions dans la fiche d’inspection.** Maquette v0.295 avec pictogrammes de traits et repère de malédiction. 16 captures, 132 mises en page et 278 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Traits_Inspection.md)

**4 décembre — Affixe et rappel dans l’en-tête de mission.** Maquette v0.295 de deux cadres et du sceau sur le rappel annulé. 20 captures et 7 665 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Affixes_Entete_Mission.md)

**4 décembre — Totaux de fin de mission.** Maquette v0.295 du bandeau sous le plateau. 16 captures et 346 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Totaux_Fin_Mission.md)

**4 décembre — Portraits des partenaires de synergie.** Maquette v0.295 sous le plateau, contrôlée dans les deux factions. 24 captures et 9 219 contrôles de référence. Acceptée pour le prototype par le porteur, branchée en v0.321. [Comparatif](design/Visuels_Portraits_Synergies.md)

**4 décembre — Décompte suspendu entre deux vagues.** Maquette v0.295 des fenêtres de spécialisation et de bonus acquis. 20 captures et 183 contrôles de référence. Acceptée pour le prototype par le porteur, branchée en v0.321. [Comparatif](design/Visuels_Pause_Decompte_Vague.md)

**4 décembre — Compte à rebours de l’annonce de vague.** Maquette v0.295 avec cartouche de secondes à droite. 90 états et 78 contrôles de référence. Acceptée pour le prototype par le porteur, branchée en v0.321. [Comparatif](design/Visuels_Decompte_Vague.md)

**4 décembre — Bandeau du boss.** Maquette v0.295 des PV, dégâts de passage et badge de défaite. Quatre essais en jeu et 250 contrôles ciblés réussis. Acceptée pour le prototype par le porteur, branchée en v0.321. [Comparatif](design/Visuels_Bandeau_Boss.md)

**4 décembre — Prérequis visuel des talents.** Maquette v0.295 du repère sur le talent requis et sa flèche. 756 fiches et 303 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Prerequis_Talents.md)

**4 décembre — Prochain palier des talents.** Maquette v0.294 avec une jauge pour le premier seuil fermé de chaque spécialisation. 192 répartitions, 3 456 seuils et 256 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Prochain_Palier_Talents.md)

**4 décembre — Aperçu du prochain rang d’un talent.** Maquette v0.294 du bandeau de gains. 882 fiches, 100 aperçus et 747 contrôles de référence. Acceptée le 9 décembre et branchée en v0.320. [Captures](design/Visuels_Prochain_Rang_Talents.md)

**4 décembre — En-tête des talents.** Maquette v0.294 des points à placer, du plafond et de l’XP. 10 états, 22 captures et 414 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Entete_Talents.md)

**4 décembre — Nouveautés et récompense de l’encart héroïque.** Maquette v0.294 des pictogrammes de nouveauté et des portraits des récompenses. 40 encarts, 12 captures et 75 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Nouveautes_Encart_Heroique.md)

**4 décembre — Bonus sur la fiche de chapitre héroïque.** Maquette v0.294 des pictogrammes d’effet et des nouveautés de chapitre. 40 fiches, 418 lignes et 29 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Bonus_Detail_Heroique.md)

**4 décembre — Rappels héroïques.** Maquette v0.294 avec une ligne par rappel, image et moment associés. Les Vents contraires sont indiqués comme permanents, conformément au combat. 400 fiches et 2 394 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Fiche_Rappels_Heroiques.md)

**4 décembre — Fiches de l’écran Rencontres.** Maquette v0.294 des PV, dégâts de passage et effectifs avec défilement des vues denses. 94 vues tronquées par la grille actuelle sur 8 800 vues analysées. 6 153 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Fiches_Rencontres.md)

**4 décembre — Dégagement des repères de case.** Maquette v0.294 affinant la version validée le 2 décembre. Sur 9 600 placements, 139 contacts de moins avec un défenseur et 302 contacts de moins avec la zone de protection de la forteresse. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Degagement_Reperes_Clavier.md)

**4 décembre — Confirmation de réinitialisation des talents.** Maquette v0.294 des points avant et après, avec l’emblème de la faction. Quatre essais en jeu et 284 contrôles ciblés réussis. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Confirmation_Talents.md)

**4 décembre — Récompenses de campagne.** Maquette v0.294 du solde, des gains de première victoire et de leur état après réussite. Douze cas et 1 070 contrôles ciblés réussis. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Recompenses_Campagne.md)

**4 décembre — Progression au choix de faction.** Maquette v0.294 avec les pictogrammes de PO, PV, talents et XP, et une barre vers le prochain point. Cinq états comparés et 335 contrôles ciblés réussis. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Progression_Faction.md)

**4 décembre — Choix de faction.** Maquette v0.294 avec les emblèmes existants et deux palettes pour distinguer les factions. Clic, clavier, talents et état de sauvegarde vérifiés. Acceptée pour le prototype par le porteur, à brancher. [Captures](design/Visuels_Choix_Faction.md)

**4 décembre — Compteurs du panneau de mission.** Maquette v0.294. Tour, pièces et silhouettes à gauche, nombres alignés à droite. 14 scénarios, 28 captures et 450 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Compteurs_Mission.md)

**4 décembre — PV, menace et butin des attaquants.** Maquette v0.294 dans la prévision et l’inspection. 440 prévisions, 1 197 groupes, 76 inspections, 28 captures et 143 428 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_PV_Ennemis.md)

**3 décembre — Statistiques avant recrutement.** Maquette v0.294. Pastilles de statistiques et de prix pour les recrues avant achat. 288 fiches, 32 captures et 840 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Apercu_Recrutement.md)

**3 décembre — Gains et contreparties avant amélioration.** Maquette v0.294. Pastilles et signes à l’aperçu d’un niveau et au choix de spécialisation. 236 présentations, 749 comparaisons, 18 captures et 719 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Apercu_Amelioration.md)

**3 décembre — Statistiques dans la fiche du défenseur.** Maquette v0.294. Pastilles pour dégâts, intervalle, portée et effet secondaire. 48 types jouables, 106 fiches, 36 captures et 576 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Fiche_Defenseur.md)

**3 décembre — Chiffres clés du bilan essentiel.** Maquette v0.294. Quatre pictogrammes, jauge de forteresse et ligne des arrivées à plusieurs entrées. Dix scénarios, 20 captures et 1 897 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Bilan_Essentiel.md)

**3 décembre — Composition des dégâts au bilan des défenseurs.** Maquette v0.294. Trois segments par barre pour les dégâts directs, de zone ou rebond et sur la durée. Six scénarios, 126 lignes, 14 captures et 544 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Bilan_Defenseurs.md)

**3 décembre — PV de la forteresse dans le bilan des vagues.** Maquette v0.294. Pertes et soins ont chacun leur signe et leur trait, sur une échelle commune. Huit scénarios, 64 relevés, 16 captures et 507 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Bilan_PV.md)

**3 décembre — Pictogrammes dans les bonus acquis.** Maquette v0.294 dans les grilles à une et deux rangées. 988 présentations, 24 captures et 302 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Bonus_Acquis.md)

**3 décembre — Pictogrammes dans les offres de bonus.** Maquette v0.294. Les motifs 5C signalent les effets, conditions et contreparties. 150 cartes distinctes contrôlées, douze captures et 55 637 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Offres_Bonus.md)

**3 décembre — Biomes et progression dans la liste des chapitres.** Maquette v0.294. Dix pictogrammes 5B et une case par mission. Sept scénarios, 14 captures, 140 lignes et 1 196 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Chapitres_Biomes.md)

**3 décembre — Pictogrammes des arbres de talents.** Maquette v0.294. Six motifs 5A à 24 px, atténués selon l’état. Douze captures, 378 nœuds examinés et 808 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Icones_Talents.md)

**3 décembre — États des recrues en boutique.** Maquette v0.294. Cadenas de progression, manque de PO, coche de sélection et médaille d’amélioration. Douze scénarios, 24 captures et 132 vérifications. Acceptée pour le prototype par le porteur, à brancher. [Comparatif](design/Visuels_Etats_Boutique.md)

**3 décembre — Avantages et compromis en boutique.** Maquette v0.294 avec icônes de caractéristiques et signes +/− orientés sur l’avantage. 40 fiches, 235 lignes, dix captures et 1 244 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatifs](design/Visuels_Comparatif_Boutique.md)

**3 décembre — Prix et limites des recrues.** Maquette v0.294. Pièce barrée pour l’or insuffisant, losanges des exemplaires et traitement neutre pendant le combat. Dix-huit scénarios, 36 captures, 72 boutons comparés et 265 073 contrôles de référence réussis. Acceptée pour le prototype par le porteur, à brancher. [Comparatif et réglages](design/Visuels_Prix_Recrutement.md)

**2 décembre — Option de boutique dans le pied de campagne.** Maquette v0.294 avec case + cliquable, unité cochée, médaille d’amélioration, laurier du héros et cadenas si la progression est indisponible. Seize captures et 944 contrôles de référence. Acceptée pour le prototype par le porteur, à brancher. [Comparatif et réglages](design/Visuels_Option_Campagne.md)

**2 décembre — Portraits du catalogue de défenseurs.** 38 nouveaux cadrages et dix du pilote, couvrant les 48 types actuellement proposés. Tous chargés en recrutement dans Godot v0.294. Huit captures du recrutement et du bilan, différences confinées aux portraits. Extension acceptée le 2 décembre pour le prototype, à brancher. [Comparatifs](design/Visuels_Portraits_Defenseurs.md#extension-au-catalogue-jouable)

**2 décembre — Portraits d’attaquants étendus aux 25 identités.** Dix-neuf nouveaux PNG et six du pilote. Vingt-deux captures Godot v0.294, écarts confinés aux portraits dans la prévision et l’inspection de la Braise. Extension acceptée le 2 décembre pour le prototype, à brancher. [Comparatifs](design/Visuels_Portraits_Ennemis.md#extension-à-tous-les-attaquants)

**2 décembre — Portraits cadrés de dix défenseurs.** Cinq par faction, transparents et contrôlés à 30 px. Douze captures Godot v0.294 en recrutement, or disponible ou insuffisant. Les écarts de pixels sont confinés aux portraits. Acceptés par le porteur pour le prototype le 2 décembre, à brancher. [Comparatif](design/Visuels_Portraits_Defenseurs.md)

**2 décembre — Portraits cadrés des attaquants.** Six gardes, capitaines et chefs en 64 × 64 px à partir des illustrations approuvées. Comparaison sur la prévision de vague v0.294 et à la taille de l’inspection. PNG contrôlés. Maquette acceptée par le porteur pour le prototype le 2 décembre, à brancher. [Comparatif](design/Visuels_Portraits_Ennemis.md)

**2 décembre — Maillon de synergie décalé dans les cas serrés.** Maquette v0.294 sous les volumes. Sur 13 248 cas à un défenseur, 252 contours fragiles et 250 emplacements de repli trouvés. Seize captures et suite d’origine à 7 934 contrôles réussis. Accepté pour le prototype par le porteur le 2 décembre, à brancher. [Comparatif et réglages](design/Visuels_Liens_Synergies.md#maillon-décalé-sur-la-v0294)

**2 décembre — Dégagement des touches d’emplacement.** Maquette v0.294 sur les missions 2 et 145. Deux places en diagonale sous les pointes des losanges et contrôle des cases voisines. Sur 9 600 placements, 612 à 308 contacts avec l’encombrement fixe des défenseurs, 290 à 4 avec les losanges voisins. 12 captures et suite d’origine à 41 924 contrôles réussis. Accepté pour le prototype par le porteur le 2 décembre, à brancher. [Comparatif](design/Visuels_Numeros_Clavier.md#dégagement-des-cartouches-sur-la-v0294)

**2 décembre — Icônes de bonus 5C validées.** Le porteur accepte le lot pour le prototype. Les 52 PNG sont prêts pour le branchement par Claude Code. Le validateur global confirme les 117 fichiers. [Maquettes et points de branchement](design/Visuels_Icones_5C.md)

**2 décembre — Icônes de menus 5B validées.** Le porteur accepte le lot pour le prototype. Les 26 PNG sont prêts pour le branchement par Claude Code. [Planche](design/Visuels_Icones_5B.md)

**2 décembre — Icônes de combat 5A validées.** Le porteur accepte le lot complet pour le prototype. Les 39 PNG passent toujours le contrôle. Claude Code peut les brancher. [Maquette et contrôles](design/Visuels_Icones_5A.md)

**1er décembre — Éclat intégré du Paladin du Rempart.** Contrôle v0.291 en mission 171 Héroïque, à gauche et à droite à ×1 et ×2. L’éclat reste sur son axe et le ralentissement apparaît à l’impact. 108 captures et 428 contrôles ciblés réussis. Le porteur accepte le rendu pour le prototype. [Captures](design/Visuels_Paladin_Virage.md#contrôle-de-léclat-intégré-en-v0291)

**1er décembre — Frappe intégrée du Seigneur de guerre.** Vérification v0.291 en mission 171 Héroïque, à gauche et à droite à ×1 et ×2. 130 captures, 314 contrôles ciblés et validateur sur 90 dossiers sans problème. La planche intégrée est identique à la correction approuvée de l’armé. [Comparatif](design/Visuels_Seigneur_de_guerre.md#contrôle-de-la-frappe-intégrée-en-v0291) Contrôle accepté par le porteur.

**1er décembre — Dégagement de la barre sous la bulle de dégâts.** Maquette v0.291. La bulle courte se décale horizontalement à l’apparition si elle rencontre une barre ennemie. La position reste fixe jusqu’au prochain signal. Vérifié en 2 et 122, deux factions, 12 captures et 41 contrôles ciblés. Accepté pour le prototype par le porteur le 1er décembre (86ab4ed6), à intégrer. [Comparatif](design/Visuels_Perte_PV_Compacte.md#dégager-la-barre-ennemie-au-départ-de-la-bulle)

**1er décembre — Vérification groupée des repères.** Huit maquettes acceptées réunies sur une copie de la v0.291. 30 captures sur quatre missions et 25 489 contrôles ciblés réussis. Le 3 reste lisible près du maillon en 145. La bulle peut croiser l’extrémité d’une barre ennemie en 2. [Comparatif](design/Visuels_Reperes_Ensemble.md)

**1er décembre — Jauges des ennemis indemnes.** Maquette v0.291, vert atténué à pleine vie pour les ennemis ordinaires, vert habituel après impact et or au survol. 24 captures dans trois missions et 260 contrôles ciblés réussis. Accepté pour le prototype par le porteur le 1er décembre (96a0b974), à intégrer. [Comparatif](design/Visuels_Jauges_Ennemis.md)

**1er décembre — Bulle de perte de PV raccourcie.** Maquette v0.291 avec l’écu fendu et une ligne centrée sur la perte réelle. 24 captures dans deux missions, deux factions, jusqu’à l’expiration. 23 361 contrôles ciblés réussis. Acceptée pour le prototype par le porteur le 1er décembre (d0a23898), à intégrer. [Comparatif](design/Visuels_Perte_PV_Compacte.md)

**1er décembre — Jauge au pied de la forteresse.** Maquette v0.291, affichée à partir du premier PV perdu. 40 captures en préparation et en combat, dont une première vague jouée dans les deux factions. 17 189 contrôles ciblés réussis. Acceptée pour le prototype par le porteur le 1er décembre (151a309b), à intégrer. [Comparatif](design/Visuels_Jauge_Forteresse.md)

**1er décembre — Repères compacts sur les cartes à plusieurs entrées.** Maquette v0.291 avec numéro, effectif et une flèche de la couleur du trajet. 24 captures dans les deux factions avec survol, inspection et témoin à entrée unique. 257 892 contrôles ciblés réussis. Accepté pour le prototype par le porteur le 1er décembre (99264595), à intégrer. [Comparatif](design/Visuels_Reperes_Entrees_Multiples.md)

**1er décembre — Flèche d’entrée sur les cartes à une route.** Maquette v0.291. Une flèche dorée indique le sens d’arrivée. 20 captures sur quatre missions et 8 872 contrôles ciblés du comportement actuel. Accepté pour le prototype par le porteur le 1er décembre (17714000), à intégrer. [Comparatif](design/Visuels_Fleche_Entree_Unique.md)

**1er décembre — Repères de case au clavier.** Maquette v0.291, numéro dans un cartouche en forme de touche relié au losange. Un coin latéral libère le repère quand la position basse rencontre une silhouette. 16 captures sur les missions 2, 122 et 145, les deux factions, avec et après l’affichage. 249 088 contrôles ciblés du comportement actuel. Accepté pour le prototype par le porteur le 1er décembre (1fe19d92), à intégrer. [Comparatif](design/Visuels_Numeros_Clavier.md)

**1er décembre — Liseré des cases de synergie.** Maquette v0.291. Le losange cyan reste visible autour du défenseur qui masque le maillon de la case libre. 16 captures, deux factions, deux missions et 25 064 contrôles ciblés réussis. Accepté pour le prototype par le porteur le 1er décembre (3d0ff098), à brancher. [Comparatif](design/Visuels_Liens_Synergies.md#case-compatible-en-partie-masquée)

**1er décembre — Pastille de niveau près de la forteresse.** Maquette v0.287 pour dégager le rang en mission 122. La pastille reste dans le tri du défenseur et se décale sur son flanc droit. 1 200 emplacements examinés, un déplacement supplémentaire. 24 captures dans les deux factions et 17 126 contrôles ciblés du tri actuel. Accepté pour le prototype par le porteur le 1er décembre (6ef37219), à brancher. [Comparatif](design/Visuels_Profondeur_Plateau.md#pastille-de-niveau-près-de-la-forteresse)

**1er décembre — Cases de synergie.** Maquette v0.287 avec un maillon cyan sur les cases libres à portée d’une synergie de proximité manquante. Les liens déjà actifs et l’aperçu d’achat gardent leur dessin. 16 captures au Gué et 1 285 contrôles ciblés du comportement de référence. Intégré en v0.290 (7325287b). [Comparatif](design/Visuels_Liens_Synergies.md#cases-où-recruter-un-partenaire)

**1er décembre — Éruptions et lisibilité.** Le porteur demande de réduire la lecture dans tout le jeu dès qu’un repère visuel suffit. La règle est inscrite dans AGENTS.md. Sur la maquette v0.287, un pictogramme indique le défenseur concerné et le bandeau garde l’état et le temps. 60 captures en combat et 28 808 contrôles ciblés sur le rendu de référence. Repère sur l’unité accepté pour le prototype par le porteur le 1er décembre (ffe021e3), à brancher. [Captures et réglages](design/Avertissement_Eruptions.md#repère-sur-le-défenseur-et-bandeau-allégé)

**1er décembre — Givre et ombres sous les silhouettes.** Comparaison v0.286 et copie de travail v0.287 sur 2 et 54, dans les deux factions. Le givre reste sous les bottes au croisement. Le bond des Courants en 141 sépare la silhouette de l’ombre de 20 px au pic. 50 captures et 24 638 contrôles ciblés réussis. [Comparatif du givre et des ombres](design/Visuels_Profondeur_Plateau.md#givre-et-ombres-sous-les-silhouettes-sur-la-copie-v0287). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Profondeur des amas de l’Éboulement.** Comparaison v0.286 et copie de travail v0.287 sur 134 et 140, les deux factions. L’amas masque l’appui de l’ennemi derrière lui et l’ennemi proche reste devant. 80 captures, 31 118 contrôles ciblés réussis. [Comparatif des amas aux entrées](design/Visuels_Profondeur_Plateau.md#amas-de-léboulement-sur-la-copie-v0287). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Profondeur des nappes et du transfert d’âme.** Contrôle sur 51 et 191 dans les deux factions. Les volutes restent sous les silhouettes, le transfert d’âme est masqué par un défenseur plus proche et reste visible au premier plan. 128 captures et 29 773 contrôles ciblés réussis sur copie v0.287. [Comparatif des nappes et du transfert](design/Visuels_Profondeur_Plateau.md#nappes-au-sol-et-transfert-dâme-sur-la-copie-v0287). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Profondeur des impacts.** Comparaison v0.286 et copie de travail v0.287 sur 2 et 94 dans les deux factions. L’éclat d’un carreau et l’impact du Sapeur sont masqués derrière une silhouette proche. Le cercle de zone reste à plat dans les deux sens. 88 captures et 28 638 contrôles ciblés réussis. [Comparatif des impacts et cercles de zone](design/Visuels_Profondeur_Plateau.md#impacts-et-cercles-de-zone-sur-la-copie-v0287). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Profondeur des éliminations.** Comparaison v0.286 et copie de travail v0.287 sur 2 et 94 dans les deux factions. Le guerrier et le capitaine sont occultés par le défenseur quand ils tombent derrière lui. Les poses au premier plan restent visibles et les effets s’éteignent. 112 captures mises en scène et 283 contrôles ciblés réussis. [Comparatif des éliminations](design/Visuels_Profondeur_Plateau.md#éliminations-sur-la-copie-v0287). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Profondeur des tirs en vol.** Comparaison v0.286 et copie de travail v0.287, sur 2 et 94 dans les deux factions. Le carreau et la hache sont masqués derrière un défenseur, reparaissent à la sortie et restent visibles devant. 88 captures mises en scène et 4 493 contrôles ciblés réussis. [Comparatif des tirs en vol](design/Visuels_Profondeur_Plateau.md#projectiles-en-vol-sur-la-copie-v0287). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Profondeur des premiers décors.** Contrôle indépendant de la copie de travail v0.287 de Claude Code. Les losanges et la portée restent au sol sous le pin en 3, le rocher en 17 et la ruine en 41. Croisements devant et derrière mis en scène en 3 et 41 dans les deux factions. 20 captures et 41 175 contrôles ciblés réussis. [Comparatif des décors des premières cartes](design/Visuels_Profondeur_Plateau.md#arbres-rochers-et-ruines-sur-la-copie-v0287). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Profondeur des cendres d’éruption.** Maquette v0.284 avec les cendres dessinées juste après le défenseur touché, dans son plan de profondeur. Le Golem au premier plan masque les cendres derrière lui. Vérifié sur 77 et 80 dans les deux factions, 40 captures mises en scène et 28 782 contrôles ciblés réussis. À intégrer par Claude Code. [Comparatif des cendres](design/Visuels_Profondeur_Plateau.md#cendres-dune-éruption-active).

**1er décembre — Profondeur de la forteresse et des décors.** Maquette v0.284 avec les deux forteresses et les décors déclarés par carte dans le tri du plateau. 36 captures mises en scène et 36 en combat sur 2, 100 et 162. Les volumes masquent l’ennemi qui passe derrière, l’ennemi reste visible au premier plan. La forteresse passe au-dessus du voile au sol en 162. Quatre suites ciblées totalisent 39 716 contrôles réussis. À intégrer par Claude Code après avis du porteur. [Comparatif forteresse et phare](design/Visuels_Profondeur_Plateau.md#forteresse-et-décors-en-volume).

**1er décembre — Profondeur du plateau.** Décision du porteur inscrite dans AGENTS.md. Maquette des chevrons corrigée sur copie v0.284. Leur ordre vient de l’appui du socle et la Braise au premier plan les masque. 180 captures appariées avec la première maquette, 28 782 contrôles ciblés. Intégration par Claude Code et généralisation du tri aux autres éléments du monde encore à effectuer. [Règle et contrôle du plateau](design/Visuels_Profondeur_Plateau.md).

**1er décembre — Alerte d’éruption et naissance des Braises.** Maquette sur copie v0.284. Deux chevrons orange aux extrémités du socle pendant la dernière seconde de l’avertissement. 360 captures appariées en 71, 77 et 80, les deux factions. Quatre suites ciblées, 10 256 contrôles réussis. Premier essai remplacé par la version corrigée en profondeur. [Comparatif avec les Braises](design/Visuels_Golem_Braise.md#alerte-déruption-et-naissance-des-braises-en-v0284).

**1er décembre — Capitaines de garnison sous le Cor d’alarme.** 96 captures de vague finale sur 94, 97 et 100 dans les deux factions, en copie v0.284. Les deux capitaines restent reconnaissables sous les protections. En 94, un capitaine et le boss se masquent partiellement quand leurs appuis coïncident à quelques pixels près. Trois suites ciblées, 5 884 contrôles réussis. [Comparatif en combat](design/Visuels_Cor_Alarme.md#la-garnison-sous-le-cor-en-v0284). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Aigles des cimes et Courants ascendants.** Contrôle sur copie v0.283 en 151, 154 et 160, dans les deux factions. 156 captures et 30 310 contrôles ciblés. Les Aigles montent de 9,4 px au pic, contre 20 px pour les ennemis au sol. Sur 151, des silhouettes et des filets se recouvrent brièvement au virage. [GIF à taille de jeu](design/Visuels_Iles_Flottantes.md#aigles-sous-les-courants-ascendants-en-v0283). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Revenant sous le Drain d’âmes.** Sur copie v0.283, la relève et le soin restent distincts lorsqu’ils ont lieu ensemble, y compris si le Revenant reçoit le soin pendant sa relève. 66 captures de combat et 40 captures en scène contrôlée dans les deux factions. Trois suites ciblées, 7 810 contrôles réussis. [Comparatif de la relève et du soin](design/Visuels_Necropole.md#relève-du-revenant-sous-le-drain-dâmes-en-v0283). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Brume marine sur les tracés du littoral.** Contrôle sur la v0.283. Quarante captures en combat dans les deux factions, sur 173, 174, 177, 178 et 180. Les étiquettes d’entrée restent dégagées en avertissement et sous la brume. Quatre suites ciblées totalisent 51 286 contrôles réussis sur la copie d’essai. [Comparatif](design/Visuels_Cotes_Recifs.md#contrôle-de-la-brume-marine-en-v0283). Rendu accepté pour le prototype par le porteur le 1er décembre.

**1er décembre — Plateau sans étiquettes E1 à E6.** Décision du porteur. Maquette sur copie v0.283, 16 captures et 2 236 contrôles ciblés. Les travaux de déplacement et de superposition des cartouches sont clos. À brancher par Claude Code. [Comparatif](design/Visuels_Plateau_Sans_Numeros.md). Contrôle complémentaire en 101 et 161 sur les deux factions. Le losange le plus proche de la forteresse reste partiellement masqué sur le littoral.

**1er décembre — Cartouches avec six défenseurs.** Le décalage est vérifié à gauche, à droite et pour deux cartouches simultanés. Relevé de 12 800 configurations sur 200 missions. Relevé archivé après la décision du porteur de retirer les étiquettes. [Comparatif](design/Visuels_Cartouches_Armees.md).

**1er décembre — Cartouches des emplacements voisins.** 200 missions relevées. En double occupation, un voisin peut cacher le cartouche du haut. Décalage conditionnel essayé sur quatre missions et deux factions. 32 captures et 973 contrôles ciblés. Retiré de la file le 1er décembre 2026 après la décision de supprimer les étiquettes du plateau. [Comparatif](design/Visuels_Cartouches_Campagne.md).

**1er décembre — Cartouches d’emplacement dans la Mine.** Sur copie v0.282, E2 reste lisible près de E4 avec une seconde passe de dessin pour les cartouches. 16 captures et 973 contrôles ciblés. Retiré de la file le 1er décembre 2026 après la décision de supprimer les étiquettes du plateau. [Comparatif](design/Visuels_Cartouches_Mine.md).

**1er décembre — Paladin, cible au virage.** Le vol reste rectiligne et le repère du ralentissement apparaît à l’impact dans l’essai sur une cible vivante. 152 captures et 115 contrôles ciblés. [Comparatif](design/Visuels_Paladin_Virage.md).

**1er décembre — Départs des héros dans les deux sens.** Un vol à contresens est visible sur le Seigneur quand la cible dépasse la lame. Maquette sans traînée dans ce cas, 456 captures et 115 contrôles ciblés. Validé pour le prototype le 1er décembre 2026 (cd44387f), à brancher. [Comparatif](design/Visuels_Heros_Deux_Sens.md).

**1er décembre — Départs de tir des héros.** Vérification du Paladin et de la frappe du Seigneur au Gué. La correction de lame déjà validée est vérifiée sur copie v0.279 et livrée dans le dossier d’animation. 304 captures et 312 contrôles ciblés. [Captures](design/Visuels_Departs_Heros.md).

**1er décembre — Vétéran royal et Chef de guerre vétéran.** Essai de filtrage au Gué et au Glacis de la Citadelle, 320 captures et 736 contrôles ciblés. Validé pour le prototype le 1er décembre 2026 (bedf98bc). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Veterans.md).

**1er décembre — Piégeur nain et Poseur de mines.** Essai de filtrage à deux emplacements de la Mine, 320 captures et 315 contrôles ciblés. Validé pour le prototype le 1er décembre 2026 (32e8f630). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Pieges.md).

**1er décembre — Marchand mercenaire et Pillard gobelin.** Essai de filtrage, 160 captures et 315 contrôles ciblés. Le badge du Marchand précède le lancer sur la v0.279, à discuter avec Claude. Validé pour le prototype le 1er décembre 2026 (0f885115). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Pillage.md).

**1er décembre — Totem de guerre et Ancien des tribus.** Essai de filtrage en combat, 160 captures et 307 contrôles ciblés. Marque et aura vérifiées. Validé pour le prototype le 1er décembre 2026 (b599f3c7). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Totem_Ancien.md).

**1er décembre — Prêtre guerrier et Chaman des marais.** Essai de filtrage au Ravin des Ardoises, 160 captures et 335 contrôles ciblés. Aura, malédiction et ralentissement contrôlés. Validé pour le prototype le 1er décembre 2026 (cf0a1911). Les six réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Soutien.md).

**1er décembre — Mages de foudre et de givre.** Essai de filtrage au Ravin des Ardoises, 160 captures et 335 contrôles ciblés. Chaîne d’éclairs et ralentissement contrôlés. Validé pour le prototype le 1er décembre 2026 (c5b9e46e). Les huit réglages d’import sont livrés. [GIF et réglage](design/Visuels_Foudre_Givre.md).

**1er décembre — Pyromancien et Brûleur de cendres.** Essai de filtrage sur les huit planches, au Ravin des Ardoises. 160 captures, brûlure contrôlée et 1 341 contrôles ciblés. Validé pour le prototype le 1er décembre 2026 (742e1950). Les huit réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Feu.md).

**1er décembre — Filtrage des arbalètes de l’Alliance.** Essai au Gué et au Seuil des Cendres, 320 captures et 335 contrôles ciblés. Validé pour le prototype le 1er décembre 2026 (c8769315). Le réglage de l’Arbalétrier nain est livré. L’Arbalète lourde conserve son rendu actuel. [GIF et réglage](design/Visuels_Filtrage_Arbaletes.md).

**1er décembre — Filtrage des deux balistes.** Quatre planches essayées sur sol volcanique, 160 captures et 335 contrôles ciblés. Validé pour le prototype le 1er décembre 2026 (012c9b2c). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Balistes.md).

**1er décembre — Filtrage du Bombardier et de la Catapulte.** Essai de huit planches en garde et au tir, 160 captures et 335 contrôles ciblés. Validé pour le prototype le 1er décembre 2026 (f9806529). Les huit réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Machines.md).

**1er décembre — Silhouettes des armes lourdes et des explosifs.** Dix unités comparées à taille de jeu au Seuil des Cendres. Essai de filtrage du lancer du Sapeur en GIF, filtrage du Sapeur validé (6e2f72f2), réglage livré. [Planches](design/Visuels_Silhouettes_Siege.md).

**30 novembre — Filtrage des deux lanceurs trolls.** Validé par le porteur (af3256ff). Onze réglages d’import livrés. Vérifié au Gué et au Seuil des Cendres, 156 nouvelles captures, 335 contrôles ciblés et 88 dossiers d’animations sans problème. [GIF et réglage](design/Visuels_Armes_Fines.md).

**30 novembre — Silhouettes des tireurs au Gué.** Douze défenseurs, repos et tir au même emplacement et à taille native. Vingt-quatre captures et 536 contrôles ciblés sur copie v0.279. Le rendu des contours des armes fines reste à comparer en mouvement. [Planches](design/Visuels_Silhouettes_Tir.md).

**30 novembre — Contrôle commun de l’inspection des ennemis.** Chevron, bouclier, portrait et repère d’entrée approuvés pour le prototype. Ensemble essayé sur copie v0.279, 32 captures et 2 809 contrôles ciblés. À brancher. [Comparatif et guide](design/Visuels_Inspection_Ennemis.md).

**30 novembre — Entrée de l’ennemi survolé.** L’étiquette et le point de départ prennent la couleur de la fiche en combat. Vingt captures et 1 955 contrôles ciblés sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (6a99724e), à brancher. [Comparatif](design/Visuels_Entree_Ennemi.md).

**30 novembre — Portrait de l’ennemi inspecté.** Les visuels de prévision sont repris dans la fiche de survol. Vingt captures et 1 205 contrôles ciblés sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (ed5aac92), à brancher. [Comparatif](design/Visuels_Portrait_Ennemi.md).

**30 novembre — Repère de la Tortue gardienne.** Bouclier à côté de la barre de la gardienne d’un ennemi inspecté. Vingt captures et 36 contrôles ciblés. Validé pour le prototype le 30 novembre 2026 (4e1aa720), à brancher. [Comparatif et réglages](design/Visuels_Gardienne_Survol.md).

**30 novembre — Repère de l’ennemi survolé.** Chevron ancré à la barre de PV. Vingt captures et 260 contrôles ciblés sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (b14765dc), à brancher. [Comparatif et réglages](design/Visuels_Ennemi_Survole.md).

**30 novembre — Contrôle commun des miniatures de campagne.** Les quatorze propositions approuvées ont été essayées ensemble. 800 captures des 200 missions, 400 paires avant-après et 40 961 contrôles ciblés. À brancher. [Planches et guide](design/Visuels_Miniatures_Campagne.md).

**30 novembre — Bassins et végétation dans les miniatures des marais.** Calques du plateau et deux ou trois pièces par carte des missions 41 à 60. 20 captures et 44 395 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (5f183bd2), à brancher. [Comparatif](design/Visuels_Miniatures_Decors_Marais.md).

**30 novembre — Paysages dans les miniatures du Gué.** Quatre éléments de décor par carte des missions 1 à 20. 20 captures et 44 395 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (7b2af900), à brancher. [Comparatif](design/Visuels_Miniatures_Decors_Gue.md).

**30 novembre — Miniatures des Ardoises.** Pins et rochers à partir des placements du plateau. Vingt captures dans les deux factions et vingt cartes vérifiées sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (f5e7b7a9), à brancher. [Comparatif](design/Visuels_Miniatures_Ardoises.md).

**30 novembre — Miniatures des citadelles adverses.** Trois pièces de la faction adverse, forteresse de la faction jouée. Seize captures, vingt cartes vérifiées dans les deux factions et 40 253 contrôles ciblés sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (f61811e7), à brancher. [Comparatif](design/Visuels_Miniatures_Citadelles.md).

**30 novembre — Miniatures des mines.** Strates, cristaux et pièces du plateau dans l’aperçu des missions 121 à 140. Vingt captures et 42 099 contrôles ciblés sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (4cd35b24), à brancher. [Comparatif](design/Visuels_Miniatures_Mines.md).

**30 novembre — Miniatures du désert.** Rides de sable et trois éléments du décor par carte. Vingt captures dans les deux factions et 40 125 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (3c6a8f88), à brancher. [Comparatif](design/Visuels_Miniatures_Desert.md).

**30 novembre — Miniatures volcaniques.** Cendres et trois pièces du décor de combat par carte. Vingt captures et 40 260 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (7d1b55d6), à brancher. [Comparatif](design/Visuels_Miniatures_Volcan.md).

**30 novembre — Miniatures du littoral.** Mer, falaises et écume du plateau réemployées dans l’aperçu des missions 161 à 180. 20 captures et 45 967 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (f052440c), à brancher. [Comparatif](design/Visuels_Miniatures_Littoral.md).

**30 novembre — Miniatures de la nécropole.** Trois éléments du décor de combat par carte, placés hors de la chaussée et des repères. 20 captures et 40 203 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (2a360986), à brancher. [Comparatif](design/Visuels_Miniatures_Necropole.md).

**30 novembre — Miniatures des îles flottantes.** Falaises et nuages sous les cartes des chapitres 15 et 16. 20 captures et 45 627 contrôles ciblés sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (2e72cdaf), à brancher. [Comparatif](design/Visuels_Miniatures_Iles.md).

**30 novembre — Forteresses dans les miniatures.** Silhouette de la faction jouée reliée à la fin de la chaussée. 16 captures, 400 positions vérifiées et 1 448 contrôles ciblés sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (cf3b540c), à brancher. [Comparatif](design/Visuels_Forteresses_Miniatures.md).

**30 novembre — Entrées numérotées dans les miniatures.** Repères 1 à 3 alignés sur la prévision de vague. 20 captures, 277 repères contrôlés sur 114 cartes et 3 234 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (23a9e06b), à brancher. [Comparatif](design/Visuels_Entrees_Miniatures.md).

**30 novembre — Miniature de la Vallée du Gué.** Réemploi de la rivière et du pont du plateau dans la mission 1. Seize captures dans les deux factions et 40 203 contrôles ciblés réussis sur copie v0.275. Validé pour le prototype le 30 novembre 2026 (7d089fe2), à brancher. [Comparatif](design/Visuels_Miniature_Gue.md).

**30 novembre — Miniatures des marais.** Tronçons inondés colorés dans l’aperçu de campagne, avec légende. 20 captures et 6 216 contrôles ciblés réussis, complétés par le contrôle des 22 intervalles. Validé pour le prototype le 30 novembre 2026 (d370a41b), à brancher. [Comparatif](design/Visuels_Miniatures_Marais.md).

**30 novembre — Portée de tir pendant la Tempête de sable.** 32 captures sur les missions 111 et 120, Alliance et Horde à ×1 et ×2. Un éclat à la tangence a été retiré en ignorant les sections réduites à un point. Validé pour le prototype le 30 novembre (262a6447), à brancher. [Captures et réglages](design/Visuels_Portee_Tir_Tempete.md).

**30 novembre — Portée de tir sur la route.** Filet sombre dont le bord extérieur épouse l’anneau aux intersections avec les routes, à la demande du porteur. Douze captures dans les deux factions sur copie v0.275 et 630 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (6d290cb7), à brancher. [Comparatif](design/Visuels_Portee_Tir.md).

**30 novembre — Repères des emplacements de défense.** Pointes dorées sur la sélection et cartouche du numéro sous un défenseur ou son aperçu. Seize captures dans les deux factions sur copie v0.275 et 770 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (c1b12a47), à brancher. [Comparatif](design/Visuels_Reperes_Emplacements.md).

**30 novembre — Repères du bouton de vitesse.** Trois pictogrammes pour ×1, ×2 et ×10 debug. Seize captures dans les deux factions sur copie v0.275 et 166 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (6231d875), à brancher. [Comparatif](design/Visuels_Repere_Vitesse.md).

**30 novembre — Liens de synergie sur le plateau.** Filet sombre, losange médian plein ou creux et distinction trait plein/pointillés. Douze captures dans les deux factions sur copie v0.275 et 1 285 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (67d1aaf2), à brancher. [Comparatif](design/Visuels_Liens_Synergies.md).

**30 novembre — Emblèmes du bilan de partie.** Couronne pour la victoire, écu fendu pour la défaite et chevrons pour la fin d’une carte intermédiaire. Douze captures sur copie v0.275, 703 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (ab74d253), à brancher. [Comparatif](design/Visuels_Bilan_Resultat.md).

**30 novembre — Signal de perte de PV de la forteresse.** Cartouche à écu fendu au-dessus du roi, avec un accent renforcé si la partie est perdue. Douze captures sur copie v0.275 et 538 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (269307c9), à brancher. [Comparatif et réglages](design/Visuels_Signal_Breche.md).

**30 novembre — Annonces de vague.** Sablier, chevrons de départ et crâne pour la finale, essayés avec le panneau du boss approuvé sur une copie v0.275. Seize captures comparées et 5 525 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (91a179c5), à brancher. [Comparatif](design/Visuels_Annonces_Vague.md).

**30 novembre — Prévision de vague par entrée.** Repères aux couleurs de la carte et affichage du cinquième groupe. Dix captures et 2 780 contrôles ciblés en copie v0.275. Les 8 000 prévisions de la campagne montrent au plus cinq groupes et trois entrées par groupe. Validé pour le prototype le 30 novembre 2026 (4a177bca), à brancher. [Comparatif](design/Visuels_Previsions_Entrees.md).

**30 novembre — Panneau du boss.** Portrait du Chef de guerre orc ou du Maréchal et cadre renforcé en cas d’arrivée fatale. Dix captures sur copie v0.275, 5 473 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (eeae4992), à brancher. [Aperçu](design/Visuels_Panneau_Boss.md).

**30 novembre — Fiche des Vétérans.** Proposition d’une jauge des vagues tenues pour le Vétéran royal et le Chef de guerre vétéran. 32 captures sur copie v0.275 et 644 contrôles ciblés réussis. Validé pour le prototype le 30 novembre 2026 (24d517d2), à brancher. [Aperçu](design/Visuels_Fiche_Veterans.md).

**30 novembre — Contrôle commun des bandeaux d’affixe.** Neuf lots approuvés essayés ensemble avec le Cor existant sur une copie v0.275, 82 captures et 8 873 contrôles ciblés réussis. Le porteur confirme le lot commun le 30 novembre 2026 (d8a3fe7f), à brancher. Les Courants au sol et l’élimination du Crabe ont eux aussi l’accord du porteur, consigné dans la boîte aux lettres. [Guide et planche](design/Visuels_Bandeaux_Affixes.md).

**30 novembre — Bandeau des Vents contraires.** Fanion bleu-gris à taille de jeu sur 36, 39, 116 et 177. 84 captures en copie v0.274 et 10 378 contrôles ciblés réussis. Validé par le porteur pour le prototype le 30 novembre (735aa814), à brancher. [Comparatif](design/Visuels_Vents_Contraires.md#pictogramme-des-vents-contraires-en-v0274).

**30 novembre — Bandeau de la Crue.** Vague dorée à l’annonce et bleue avec des éclaboussures en phase active. 84 captures en copie v0.274, dont le relais avec la Brume marine. Les 8 873 contrôles ciblés passent. Validé par le porteur pour le prototype le 30 novembre (c96cb032), à brancher. [Comparatif](design/Visuels_Crue_Gue.md#pictogramme-de-la-crue-en-v0274).

**30 novembre — Bandeau des Vapeurs toxiques.** Bulles ambrées à l’annonce et vertes pendant la réduction des dégâts. 84 captures v0.274 et 8 873 contrôles ciblés réussis. Validé par le porteur pour le prototype le 30 novembre (cd60deed), à brancher. [Comparatif](design/Visuels_Vapeurs_Toxiques.md#pictogramme-des-vapeurs-toxiques-en-v0274).

**30 novembre — Bandeau des Éruptions.** Cratère fissuré à l’annonce, panache et braises pendant la désactivation. 84 captures v0.274 sur les missions 71, 80, 113 et 171. Les 7 882 contrôles ciblés passent. Validé par le porteur pour le prototype le 30 novembre (426263a6), à brancher. [Comparatif](design/Visuels_Biome_Volcanique.md#pictogramme-des-éruptions-en-v0274).

**29 novembre — Bandeau de la Tempête de sable.** Deux pictogrammes de rafale oblique et de grains, essayés dans le désert et lors des rappels héroïques des mines et du littoral. 84 captures v0.274 et 7 747 contrôles ciblés réussis. Validé par le porteur pour le prototype le 30 novembre (da6ffdb9), à brancher. [Comparatif](design/Visuels_Biome_Desert.md#pictogramme-de-la-tempête-de-sable-en-v0274).

**29 novembre — Bandeau des Courants ascendants.** Proposition d’un remous ascendant dans les deux états et d’un libellé d’annonce héroïque raccourci. 92 captures en copie v0.274, dont le relais avec la Brume marine, et 8 873 contrôles ciblés réussis. Validé par le porteur pour le prototype le 29 novembre (d9cf087e), à brancher. [Comparatif](design/Visuels_Courants_Ascendants.md#pictogramme-des-courants-ascendants-en-v0274).

**29 novembre — Pictogrammes de l’Éboulement.** Pierre en chute à l’annonce et amas pendant le blocage. Contrôle sur deux cartes des mines et deux rappels héroïques. 84 captures v0.274, 9 721 contrôles ciblés réussis. Validé par le porteur pour le prototype le 29 novembre (85e49829), à brancher. [Comparatif](design/Visuels_Transitions_Eboulement.md#pictogramme-de-léboulement-en-v0274).

**29 novembre — Pictogrammes du Drain d’âmes.** Un feu follet doré à l’annonce et violet sous l’effet. 72 captures v0.274 sur les missions 181, 194, 187 et 197, dont le relais avec la Brume marine, et 8 873 contrôles ciblés réussis. Validé par le porteur pour le prototype le 29 novembre (9d65a560), à brancher. [Comparatif](design/Visuels_Drain_Ames.md#pictogramme-du-drain-dâmes-en-v0274).

**29 novembre — Pictogrammes de la Brume marine.** Deux états du bandeau proposés, vérifiés en 174 et 180 et sur les rappels héroïques des missions 187 et 197. 64 captures v0.274, 7 728 contrôles ciblés réussis. Validé par le porteur pour le prototype le 29 novembre (bdd0bb32), à brancher. [Comparatif](design/Visuels_Cotes_Recifs.md#pictogramme-de-la-brume-marine-en-v0274).

**29 novembre — Boucliers du Cor d’alarme dans les groupes.** Proposition d’un petit écu et d’une jauge dorée au premier plan quand les ennemis se serrent. 126 captures v0.274, validateur à zéro problème et 3 864 contrôles ciblés réussis. Validé par le porteur pour le prototype le 29 novembre (66592895), à brancher. [Comparatif](design/Visuels_Cor_Alarme.md#boucliers-dans-les-groupes-en-v0274).

**29 novembre — Espacement des onglets de difficulté.** Proposition de déplacer les trois emblèmes de 4 px à gauche en copie v0.274. Dix captures sur cinq états et 6 319 contrôles ciblés réussis. Validé par le porteur pour le prototype le 29 novembre (60f79dff), à brancher. [Avant-après](design/Visuels_Onglets_Difficulte.md#espacement-des-emblèmes-en-v0274).

**29 novembre — Lame du Seigneur de guerre.** Quatre dessins et trois intermédiaires proposés pour corriger le dédoublement autour de 0,20 s dans la frappe v0.274. Les 113 autres cellules sont identiques. Validateur à zéro problème et 313 contrôles ciblés réussis. Validé par le porteur pour le prototype le 29 novembre (16b15e4d), à brancher. [GIF et planche](design/Visuels_Seigneur_de_guerre.md#lame-unique-pendant-larmé-en-v0274).

**29 novembre — Courants ascendants.** Comparaison en copie v0.273 et regroupement des remous proches proposé. 168 captures, validateur sans problème et 3 865 contrôles ciblés. Contrôle supplémentaire en v0.274 à vitesse ×1 et ×2 (165 captures, 3 598 contrôles). Validé par le porteur pour le prototype le 29 novembre, à brancher. [Fiche et GIF](design/Visuels_Courants_Ascendants.md#contrôle-des-remous-regroupés-en-v0273).

**29 novembre — Élimination du Crabe en v0.272.** Contrôle avec la marche intégrée, un Crabe et deux rapprochés. 148 captures et 345 contrôles ciblés réussis. Validé pour le prototype le 29 novembre 2026 (f8c20aff), à brancher. [GIF et fiche](design/Visuels_Crabe_Pilleur.md#contrôle-avec-la-marche-intégrée-en-v0272).

**29 novembre — Naissance des Braises.** Comparaison v0.272 au virage, écart d’affichage proposé avec un repère commun au point d’éclatement. 192 captures et 1 051 contrôles ciblés. Validé pour le prototype le 29 novembre 2026 (aeb387ff), à brancher. [Fiche](design/Visuels_Golem_Braise.md#séparation-des-braises-au-virage).

**29 novembre — Crabe pilleur, signal de vol d’or.** Pastille dorée près de la forteresse, lisible avec le bandeau de PV. 84 captures en copie v0.272 et 7 088 contrôles ciblés réussis. Validé pour le prototype le 29 novembre 2026 (e51aa9a6), à brancher. [Fiche](design/Visuels_Crabe_Pilleur.md#vol-dor-à-la-forteresse).

**29 novembre — Aura du Paladin.** Proposition de deux repères au sol et d’une zone de soutien en sélection. Six captures v0.272 et 425 contrôles ciblés réussis. La suite visuelle v0.272 retrouve le même échec de référence sur Courants ascendants avec ou sans cet habillage. Validé pour le prototype le 29 novembre 2026 (7e9cd365), à brancher. [Fiche](design/Visuels_Paladin_du_Rempart.md#aura-de-soutien-sur-le-plateau).

**29 novembre — Onglets de difficulté.** Proposition en copie v0.272 avec icônes d’état distinctes et trait de sélection. Huit captures et 1 070 contrôles ciblés réussis. Validé pour le prototype par le porteur le 29 novembre 2026 (f408da3d), à brancher. [Fiche et comparaison](design/Visuels_Onglets_Difficulte.md).

**29 novembre — Fiche Héroïque plein écran.** Mise en page proposée en copie v0.272. Six captures comparées, 40 combinaisons chapitre-faction et 943 contrôles ciblés réussis. Validé pour le prototype par le porteur le 29 novembre 2026 (86143952), à brancher. [Fiche et captures](design/Visuels_Fiche_Heroique.md).

**29 novembre — Encart de campagne Héroïque.** Mise en page proposée en copie v0.272. Neuf captures, 80 cas de mise en page et 943 contrôles ciblés réussis. Validé pour le prototype par le porteur le 29 novembre 2026 (66db8930), à brancher. [Fiche et comparaison](design/Visuels_Encart_Heroique.md).

**29 novembre — Cartes de bonus héroïques.** Cadre ambre testé en copie v0.272. Six captures de choix comparées et trois suites ciblées (55 967 contrôles). Validé pour le prototype par le porteur le 29 novembre 2026 (fe3b26f3), à brancher. [Fiche et comparaison](design/Visuels_Carte_Bonus_Heroique.md).

**29 novembre — Laurier des chapitres héroïques.** Proposition en 16 px dans la liste et 20 px dans l’encart. Essai sur une copie v0.270. Trois suites ciblées, 989 contrôles réussis. Validé par le porteur le 29 novembre 2026 (a5b137fc), à intégrer par Claude Code. [Fiche et comparaison](design/Visuels_Laurier_Heroique.md).

**29 novembre — Seigneur de guerre.** Silhouette fixe du type 49 validée le 29 novembre 2026 (8cb9733c). Garde animée validée le 29 novembre (5534c567). Le porteur écarte le coup de taille 9480fb5f et demande 120 sprites dessinés image par image. Première planche de travail de 15 dessins pour une vue de frappe. Après le retour sur la stabilité et la fluidité du GIF initial, 24 dessins entiers préparés avec une carrure commune et une dérive maximale d’appui de 1 px de planche. GIF de 27 images temporisées livré. Aperçu à 120 cellules avec intermédiaires calculés entre sprites entiers, validé techniquement dans la copie et montré en GIF à vitesse normale et au ralenti. Frappe au sol avec étincelle devenue projectile validée pour le prototype le 29 novembre 2026 (15f49bbb). Dix nouvelles poses, planche d’essai de 120 images, 160 captures et 335 contrôles ciblés réussis en copie v0.270. Raccord à la garde v0.272 proposé avec six poses complètes et des intermédiaires calculés. 154 captures, validateur sans problème et 313 contrôles ciblés. Raccord de la frappe validé pour le prototype par le porteur le 29 novembre 2026 (729aebcd), à brancher. Grille 12 × 10 éprouvée en copie d’essai (267 contrôles ciblés réussis), à intégrer par Claude Code. Séquence complète à produire. Cri de guerre validé par le porteur le 29 novembre 2026 (01c05806), à brancher. Planche d’essai de 120 cellules, deux ondulations et un repère sur l’allié renforcé. Raccord du cri à la garde actuelle proposé en copie v0.272, cadence vérifiée à ×1 et ×2, validé pour le prototype par le porteur le 29 novembre 2026 (24119203), à brancher. [Fiche et comparaison](design/Visuels_Seigneur_de_guerre.md).

**29 novembre — Paladin du Rempart.** Pose fixe masculine du type 48 validée le 29 novembre 2026 (8930b81a). Garde validée le 29 novembre 2026 (74f5a44e). Projection de lumière validée le 29 novembre 2026 (97edcd02), à intégrer pour defender.alliance.paladin. Elle remplace l’essai de frappe au contact. Trois angles, départ de la tête du marteau à 0,46 s et arrivée à 0,63 s. 146 captures en v0.270, validateur à zéro problème et 334 contrôles ciblés réussis. [Fiche et comparaison](design/Visuels_Paladin_du_Rempart.md).

**29 novembre — Crabe pilleur.** Pose fixe validée le 29 novembre 2026 (5c5be361), à brancher. La démarche latérale a été validée (841874c9), puis le porteur a demandé de voir le Crabe de face dès son entrée sur la route. Marche avec entrée de face validée le 29 novembre 2026 (2fefd428) et prête à brancher depuis crabe_entree_v0270. Deux cycles réorientés selon le déplacement, 450 captures v0.270 sur les missions 171 et 172 dans les deux factions, 2 880 contrôles de contours, validateur et 2 784 contrôles ciblés réussis. Élimination proposée avec affaissement dans la dernière orientation et projection de sable humide (d2afd1f7). [Fiche et captures](design/Visuels_Crabe_Pilleur.md).

**28 novembre — Taupe des galeries.** Pose en surface validée le 28 novembre 2026 (786499f8), à brancher. 80 captures avant-après sur v0.270 avec et sans passage sous terre sur les missions 131 et 134 dans les deux factions. Trois suites ciblées réussies (6 987 contrôles). Marche validée le 29 novembre 2026 (98444613), à brancher. Deux cycles de 64 poses, 512 captures retenues en combat et les quatre suites ciblées réussies. Passage sous terre validé le 29 novembre 2026 (720f1976), à brancher. Planches d’entrée, de monticule et de sortie. 544 captures v0.270, validateur et quatre suites ciblées réussis. Élimination validée le 29 novembre 2026 (2e73e8ce), à brancher. Affaissement en surface et poussière grise. 216 captures sur v0.270, validateur et quatre suites ciblées réussis. [Fiche et captures](design/Visuels_Taupe_Galeries.md).

**28 novembre — Scorpion des dunes.** Pose fixe validée par le porteur le 28 novembre 2026 (270afb28), à brancher. 56 captures avant-après sur v0.270, missions 111 et 114 en Alliance et Horde avec et sans rafale. Les trois suites ciblées totalisent 6 017 contrôles réussis. Course validée par le porteur le 28 novembre 2026 (5c40a3ae), à brancher. 120 poses, 384 captures v0.270 avec accélération ×2 mesurée en rafale, dos en montée et validateur à zéro problème. Élimination validée le 28 novembre 2026 (acac6997), à brancher. Affaissement bref et poussière de sable, 192 captures dans et hors rafale sur v0.270, validateur et quatre suites ciblées réussis. [Fiche et captures](design/Visuels_Scorpion_Dunes.md).

**28 novembre — Silhouettes du Golem de magma et de la Braise.** Deux PNG pour les profils 14 et 15, 56 captures v0.264 dans les deux factions et suites ciblées réussies. Deux Braises générées à chaque éclatement. Leurs appuis ne sont séparés que de 9 px sur une ligne droite et les silhouettes se recouvrent. Poses fixes validées le 28 novembre 2026 (419f6446). Marche du Golem révisée après le retour du porteur. Planche de face initiale reprise à l’identique, genoux et appuis retravaillés dans la vue de dos. 448 nouvelles captures sur deux virages de la mission 71 (v0.264), validateur et trois suites ciblées réussis. Marche validée par le porteur le 28 novembre 2026 (9c4ae96e), à brancher sur le Golem. Course de la Braise validée le 28 novembre 2026 (78fb84a8), à brancher. Éclatement du Golem validé dans sa version actuelle par le porteur le 28 novembre 2026 (f70b7100), à brancher. Planche de 32 poses, ouverture visuelle des deux Braises, 208 captures des deux factions sur v0.270, validateur et quatre suites ciblées réussis. Élimination de la Braise validée le 28 novembre 2026 (67de7243), à brancher. Extinction au sol en 0,30 s, effet mutualisé pour les éliminations proches et 192 captures v0.270. Validateur et quatre suites ciblées réussis. [Fiche et captures](design/Visuels_Golem_Braise.md).

**28 novembre — Élimination du Bouquetin.** Fondu de la dernière posture et poussière mutualisée pour les chutes groupées. 152 captures v0.264, validateur à zéro problème, 318 contrôles ciblés réussis. Élimination validée le 28 novembre 2026 (9ce24ce7). Prête à intégrer. [GIF et fiche](design/Visuels_Bouquetin_Cretes.md#élimination--poussière-au-sol).

**28 novembre — Charge du Bouquetin.** Posture de charge et retour à la marche, essayés en combat sur v0.264. 492 captures, 11 520 contours contrôlés, validateur et 2 492 contrôles ciblés réussis. Charge validée le 28 novembre 2026 (3fd547c7). Prête à intégrer. Mort à produire. [GIF et fiche](design/Visuels_Bouquetin_Cretes.md#charge--mise-en-mouvement-et-récupération).

**28 novembre — Marche du Bouquetin des crêtes.** Deux planches de 60 images, foulée de 16 px et inclinaison de 13,3° à l’essai. 432 captures v0.263, 2 880 contrôles de contour sans fragment, validateur et 1 781 contrôles ciblés réussis. Marche validée le 28 novembre 2026 (6b9c4c9b). Prête à intégrer. Charge et mort à produire. [GIF et fiche](design/Visuels_Bouquetin_Cretes.md#marche--120-poses).

**28 novembre — Silhouette du Bouquetin des crêtes.** Pose fixe transparente de profil 13, essayée sur les missions 31 et 37 dans les deux factions. 48 captures v0.263 et 1 241 contrôles ciblés réussis dans la copie d’essai. Silhouette validée le 28 novembre 2026 (f3c95498). Marche, charge et mort à produire. [Fiche et captures](design/Visuels_Bouquetin_Cretes.md).

**28 novembre — Icônes et aura des champions héroïques.** Douze pictogrammes de 11 px et aura segmentée. Les douze traits ont été contrôlés à taille native dans les deux factions. 182 captures v0.263 et 3 851 contrôles ciblés réussis. Validé par le porteur le 28 novembre 2026. Prêt à brancher par Claude Code (d7a5ed24). [Planche et comparaison](design/Visuels_Champions_Heroiques.md).

**28 novembre — Habillage des Courants ascendants.** Quatre planches pour `effect.updraft`. Essai de bond visuel à 0,34 s sur les routes, ombre au sol et reprise de la marche. 153 captures v0.263, dont le rappel héroïque de la mission 166. Validateur et 1 428 contrôles ciblés réussis. En attente d’avis du porteur et de branchement. [GIF et fiche](design/Visuels_Courants_Ascendants.md).

**24 novembre — Habillage du Cor d’alarme.** Cinq planches pour `effect.alarm`, cor dans le bandeau, bouclier doré compact, éclats d’application et de rupture. 159 captures v0.248 sur quatre missions dans les deux factions. Validateur à zéro problème et 6 669 contrôles ciblés réussis. Premier jet validé par le porteur, avec lisibilité des boucliers à affiner ensuite. Lot 1ceb2750 prêt à brancher. [GIF et fiche](design/Visuels_Cor_Alarme.md).

**24 novembre — Habillage des Vapeurs toxiques.** Deux planches pour `effect.miasma`, émises depuis les bassins puis autour des pieds des défenseurs. 151 captures v0.248 sur quatre cartes (41, 48, 51 et 58) dans les deux factions. Validateur et 1 393 contrôles ciblés réussis. Premier jet validé par le porteur le 24 novembre 2026. Prêt à brancher par Claude Code (5069d4fd). [GIF et fiche](design/Visuels_Vapeurs_Toxiques.md).

**24 novembre — Habillage de la Crue du Gué.** Deux planches pour `effect.flood`. Eau au centre des routes, écume qui suit les tronçons et retrait progressif. 145 captures des missions 2, 4, 11 et 20 dans les deux factions. Validateur à zéro problème, 1 392 contrôles ciblés réussis. Première version validée par le porteur le 24 novembre 2026. Prête à brancher par Claude Code (1220a07b). [GIF et fiche](design/Visuels_Crue_Gue.md).

**24 novembre — Habillage du Drain d’âmes.** Cinq planches pour `effect.souldrain`. Volutes de lisière et transfert violet vers l’ennemi soigné. Essai d’un et trois soins, plus un déclenchement par les défenseurs. 95 captures, validateur à zéro problème et 7 753 contrôles ciblés réussis. Validé par le porteur le 24 novembre 2026. Lot prêt à brancher par Claude Code (666c6ac9). [GIF et fiche](design/Visuels_Drain_Ames.md).

**24 novembre — Chute et dégagement de l’Éboulement.** Le porteur retient le dégagement de l’amas. La chute a été reprise en cinq arrivées successives (41 images en 0,68 s). Essai en combat sur les missions 121 et 134 dans les deux factions. Les temps de réouverture sont identiques. Validateur et suites ciblées réussis. Le porteur valide aussi la chute révisée le 24 novembre 2026. Lot prêt à brancher par Claude Code (ff4df682). [GIF et raccords](design/Visuels_Transitions_Eboulement.md).

**24 novembre — Contrôle des cinq affixes étendus.** 50 missions en v0.244, puis 13 reprises en v0.247 dans les deux factions. Sur les mines 121, 122, 125 et 128, les deux premiers ours sortent à 17,0 et 17,3 s et se chevauchent. Les marches approuvées de l’Ours et de la Tortue ainsi que l’inclinaison de 13,3° sont intégrées en v0.247. [Bilan et captures](design/Visuels_Affixes_Controles_v0247.md).

**23 novembre — Ours sauvage, fragments de pattes corrigés.** Le découpage source des deux pattes avant dupliquait des griffes. Répartition exclusive sous le ventre, 120 poses et 2 880 contours testés à taille native, 1 188 captures en combat et quatre suites ciblées. Angle de 13,3° conservé. Le porteur valide les planches corrigées le 23 novembre 2026 (5a9e4c1e). Prêtes pour intégration par Claude Code. [Fiche](design/Visuels_Marche_Ours.md#correction-des-fragments-de-pattes).

**23 novembre — Ours sauvage, quatre appuis et angle validé.** Le porteur valide 13,3° et demande de reprendre les pattes. Deux planches de 60 images, foulée de 19 px, comparées sur 1 188 captures et quatre suites ciblées au vert. La démarche attend l’avis du porteur. [Fiche et vidéos](design/Visuels_Marche_Ours.md#marche-reprise-à-partir-des-quatre-appuis).

**23 novembre — Ours sauvage, patte avant et inclinaison.** Correction locale sur 19 images et comparaison de la même marche à plat et inclinée à 13,3°. 864 captures sur copie v0.244 en ligne droite, en virage et en montée. Contrôles ciblés réussis. En attente du porteur. [Fiche et vidéos](design/Visuels_Marche_Ours.md#correction-de-la-patte-avant-et-essai-dinclinaison).

**23 novembre — Marche de l’Ours sauvage.** Cycle de 60 images essayé en combat sur la mission 1 à ×1 et ×2 dans les deux factions. 412 captures sur copie v0.244, validateur à zéro problème et 5 015 contrôles ciblés. Proposition en attente de l’avis du porteur. [Fiche et vidéos](design/Visuels_Marche_Ours.md).

**23 novembre — Tortue gardienne, inclinaison sur le chemin.** Démarche à 60 images jugée satisfaisante, test demandé sur l’angle. Comparatif 0°, 13,3° et 26,6° sur copie v0.244, 864 captures et quatre suites ciblées. Le porteur valide 13,3° le 23 novembre 2026. Marche de 60 images (d5ed8d75) et résultat de l’essai (a6951c04) prêts pour intégration par Claude Code. [Fiche](design/Visuels_Marche_Tortue_Gardienne.md#inclinaison-suivant-le-chemin).

**23 novembre — Tortue gardienne, démarche d’origine à 60 images.** Le porteur préfère le mouvement d’origine. Les douze poses clés sont conservées et la planche compte 60 images. Comparatifs à 60 et 120 IPS sur 1 040 captures, validateur et quatre suites ciblées au vert. Planche d’origine retenue avec l’inclinaison de 13,3°. [Fiche](design/Visuels_Marche_Tortue_Gardienne.md#démarche-dorigine-avec-60-images-par-foulée).

**23 novembre — Tortue gardienne, démarche reconstruite autour des appuis.** Le porteur souhaitait encore plus de fluidité après l’essai 36–48. Cycle continu par patte, avec deux planches de 48 images. 936 captures comparées à ×1 et ×2 en ligne droite, au premier virage et sur une diagonale montante. Validateur à zéro problème, quatre suites ciblées au vert. Proposition en attente du porteur. [Comparatifs](design/Visuels_Marche_Tortue_Gardienne.md#marche-reconstruite-autour-des-appuis-au-sol).

**23 novembre — Tortue gardienne, comparatif 36 et 48 images.** Sur 624 captures à pas de 1/60 s à ×1 et ×2, la version à 48 réduit les répétitions de poses à ×1 et les variations fréquentes à ×2. Validateur à zéro problème et quatre suites ciblées au vert. Planche proposée, intégration en attente de l’avis du porteur. [Comparatif](design/Visuels_Marche_Tortue_Gardienne.md#comparatif-entre-36-et-48-images-par-foulée).

**23 novembre — Marche lissée de la Tortue gardienne.** Le porteur souhaitait plus de fluidité. Cycle à 36 images, foulée de 13 px conservée, 576 captures à ×1 et ×2 dans les deux factions. Validateur à zéro problème et quatre suites ciblées au vert. Proposition en attente de l’avis du porteur. [Comparatifs](design/Visuels_Marche_Tortue_Gardienne.md#cycle-lissé-sur-retour-du-porteur).

**23 novembre — Marche de la Tortue gardienne des berges.** Premier cycle de douze dessins, essayé dans les deux factions à ×1 et ×2 sur copie v0.243. 146 captures, validateur à zéro problème et quatre suites ciblées au vert. Vue de trois quarts avec miroir en virage. Proposition en attente du porteur. [Fiche et GIF](design/Visuels_Marche_Tortue_Gardienne.md).

**23 novembre — Relève du Revenant redessinée.** Après le retour du porteur sur l’ancienne gestuelle, nouvelle planche à 16 dessins complets proposée. Vue en combat sur copie v0.243 à la mission 191, dans les deux factions, avec 84 captures et trois suites ciblées. Le porteur trouve la nouvelle gestuelle meilleure. Contrôle supplémentaire de cadence réussi à ×1 et ×2 dans les deux factions, avec un arrêt du temps dans l’atelier. Validée par le porteur le 23 novembre 2026 (lot cfb41268), prête pour intégration. [Fiche et GIF](design/Visuels_Releve_Revenant_Dessinee.md).

**23 novembre — Appui du Revenant lors de la relève.** Comparatif sur copie v0.241, en ligne droite et en virage dans les deux factions. 248 captures et trois suites réussies. Le point d’appui reste fixe pendant 0,15 s puis rejoint sa position à 0,72 s. Essai antérieur à la demande de redessiner la relève. [Fiche et GIF](design/Visuels_Appui_Releve_Revenant.md).

**23 novembre — Décor du Gué, missions 1 à 20.** Cinq pièces pour dix plateaux, plus rivière et pont pour les missions 1 et 11. 48 captures en combat et trois suites ciblées réussies sur copie v0.241. Lot 3feb9b09 validé par le porteur le 23 novembre 2026, à intégrer par Claude Code. [Fiche](design/Visuels_Gue_01_20.md).

**22 novembre — Décor des Ardoises, missions 21 à 40.** Six pièces pour onze plateaux, avec 48 captures en combat dans les deux factions sur copie v0.241. 2 021 vérifications d’emprise sur les onze cartes et quatre suites ciblées réussies, soit 14 397 contrôles. Lot 6ecb5d3 validé le 22 novembre 2026, à intégrer par Claude Code. [Fiche](design/Visuels_Ardoises_21_40.md).

**22 novembre — Éclat d’élimination de la Garnison.** Planche commune de 12 images sur 0,25 s pour les deux capitaines. 20 séquences, 280 images comparées dans les quatre diagonales et avec trois éliminations simultanées, sur copie v0.241. Validateur à zéro problème sur 64 dossiers et 480 contrôles ciblés réussis. Lot 17c7c760 validé par le porteur le 22 novembre 2026, à brancher par Claude Code. [Fiche](design/Visuels_Garnison.md#éclat-au-sol-commun-aux-deux-capitaines).

**22 novembre — Aigle des cimes et Revenant, v0.241.** Portraits, vol, marche et relève présents et vérifiés. Essai de filtrage comparé en jeu, les détails du Revenant s’adoucissent. Réglages publiés conservés. Après un coup fatal le revenant récupère 50 % de ses PV et avance de 19,6 px pendant sa relève, ce qui produit un glissement. Constat transmis à Claude Code. Six suites et 8 784 contrôles réussis. [Fiche](design/Visuels_Aigle_Revenant_V0241.md).

**22 novembre — Effets de boutique sur v0.241.** Sept captures après des tirs réels, quatre mises en place pour les auras et explosions et quatre comparatifs d’états simultanés. Les cercles actuels s’occultent en groupe dense. Rangées compactes validées par le porteur le 22 novembre 2026 (815fc15). Transition progressive contrôlée au rapprochement et à l’éloignement dans les deux factions sur 340 captures en atelier, à brancher par Claude Code. 157 contrôles des effets réussis. Bandeau fixe vérifié sur le jeu exporté en 36, 39 et 180. [Fiche](design/Visuels_Effets_Boutique.md).

**22 novembre — Marais, missions 51 à 60.** 39 bassins décoratifs redessinés. 58 captures sur copie v0.240, dont régénération dans l’eau en 51 et trajet central sec au Carrefour en 58, dans les deux factions. 18 479 contrôles ciblés réussis. Lot 933da20 validé par le porteur le 22 novembre 2026, à intégrer par Claude Code. [Fiche](design/Visuels_Marais_51_60.md).

**22 novembre — Marais, missions 46 à 50.** Dix-huit bassins adaptés et quatre pièces réutilisées du lot 41–45, dont le pan de mur effondré pour la Nef. Vingt-quatre vues de combat sur copie v0.240, dont quatre à 13 s aux jonctions de 47 et 50 dans les deux factions. 4 448 contrôles du chapitre et 13 580 du décor réussis. Lot 65638f3 validé par le porteur le 22 novembre 2026, à intégrer par Claude Code. [Fiche](design/Visuels_Marais_46_50.md).

**22 novembre — Marais, missions 41 à 45.** Vingt bassins redessinés dans leurs limites, saule, roseaux et deux ruines dont l’arche compacte du Cloître. Vingt captures en combat sur copie v0.240, avec et sans l’habillage dans les deux factions. 4 448 contrôles du chapitre et 13 580 du décor réussis. Lot 5ae3c06 validé par le porteur le 22 novembre 2026, à brancher par Claude Code. [Fiche](design/Visuels_Marais_41_45.md).

**22 novembre — Dégâts des forteresses.** Six calques pour l’Alliance et la Horde, trois degrés de dégâts par faction. Essai sur copie v0.240, vingt captures dont quatre après des arrivées d’ennemis calculées par le modèle. 36 contrôles de condition et 438 contrôles des événements royaux réussis. Lot c81b52a validé par le porteur le 22 novembre 2026, à intégrer par Claude Code dans `_draw_fortress`. [Fiche](design/Visuels_Degats_Forteresses.md).

**22 novembre — Vents contraires, missions 31 à 40.** Rafales au sol proposées, boucle de 60 images à 24 ips. Vérifiées sur copie de la v0.240 dans les deux factions, à ×1 et ×2 et en pause dans l’atelier. 63 dossiers d’animation sans problème et 6 870 contrôles ciblés réussis. Chevauchement Brume marine–Entrée 1 corrigé en 174 et 180. Le bandeau permanent de Vents contraires passe sur la chaussée en 36 et 39, signalement à Claude Code. Lot 208a6aa validé par le porteur le 22 novembre 2026, à brancher par Claude Code. [Fiche](design/Visuels_Vents_Contraires.md).

**22 novembre — Nouveaux tracés du littoral et de la nécropole, missions 161 à 200.** 200 placements adaptés. 88 captures en combat à ×1 dans les deux factions sur une copie de la v0.238. Brume marine vérifiée sur 171 à 180, avec annonce et dissipation échantillonnées en 174 et 180. Revenants présents sur les vingt vues de 191 à 200. 19 230 contrôles de géométrie et 25 045 contrôles des chapitres et mécanismes passent. Chevauchement bandeau–entrées signalé à Claude. Avis du porteur attendu avant activation. [Littoral](design/Visuels_Cotes_Recifs.md#décors-sur-les-nouveaux-tracés-des-missions-161-à-180) · [Nécropole](design/Visuels_Necropole.md#décors-sur-les-nouveaux-tracés-des-missions-181-à-200).

**22 novembre — Îles des aigles, missions 151 à 160.** 50 emplacements adaptés et vingt vues de la vague 3 avec aigles dans les deux factions sur copie v0.238. Tours déplacées en 158 et 160 et captures reprises. 11 390 contrôles de décor, 5 786 du chapitre et 1 278 du mouvement des ennemis réussis. Avis du porteur attendu avant activation. [Captures](design/Visuels_Iles_Flottantes.md#décor-sur-les-nouveaux-tracés-des-missions-151-à-160).

**22 novembre — Îles flottantes, missions 141 à 150.** 50 emplacements adaptés aux nouveaux tracés. Vingt captures en combat dans les deux factions sur copie v0.238, dont deux reprises après déplacement des rochers en 147. 11 390 contrôles décor incluant les îles et 5 580 contrôles du chapitre réussis. Lot 60d2efe validé par le porteur le 22 novembre 2026, à activer par Claude Code. [Captures](design/Visuels_Iles_Flottantes.md#décor-sur-les-nouveaux-tracés-des-missions-141-à-150).

**22 novembre — Éboulement, décors des missions 131 à 140.** 50 emplacements adaptés aux nouveaux tracés. 34 captures en combat dans les deux factions sur copie v0.238, dont les blocages des trois entrées de la Voûte Instable. 12 000 contrôles décor incluant les mines, 498 contrôles Éboulement et 5 746 du chapitre réussis. Chevauchement bandeau–étiquettes confirmé en 134 et 140, consigné pour Claude. Lot f2a2d99 validé par le porteur le 22 novembre 2026, à activer par Claude Code. [Captures](design/Visuels_Biome_Mines.md#décor-sur-les-nouveaux-tracés-des-missions-131-à-140).

**22 novembre — Mines, missions 121 à 130.** 50 emplacements adaptés sur les nouveaux tracés et vingt captures en combat dans les deux factions sur copie v0.238. Retouches de lisibilité en 124 et 127. 11 130 contrôles décor incluant les mines et 5 024 contrôles du chapitre réussis. Lot 23713fc validé par le porteur le 22 novembre 2026, à activer par Claude Code. [Captures](design/Visuels_Biome_Mines.md#décor-sur-les-nouveaux-tracés-des-missions-121-à-130).

**22 novembre — Tempête de sable, décors des missions 111 à 120.** 50 emplacements adaptés et 28 captures en combat sur copie v0.238. Les 20 scènes en rafale couvrent les deux factions. 11 010 contrôles de décor, 78 de tempête et 4 776 du chapitre réussis. Chevauchement bandeau de tempête et Entrée 1 sur 116, 117 et 120 signalé à Claude Code. Lot f438dd5 validé par le porteur le 22 novembre 2026, à activer par Claude Code. [Captures](design/Visuels_Biome_Desert.md#décor-sur-les-nouveaux-tracés-des-missions-111-à-120).

**22 novembre — Décor du désert, missions 101 à 110.** 50 emplacements adaptés aux nouveaux tracés, avec citerne à L’Oasis Asséchée et au Puits Perdu et sarcophage à la Nécropole Ancienne. Vingt captures à la vague 5 dans les deux factions sur copie v0.238, dont deux reprises après le déplacement d’un rocher en 101. 11 240 contrôles décor et 4 714 contrôles du chapitre réussis. Lot a317885 validé par le porteur le 22 novembre 2026, prêt à activer par Claude Code. [Captures](design/Visuels_Biome_Desert.md#décor-sur-les-nouveaux-tracés-des-missions-101-à-110).

**22 novembre — Décors des citadelles, missions 91 à 100.** Les 53 emplacements des tours, portails, remparts et étendards ont été contrôlés sur les nouveaux tracés des deux factions. Vingt captures sur la vague 5, dont deux refaites après déplacement de l’étendard de L’Armurerie. 11 418 contrôles de décor et 4 474 contrôles de Garnison réussis sur copie v0.238 avec les dix cartes activées. Avis du porteur attendu avant levée du masquage de garrison_* par Claude Code. [Captures](design/Visuels_Citadelles.md#décors-adaptés-aux-nouveaux-tracés-des-missions-91-à-100).

**22 novembre — Chef de guerre vétéran, type 45.** Quatre nouvelles poses au retour du bras après le retour du porteur. 64 images dont 63 distinctes, en 64/60 s. Poses jusqu’au lâcher à 0,40 s conservées. Marges transparentes réduites, origine ajustée de 4 pixels sur la planche pour garder le même ancrage à l’écran. Six tirs en mission 94 sur copie v0.238, à gauche et à droite à ×1 et ×2 avec pause. 60 dossiers valides, 201 contrôles d’animation, 77 d’effets d’unités et 135 de boutique réussis. [Planche et captures](design/Visuels_Boutique_Chef_Guerre_Veteran.md#lancer-de-la-hache). Lot 2199f08 validé pour cette version par le porteur le 22 novembre 2026, à intégrer.

**22 novembre — Gobelin des braises, type 44.** Seize poses de la main et de l’avant-bras sur 60 images et 0,96 s. La braise facettée se forme au creux de la main et part à 0,40 s, index 25. À la demande du porteur, la pointe est alignée sur le segment de vol. Axe de l’image dans lacher.json. Sur la copie v0.236, l’étoile de volatilité apparaît à l’impact, renouvellement continu et impact sans vol vérifiés. Six tirs à gauche et à droite, à ×1 et ×2 avec pause en mission 94, vers le haut à droite et vers le bas à gauche. Dix directions testées pour la rotation de la pointe. 56 dossiers valides, 197 contrôles d’animation, 77 des effets et 93 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Gobelin_Kamikaze.md#formation-et-lancer-de-la-braise). Lot d9fea47 validé le 22 novembre 2026, à intégrer par Claude Code.

**22 novembre — Baliste de guerre, type 43.** Châssis et servant sur un dessin fixe, 60 images sur 0,96 s (59 distinctes). Corde continue, mouvement du poignet et carreau en couches. Départ à 0,32 s sur le rail vide, index 20. Quatre tirs en mission 94 sur v0.236, dans les deux sens à ×1 et ×2 avec pause. Multiplicateurs de progression vérifiés. 56 dossiers valides, 197 contrôles d’animation, 77 des effets et 93 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Baliste_Guerre.md#tir-et-réarmement). Lot 8372ff5 validé le 22 novembre 2026, à intégrer par Claude Code.

**22 novembre — Poseur de mines, type 42.** Huit poses intermédiaires ajoutées à la demande du porteur. Vingt poses distinctes, 60 images sur 0,96 s. Disque runique lâché à 0,40 s, index 25. Genou, appui avant et caisse calés. Disque orange en rotation sur l’arc de 15 px existant. Cinq tirs en mission 94 sur copie v0.236, dans les deux sens à ×1 et ×2 avec pause. Multiplicateurs de progression vérifiés. 56 dossiers valides, 197 contrôles d’animation, 77 des effets et 93 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Poseur_Mines.md#lancer-du-disque). Lot 9aae568 validé le 22 novembre 2026, à intégrer par Claude Code.

**22 novembre — Pillard gobelin, type 41.** Douze poses, 48 images sur 0,96 s. Jeton de bronze à trois encoches lancé à 0,36 s, sur l’arc existant. Sac et appuis calés. Six tirs en mission 94 à gauche et à droite, à ×1 et ×2 avec pause. Badge et bonus de pillage vérifiés. 49 dossiers valides, 190 contrôles d’animation, 77 des effets et 28 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Pillard_Gobelin.md#lancer-du-jeton). Lot 0ab5281 validé le 22 novembre 2026. Le porteur demande le badge à l’impact. Raccord visuel vérifié sur copie locale, à intégrer par Claude Code.

**21 novembre — Vétéran royal, type 40.** Douze poses, 48 images sur 0,96 s. Carreau à 0,36 s à la sortie de l’arbalète, puis réarmement. Taille et appuis calés. Un détail bleu reste visible au rail après le tir dans la planche d’essai. Six tirs en mission 94 à ×1 et ×2 avec pause dans les deux sens. Bonus de vagues vérifié. 49 dossiers valides, 190 contrôles d’animation, 77 des effets et 28 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Veteran_Royal.md#tir-et-réarmement). Lot 20550ee validé par le porteur, à intégrer par Claude Code.

**21 novembre — Alchimiste gnome, type 39.** Quatre intermédiaires ajoutés autour du lâcher, du repli et de la recharge. Quinze poses distinctes, 48 images sur 0,96 s. Fiole lâchée à 0,40 s sur la première main ouverte (image 20 à partir de zéro). Appuis et hauteur calés. Fiole ambrée en rotation sur l’arc existant. Six tirs en mission 94 sur copie v0.235, à gauche et à droite, à ×1 et ×2 avec pause. Volatilité et étoile vérifiées. 49 dossiers valides, 190 contrôles d’animation, 77 des effets et 28 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Alchimiste.md#lancer-de-la-fiole). Lot 02cb36d validé le 21 novembre 2026, à intégrer par Claude Code.

**21 novembre — Balliste royale, type 38.** Le porteur a relevé l’instabilité du châssis et du servant après l’ajout de poses intermédiaires. Le cycle de 36 images sur 0,96 s est reconstruit à partir d’un dessin fixe, avec mouvement local du poignet, d’une corde continue et du carreau. Les appuis, la plaque et les lunettes sont calés. Carreau libéré à 0,32 s sur le rail vide (image 12 à partir de zéro), nouveau repère dans lacher.json. Quatre tirs en mission 94, à gauche et à droite, à ×1 et ×2 avec pause, en visée quasi horizontale. 49 dossiers valides, 190 contrôles d’animation, 77 des effets et 28 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Balliste_Royale.md#recul-et-réarmement). Lot 6b93bd1 validé le 21 novembre 2026, à intégrer par Claude Code.

**21 novembre — Piégeur nain, type 37.** Lancer par le bas en huit poses, 22 images sur 0,88 s. Cartouche au bois brun et à sangle orange, départ à 0,36 s sur la main ouverte, trajectoire en cloche et rotation. Six tirs vérifiés en mission 94 v0.235 dans les deux sens, à ×1 et ×2 avec pause. Multiplicateurs de progression vérifiés. 49 dossiers valides, 190 contrôles d’animation, 77 des effets d’unités et 28 de boutique réussis. [Planche et capture](design/Visuels_Boutique_Piegeur_Nain.md#lancer-de-la-cartouche). Lot 4fb5e10 validé par le porteur le 21 novembre 2026, à intégrer par Claude Code.

**21 novembre — Marchand mercenaire, type 36.** Essai du lancer de pièce. Huit poses distinctes sur 22 images et 0,88 s. Pièce lâchée à 0,40 s à l’ouverture des doigts. Six tirs en mission 94 sur copie v0.235, à gauche et à droite, à ×1 et ×2 avec pause. Le trajet rectiligne, le badge de pillage et son bonus de +120 % sont vérifiés. 49 dossiers valides, 190 contrôles d’animation, 77 des effets d’unités et 28 de la boutique réussis. [Essai et planche](design/Visuels_Boutique_Marchand_Mercenaire.md#lancer-de-la-pièce). Lot bcf83a3 validé le 21 novembre 2026, à intégrer par Claude Code.

**21 novembre — Ancien des tribus, type 35.** Huit poses de frappe au tambour. Départ de l’onde cuivrée au contact à 0,36 s. Six tirs vérifiés en mission 94 v0.235, aux deux vitesses et dans les deux sens avec pause. Aura de +40 % vérifiée sur le Lanceur de haches voisin. 49 dossiers valides, 190 contrôles d’animation et 77 des effets réussis. [Essai en jeu](design/Visuels_Boutique_Ancien_Tribus.md#frappe-du-tambour). Lot b1b0f16 validé par le porteur, à intégrer par Claude Code.

**21 novembre — Totem de guerre, type 34.** Essai de charge de la gemme, impulsion rose à 0,30 s et apparition du premier losange à l’arrivée à 0,42 s. Dix tirs vérifiés en mission 94 v0.235, gauche et droite à ×1 et ×2 avec pause. 49 dossiers valides, 190 contrôles d’animation, 77 des effets d’unités et 28 des effets de boutique réussis. [Capture et repères](design/Visuels_Boutique_Totem_Guerre.md#charge-de-la-gemme-et-impulsion). Lot b36a4eb validé, prêt à intégrer.

**21 novembre — Chaman des marais, type 33.** Geste validé. Six dessins intermédiaires ajoutés à la demande du porteur. 14 poses distinctes sur 33 images, formation et départ du même feu follet à 0,40 s. Dix tirs en mission 94 v0.235 dans les deux sens à ×1 et ×2 avec pause. Ralentissement et malédiction vérifiés sur la cible. 49 dossiers valides, 190 contrôles d’animation et 77 des effets réussis. [Essai et repères](design/Visuels_Boutique_Chaman_Marais.md#rituel-du-feu-follet). Les intermédiaires ont été validés. Après le retour du porteur sur quatre poses, reprise du contour et du raccord d’origine de la main. La volute passe derrière la main. Lot a89ce33 validé, prêt à intégrer.

**21 novembre — Prêtre guerrier, type 32.** Essai du tir doré en neuf poses, départ à 0,32 s et livre calé à la hanche. Six tirs en mission 94 sur copie v0.234, à ×1 et ×2 avec pause. Bénédiction de +40 % vérifiée sur l’archer à portée. Validateur à zéro problème sur 48 dossiers, 189 contrôles d’animation et 77 des effets réussis. Geste de référence validé. Deux visées supplémentaires ajoutées et contrôlées sur 18 tirs en mission 94 v0.235. La bénédiction reste vérifiée à +40 %. [Captures des trois visées](design/Visuels_Boutique_Pretre_Guerrier.md#trois-inclinaisons-de-tir). Le porteur a signalé une troisième main sur la planche d’essai écartée. Le contrôle des 15 poses distinctes du lot c2d19e8 confirme deux bras et deux mains dans toutes les vues. Le porteur a validé le résultat du contrôle. Les fichiers du lot c2d19e8 sont ceux de l’essai rejoué en v0.235. [Contrôle des poses](design/essais/gestes_combat/pretre_guerrier/Controle_toutes_les_poses.png).

**21 novembre — Éclaireur-observateur, type 31.** Signal au fanion à 0,32 s. Le porteur a retenu le geste et demandé davantage de fluidité. Le recalage de la tête, du buste et des deux appuis réduit les déplacements involontaires. Deux poses intermédiaires de plus au passage du fanion près de la verticale. 16 dessins distincts sur 28 images, signal maintenu à 0,32 s. Après retour du porteur, le pointage reste visible 0,288 s et la capture montre un cycle complet aux deux vitesses. Dix marquages en mission 94 v0.233, dans les deux sens à ×1 et ×2 avec pause. 48 dossiers valides, 189 contrôles d’animation et 77 des effets réussis. [Capture et repères](design/Visuels_Boutique_Observateur.md#signal-au-fanion). Geste validé par le porteur. Lot 88784cf prêt à intégrer par Claude Code.

**21 novembre — Mage de givre, type 30.** Essai en huit dessins entiers, formation et départ du même éclat à 0,36 s. Dix tirs en mission 94 v0.233 dans les deux sens à ×1 et ×2 avec pause. Le ralentissement est appliqué dans la simulation. 47 dossiers valides, 188 contrôles d’animation et 77 des effets réussis. Le porteur a validé le geste de référence. Deux visées ajoutées, −32° et +22°. 18 tirs sur les missions 93 et 94, pause et ralentissement vérifiés. [Captures des trois visées](design/Visuels_Boutique_Mage_Givre.md#trois-inclinaisons-de-tir). Le porteur a donné son feu vert pour poursuivre. Lot 43b95a7 prêt à intégrer.

**21 novembre — Sarbacane gobeline, type 29.** Le porteur a retenu le geste presque horizontal. Deux angles ajoutés, environ −22° et +16°. 18 tirs en mission 94 v0.233, des deux côtés à ×1 et ×2 avec pause. Validateur à zéro problème sur 46 dossiers, 187 contrôles d’animation et 77 des effets réussis. [Captures des trois visées](design/Visuels_Boutique_Sarbacane.md#trois-inclinaisons-de-tir). Le porteur a donné son feu vert pour poursuivre. Lot 112ffcd prêt à intégrer.

**21 novembre — Lanceur de masse orc, type 28.** Le porteur a retenu la direction des six poses entières et a demandé plus de poses intermédiaires. Six dessins s’ajoutent aux six originaux. La main s’ouvre à 0,56 s et les bottes restent alignées. La pose qui précède le lâcher ne dure plus qu’une image après le retour du porteur sur la cadence. Après le signalement d’un clignotement, la palette du cuir et du tissu de la pose masse levée a été harmonisée. Angle neutre retenu par le porteur, décliné à −12°, +12°, +24° et +36°. 20 tirs en mission 94 v0.233, dans les deux sens à ×1 et ×2 avec pause. Zéro problème sur 45 dossiers, 186 contrôles d’animation et 77 des effets réussis. [Captures](design/Visuels_Boutique_Lanceur_Masse.md#cinq-inclinaisons-en-poses-entières). Les cinq inclinaisons sont validées pour cette version. Lot visuel 5238ec8 prêt à intégrer par Claude Code.

**17 novembre — Lanceur double troll, type 27.** Deux bras alternés, trois inclinaisons par bras et une hache lancée à 0,48 s. Huit tirs en mission 94 v0.226, à gauche et à droite, ×1 et ×2, avec pause. Zéro problème sur 43 dossiers, 184 contrôles d’animation et 77 contrôles des effets réussis. [Fiche et capture](design/Visuels_Boutique_Lanceur_Double.md#deux-bras-alternés). Retour favorable du porteur le 17 novembre 2026 (« ok pas mal »). Lot `b779d4d` prêt pour l’intégration.

**17 novembre — Hache en chaîne, type 26.** Cinq inclinaisons, geste depuis la hanche et départ à 0,52 s. Hache à deux lobes réutilisée pour les ricochets dans l’ordre des impacts. Dix tirs sur la mission 94 v0.226 à ×1 et ×2, dans les deux sens, avec pause. Trois ricochets vérifiés au premier tir des quatre scénarios. 42 dossiers valides et 183 contrôles de bibliothèque réussis. [Fiche et capture](design/Visuels_Boutique_Hache_En_Chaine.md#lancer-de-la-hache-et-ricochets). Lot `f0b6867` validé par le porteur le 17 novembre 2026, à intégrer par Claude.

**16 novembre — Fronde elfe, type 25.** Rotation au-dessus de la tête, lâcher à 0,40 s et accompagnement avec la poche vide. Cinq inclinaisons. Dix tirs en mission 94 v0.226, dans les deux sens à ×1 et ×2, avec pause. Validateur sans problème sur 41 dossiers et 182 contrôles de bibliothèque réussis. [Fiche et capture](design/Visuels_Boutique_Fronde.md#rotation-et-lâcher-du-galet). Lot `a683912` validé par le porteur le 16 novembre 2026, à intégrer par Claude.

**16 novembre — Arbalète lourde, type 24.** Visée à genou, recul dans l’épaule et six inclinaisons. Départ du carreau à 0,44 s. Six tirs en mission 94 v0.226, dont un à bout portant, vérifiés à ×1 et ×2 avec pause. Validateur sans problème sur 40 dossiers et 181 contrôles de bibliothèque réussis. [Fiche et capture](design/Visuels_Boutique_Arbalete_Lourde.md#tir-à-genou-et-recul). Lot `aa7462b` validé par le porteur le 16 novembre 2026, à intégrer par Claude.

**16 novembre — Archer double, type 23.** Prise au carquois, relevé de l’arc ivoire et départ de la flèche à 0,60 s. Cinq inclinaisons, appuis fixes. Six tirs en mission 94 v0.223 à ×1 et ×2, dans les deux sens, avec pause. Validateur sans problème sur 39 dossiers, 180 contrôles réussis. [Fiche et capture](design/Visuels_Boutique_Archer_Double.md#prise-au-carquois-et-tir). Lot `226ec17` validé par le porteur le 16 novembre 2026, à intégrer par Claude.

**16 novembre — Veilleur des cendres, type 16.** Lancer bas avec transfert d’appui et trois inclinaisons, longue-vue à la ceinture. Hachette lâchée à 0,36 s depuis la main, rotation sur un trajet rectiligne. Six tirs sur la mission 94 à ×1 et ×2, des deux côtés et avec pause. 38 dossiers valides et 179 contrôles réussis. [Fiche et capture](design/Visuels_Boutique_Guetteurs.md#lancer-du-veilleur-des-cendres). Lot `1779fe3` validé par le porteur le 16 novembre 2026, à intégrer par Claude.

**16 novembre — Mage de la foudre, type 22.** Charge bleu pâle entre les mains, transfert de poids et trois inclinaisons. Décharge depuis la main à 0,32 s avec chaîne vers les cibles touchées. Six tirs à ×1 et ×2 dans les deux sens sur la mission 94, avec pause. 37 dossiers valides et 178 contrôles réussis. [Fiche et capture](design/Visuels_Boutique_Mage_Foudre.md#charge-et-éclair-en-chaîne). Lot `e90fd72` validé par le porteur, à intégrer par Claude.

**16 novembre — Brûleur de cendres, type 21.** Poussée à deux mains et balancement retardé du brasero. Trois inclinaisons et braise partie de la grille à 0,336 s. Vues gauche et droite, ×1 et ×2, pause, brûlure à l’impact et dégâts périodiques vérifiés sur la mission 94. 36 dossiers valides et 177 contrôles de bibliothèque réussis. [Fiche et capture](design/Visuels_Boutique_Bruleur.md#poussée-du-brasero). Lot `9eb30c2` validé par le porteur, à intégrer par Claude.

**16 novembre — Lance-épieu orc, type 20.** Estoc à deux mains, transfert de poids et sept variations d’angle et de distance. Contact visuel à 0,28 s depuis la pointe de la planche. Six coups contrôlés à ×1 et ×2, vers la gauche et la droite, en mission 94 v0.223 avec pause. 35 dossiers valides et 176 contrôles de bibliothèque réussis. [Fiche et vidéo](design/Visuels_Boutique_Lance_Epieu.md#estoc-à-deux-mains). Lot `a151adb` validé par le porteur, à intégrer par Claude.

**16 novembre — Catapulte gobeline, type 19.** Essai à bras pivotant avec garde vers la route la plus proche et tir orienté vers la cible. Les deux vues diagonales du châssis ont été reconstruites en volume après le retour du porteur. Trois vues, 24 poses par tir et lâcher à 0,50 s. Orientation précédente inversée dès la garde dans les six planches. En E4, servant à gauche. L’engin complet et le repère utilisent la même direction au rendu. Le bras dépasse le pivot vers la cible avant le lâcher et la pierre suit la tangente du mouvement. Six tirs sur la mission 94, quatre diagonales à ×1 et deux à ×2, avec deux impacts secondaires par tir et pause contrôlée. Validateur sans problème et 176 contrôles réussis. [Visualisation et repères](design/Visuels_Boutique_Catapulte.md#tir-avec-bras-sur-pivot). Le porteur valide le lot `c71b7b3` après comparaison des quatre diagonales. Intégration à faire par Claude.

**16 novembre — Grenadier gobelin, type 9.** Retour favorable du porteur sur `db3d428`, à intégrer par Claude. Lancer court avec mouvement du buste, suivi du bras et recharge à la ceinture. Lâcher à 0,42 s avec sprite assorti. Copie v0.220, mission 94, six tirs dans les deux sens à ×1 et ×2 avec pause. Validateur sans problème et 175 contrôles de bibliothèque réussis. [Animation et repères](design/Visuels_Gestes_Combat.md#lancer-du-grenadier-gobelin).

**16 novembre — Sentinelle elfe, type 10.** Le porteur approuve le geste de tir et la reprise des appuis et du buste. Intégration du lot `b9aecf9` à faire par Claude. Trois inclinaisons sur 0,92 s, lâcher à 0,52 s, flèche rectiligne. Cinq tirs avec pose contrôlée à temps figé dans les deux sens à ×1 et ×2 sur la mission 94, copie v0.220. Validateur sans problème et 174 contrôles de bibliothèque réussis. [Fiche et capture](design/Visuels_Boutique_Guetteurs.md#tir-de-la-sentinelle-elfe).

**15 novembre — Chaman orc.** Le porteur valide le geste et accueille favorablement le gabarit corrigé (`59be9cd`). Variante de 28 images à intégrer avec la synchronisation du sort. Garde identique pixel pour pixel. Captures à taille native à ×1 et ×2 sur copie v0.208 et à temps figé. Éclair calé sur la poussée du bâton, anneau de malédiction à synchroniser côté rendu. Validateur : 25 dossiers, 0 problème. Bibliothèque : 157 contrôles réussis. [Fiche et boucle](design/Visuels_Chaman_Incantation.md).

**15 novembre — Sapeur gobelin.** Le porteur valide le lancer retravaillé comme référence de qualité pour les autres unités. Contrôlé sur copie v0.208 avec un décalage visuel de 0,12 s. La planche et la synchronisation du projectile doivent être intégrées ensemble par Claude. Validateur : 24 dossiers, 0 problème. Bibliothèque : 156 contrôles réussis. [Fiche et boucle](design/Visuels_Sapeur_Lancer.md).

**15 novembre — Marche des attaquants.** Le porteur juge les appuis resserrés du Capitaine orc « bien mieux ». Les quatre planches du lot `9fe2608` sont retenues pour le prototype. Les 96 poses sont cadrées et les axes des jambes restent distincts. Contrôle sur la mission 62 à ×1 et ×2, y compris à distance figée, dans la copie v0.208. Tests du rendu ennemi (213) et de la bibliothèque (157) au vert. Claude peut brancher le lot avec changement direct de vue aux virages et conservation de la phase. Les poses intermédiaires de virage restent à produire. [Cadrage](design/Visuels_Orientation_Attaquants.md).

**15 novembre — Orientation des défenseurs.** Le porteur demande une garde tournée vers la route la plus proche. Essai local v0.216 sur 24 emplacements (missions 1 et 94, deux factions), priorité à la cible en combat. Présentation défenseurs : 63 contrôles. Branchement à faire par Claude. [Fiche](design/Visuels_Orientation_Defenseurs.md).

**15 novembre — Boutique.** Le porteur fixe le plafond à 20 unités par faction et demande le retrait du Fantassin squelette (46) et du Tirailleur gnome (47). Les travaux artistiques de ces deux unités sont arrêtés. Les dessins et l’essai de frappe restent archivés dans les fiches de design. Le retrait du catalogue et la compatibilité des profils et rapports sont à traiter par Claude.

**15 novembre — Capitaine orc.** Sprite fixe et marche à quatre vues intégrés. Le porteur retient un signal bref pour l’élimination. Pour le Capitaine, flexion et fondu, huit poses en 0,25 s côté sud-est. Comparée à la chute de 0,82 s en mission 94, à ×1 et ×2, avec trois éliminations simultanées, cinq survivants et temps figé. Validateur : 26 dossiers, 0 problème. Bibliothèque : 167 contrôles. Le rendu commun reste à intégrer par Claude. [Fiche](design/Visuels_Garnison.md#signal-bref-délimination).

**Lisibilité plateau, deux camps et neutres.** 46 défenseurs et 19 identités d’attaquants capturés à taille native sur copie v0.202. Mipmaps testées sur les défenseurs et les planches des attaquants, 33 cadrages de boutique à transférer. Claude doit mettre à jour le test et vérifier les textures exportées. Le Capitaine orc partage encore la silhouette du Chef de guerre. [Audit et preuves](design/Visuels_Lisibilite_Plateau.md).

**Chef de guerre vétéran, type 45.** Visuel fixe bien accueilli par le porteur. Portrait, déblocage, recrutement et premier lancer de hache vérifiés sur copie v0.202. 186 contrôles d’illustrations et 49 du lot 4 réussis. Dernière illustration fixe du catalogue de boutique. [Fiche](design/Visuels_Boutique_Chef_Guerre_Veteran.md).

**Gobelin des braises, type 44.** Nom de remplacement proposé après le retour du porteur sur « Gobelin kamikaze ». Visuel fixe validé par le porteur le 14 novembre 2026 (`dda92de`), prêt à intégrer. Copie v0.202 : portrait, déblocage, recrutement et première volatilité vérifiés à ×1 et ×2. 181 contrôles d’illustration et 49 du lot 4 réussis. Geste à animer et effet d’explosion à brancher avec le même événement que pour l’Alchimiste. [Fiche](design/Visuels_Boutique_Gobelin_Kamikaze.md).

**Poseur de mines, type 42.** Visuel fixe validé par le porteur (`471ebcc`). Copie v0.202 : portrait, déblocage, recrutement et premier lancer vérifiés. 176 contrôles d’illustrations et 49 du lot 4 réussis. Sprite et disque prêts pour l’intégration. Lâcher et retour à la caisse à animer. [Fiche](design/Visuels_Boutique_Poseur_Mines.md).

**Baliste de guerre, type 43.** Proposition avec servant squelette bien accueillie. Copie v0.201 : portrait, déblocage, recrutement et premier tir vérifiés. 171 contrôles d’illustrations et 49 du lot 4 réussis. Tir et rechargement à animer. [Fiche](design/Visuels_Boutique_Baliste_Guerre.md).

**Pillard gobelin, type 41.** Visuel fixe bien accueilli. Copie v0.201 : portrait, déblocage, recrutement et premier pillage vérifiés. 166 contrôles d’illustrations et 49 du lot 4 réussis. Lâcher à animer. Le porteur propose de représenter les morts-vivants de la Horde par un squelette jouable. Piste artistique : servant de la Baliste de guerre. [Fiche](design/Visuels_Boutique_Pillard_Gobelin.md).

**Vétéran royal, type 40.** Proposition masculine bien accueillie par le porteur. Copie v0.201 : portrait, déblocage, recrutement et premier tir vérifiés. 161 contrôles d’illustrations et 49 du lot 4 réussis. Sprite à intégrer et geste de tir à animer. [Fiche](design/Visuels_Boutique_Veteran_Royal.md).

**Alchimiste, type 39.** Troisième proposition, gnome aux boucles cuivrées, mieux accueillie par le porteur. Copie v0.200 : portrait, déblocage, recrutement, premier lancer et étoile de volatilité vérifiés. 141 contrôles d’illustrations et 49 du lot 4 réussis. Le rendu de l’explosion à la mort reste à brancher et vérifier. [Fiche](design/Visuels_Boutique_Alchimiste.md).

**Balliste royale, type 38.** Visuel fixe et servant gnome validés. Portrait, déblocage, recrutement et premier tir vérifiés sur copie v0.200. 136 contrôles d’illustrations et 49 du lot 4 réussis. Sprite et carreau à intégrer, départ et rechargement à animer. [Fiche](design/Visuels_Boutique_Balliste_Royale.md).

**Piégeur nain, type 37.** Visuel fixe validé. Portrait, déblocage, recrutement et premier lancer vérifiés sur copie v0.200. 131 contrôles d’illustrations et 49 du lot 4 réussis. Sprite et cartouche à intégrer, lâcher à animer. Le porteur ouvre aussi la recherche d’une nouvelle race pour la Horde. [Fiche](design/Visuels_Boutique_Piegeur_Nain.md).

**Marchand mercenaire, type 36.** Visuel fixe validé le 14 novembre 2026 (`88289fc`), prêt à intégrer. Copie v0.199 : portrait, déblocage, recrutement, premier tir et pièces de pillage au-dessus de la cible vérifiés. 131 contrôles d’illustrations et 49 du lot 4 réussis. Animation du lâcher à produire. [Fiche](design/Visuels_Boutique_Marchand_Mercenaire.md).

**Ancien des tribus, type 35.** Visuel fixe validé. Sur copie v0.199, portrait, déblocage, recrutement, premier tir et repère d’aura au pied du seul allié proche vérifiés. 126 contrôles d’illustrations et 41 contrôles du lot 3 réussis. Sprite, onde et aura à intégrer. Geste à animer, libellé de famille à corriger. [Fiche](design/Visuels_Boutique_Ancien_Tribus.md).

**Totem de guerre, type 34.** Visuel fixe validé. Sur copie v0.199, portrait, déblocage, recrutement et premier marquage vérifiés. 121 contrôles d’illustrations et 41 contrôles du lot 3 réussis. Sprite et repère à intégrer. Libellé de rebonds à corriger. [Fiche](design/Visuels_Boutique_Totem_Guerre.md).

**Chaman des marais, type 33.** Visuel fixe validé. Copie v0.199 : portrait, déblocage, recrutement et repère au sol lors du premier ralentissement vérifiés. 116 contrôles d’illustrations et 41 contrôles du lot 3 réussis. Sprite et repère à intégrer, départ de la volute à animer. Le porteur a rappelé que l’Alliance comprend des gnomes, désormais inscrits dans la file visuelle. [Fiche](design/Visuels_Boutique_Chaman_Marais.md).

**Prêtre guerrier, type 32.** Visuel fixe validé. Copie v0.199 : portrait, déblocage, recrutement, premier tir et repère d’aura au pied du seul Archer proche vérifiés. 111 contrôles d’illustrations et 41 contrôles du lot 3 réussis. Sprite et repère à intégrer, libellé de combat à corriger et geste de tir à animer. [Fiche](design/Visuels_Boutique_Pretre_Guerrier.md).

**Éclaireur-observateur, type 31.** Visuel fixe validé. Portrait, déblocage, recrutement et affichage de la première marque vérifiés sur copie v0.199. 106 contrôles d’illustrations réussis. Sprite et repère à intégrer, pose de repos et transition à produire. [Fiche](design/Visuels_Boutique_Observateur.md).

**Mage de givre, type 30.** Visuel fixe bien accueilli par le porteur. Comparatif à E2, portrait, déblocage, recrutement et premier tir avec éclat cyan vérifiés sur copie v0.198. 121 contrôles d’illustrations réussis. Intégration et animation du lâcher à suivre. [Fiche](design/Visuels_Boutique_Mage_Givre.md).

**Sarbacane gobeline, type 29.** Visuel fixe validé par le porteur le 14 novembre 2026 (`0230eef`), prêt à intégrer. Comparatif à E2, portrait, déblocage, recrutement et premier tir avec un dard d’essai vérifiés sur copie v0.198. 116 contrôles d’illustrations réussis. [Fiche](design/Visuels_Boutique_Sarbacane.md).

**Lanceur de masse orc, type 28.** Visuel fixe validé. Portrait, déblocage, recrutement et premier tir vérifiés sur copie v0.198. 111 contrôles d’illustrations réussis. Sprite à intégrer. Projectile et geste de lâcher à réaliser. [Fiche](design/Visuels_Boutique_Lanceur_Masse.md).

**Lanceur double troll, type 27.** Visuel fixe validé. Comparatif à E2 et contrôle du portrait, du déblocage, du recrutement et du premier tir sur copie v0.198. 106 contrôles d’illustrations réussis. Sprite à intégrer. Alternance des bras et raccords de lâcher à animer. [Fiche](design/Visuels_Boutique_Lanceur_Double.md).

**Hache en chaîne, type 26.** Visuel fixe bien accueilli par le porteur. Portrait, déblocage, recrutement et premier tir vérifiés sur copie v0.198, 101 contrôles d’illustrations réussis. Sprite à intégrer. Lâcher, projectile à deux lobes et représentation des rebonds à produire. [Fiche](design/Visuels_Boutique_Hache_En_Chaine.md).

**Fronde elfe, type 25.** Proposition illustrée et comparée à l’Archer elfe et à l’Archer double sur le plateau. Copie v0.197 : portrait, déblocage, recrutement et premier tir vérifiés, 100 contrôles d’illustrations réussis. Visuel fixe validé par le porteur le 14 novembre 2026 et prêt à intégrer (`37a409a`). Le raccord entre la poche et le galet reste à animer. [Fiche](design/Visuels_Boutique_Fronde.md).

**Effets de boutique.** Six repères transparents pour les cinq effets et l’explosion de volatilité. Lisibilité comparée sur une maquette à taille réelle avec trois statuts simultanés. Branchement et contrôle en combat à faire. [Fiche](design/Visuels_Effets_Boutique.md).

**Piquier, premier essai animé.** Extension à deux mains puis retour à la garde. Testé sur copie v0.197 depuis E1 et E2 à ×1 et ×2, avec arrêt simulé. Validateur à zéro problème sur 25 dossiers et 157 contrôles de bibliothèque réussis. La pointe suit le côté de la cible avec un angle fixe. Étude en attente d'avis du porteur. [Essai](design/Visuels_Boutique_Piquier.md#premier-essai-animé).

**Catapulte, deuxième essai animé.** Retour progressif de la cuillère, 20 images sur 0,8 s. Essai sur copie v0.197 au Gué, E1 vers la gauche et E2 vers la droite à ×1 et ×2. Arrêt de simulation vérifié sur les quatre captures. Zéro problème sur 24 dossiers et 156 contrôles de bibliothèque réussis. Animation conservée dans les études, en attente de validation du porteur. [Essai](design/Visuels_Boutique_Catapulte.md#deuxième-essai--retour-de-la-cuillère).

**Arbalète lourde, type 24.** Visuel approuvé par le porteur (`a19a744`). Portrait, recrutement et premier tir vérifiés sur copie v0.197, avec 95 contrôles réussis lors de la livraison du sprite. Intégration à suivre. [Fiche](design/Visuels_Boutique_Arbalete_Lourde.md).

**Revue des gestes d’attaque.** Après le retour du porteur, revue des types 0 à 24 face au catalogue, au modèle et au rendu v0.197. Le document précise les appuis, prises, lâchers et effets pour chacun. Deux poses d’étude ont été dessinées pour le Piquier et la Catapulte et comparées à l’échelle du plateau. Les deux unités ont depuis fait l'objet d'essais animés en jeu. [Revue et comparatif](design/Visuels_Gestes_Combat.md).

**Archer double, type 23.** Apparence bien accueillie par le porteur. Variante d’attente avec arc ivoire abaissé et main au carquois présentée en comparaison sur le plateau. Copie v0.197 : portrait, déblocage, recrutement et premier tir vérifiés, 90 contrôles d’illustrations réussis. [Fiche](design/Visuels_Boutique_Archer_Double.md).

**Mage de la foudre, type 22.** Visuel approuvé par le porteur. Portrait, recrutement et premier tir vérifiés sur copie v0.197, 85 contrôles d’illustrations réussis. Sprite et rendu de l’éclair en chaîne à brancher. [Fiche et comparatif](design/Visuels_Boutique_Mage_Foudre.md).

**Brûleur de cendres, type 21.** Apparence au brasero approuvée par le porteur. Portrait, déblocage, recrutement et premier tir vérifiés sur copie v0.197, avec 80 contrôles d’illustrations réussis. La fiche décrit une proposition d’animation qui relie appuis, poids du brasero et départ de la braise. Sprite et rendu du tir à intégrer. [Fiche](design/Visuels_Boutique_Bruleur.md).

**Lance-épieu orc, type 20.** Visuel validé par le porteur. Comparaison avec le piquier et le javelinier au même emplacement. Portrait, recrutement et première attaque vérifiés sur copie v0.197, avec 75 contrôles d’illustrations réussis. Sprite et rendu du coup d’épieu à brancher. [Fiche](design/Visuels_Boutique_Lance_Epieu.md).

**Catapulte gobeline, type 19.** Visuel validé par le porteur le 14 novembre 2026 (`9b62adf`). Portrait, déblocage, recrutement et premier tir vérifiés sur copie v0.197, 70 contrôles d’illustrations réussis. Sprite et projectile de pierre à intégrer. [Fiche](design/Visuels_Boutique_Catapulte.md).

**Lance-éclats gobelin, type 18.** Visuel fixe validé le 14 novembre. Lancer du cristal validé par le porteur après correction de la trajectoire. Lot `ad201ec` à intégrer par Claude. Cinq angles sur 0,20 s, lâcher à 0,1125 s avec projectile assorti. Trajet rectiligne et orientation fixe du cristal après le retour du porteur sur le tir rapproché à droite. Contrôle en combat dans les deux sens à ×1 et ×2, avec pause. Validateur sans problème et 174 contrôles de régression réussis. [Fiche et capture](design/Visuels_Boutique_Lance_Eclats.md#lancer-du-cristal).

**16 novembre — Pyromancien humain, type 15.** Le porteur valide le geste avec une rotation du buste réduite d’environ 16° à 5°. Lot `788c066` prêt à intégrer. Trois inclinaisons, 20 poses sur 0,64 s et projectile à 0,288 s, avec les mêmes centres de départ. Mission 94, copie v0.219, tirs à ×1 et ×2 et à temps figé. Validateur : 32 dossiers, 0 problème. Bibliothèque : 173 contrôles. [Fiche et captures](design/Visuels_Boutique_Pyromancien.md#incantation-et-départ-de-la-flamme).

**Piquier humain, type 14.** Estoc à deux mains validé par le porteur le 15 novembre. Lot `9a7d3d8` prêt à intégrer. 20 poses sur 0,64 s par angle, contact à 0,256 s. Vérifié dans les deux sens sur la mission 94 à ×1, ×2 et à temps figé. Validateur : 31 dossiers, 0 problème. Bibliothèque : 172 contrôles. [Fiche et captures](design/Visuels_Boutique_Piquier.md#estoc-avec-prise-à-deux-mains).

**Bombardier nain, type 13.** Le porteur donne un retour favorable au recul et à la remise en batterie. Lot `4ef598e` retenu pour intégration. 20 poses sur 0,64 s, départ du boulet à 0,160 s. Mission 94, tirs réels dans les deux sens à ×1 et ×2 et à temps figé. Validateur : 30 dossiers, 0 problème. Bibliothèque : 171 contrôles. [Fiche et captures](design/Visuels_Boutique_Bombardier.md#tir-recul-et-remise-en-batterie).

**Arquebusière naine, type 12.** Visuel fixe intégré. Retour favorable du porteur sur le recul et le retour en joue, 12 poses sur 0,18 s et planche de repos. Le bout du canon est calé à 0,045 s. Captures au Gué en E1 et E2, à ×1 et ×2, y compris à temps figé. Validateur : 27 dossiers, 0 problème. Bibliothèque : 168 contrôles. [Fiche et aperçus](design/Visuels_Boutique_Arquebusiere.md#tir-et-retour-en-joue).

**Veilleur des cendres, type 16.** Le porteur a validé le portrait au guet et la pose de plateau accroupie (`8f328e0`, 14 novembre 2026). Copie v0.197 : rendu en boutique contrôlé, 40 contrôles d’illustrations réussis et six passages jusqu’au premier tir. Les deux poses sont prêtes à brancher. [Comparatif](design/essais/boutique_guetteurs/Troll_haches_javelinier_veilleur.jpg).

**Lanceur de javeline troll, type 17.** Le porteur juge le lancer retravaillé « bien mieux ». Le lot `7e715d8` est retenu pour intégration, avec transfert de poids, talon arrière qui se lève et accompagnement après le lâcher. Trois inclinaisons, 20 poses sur 0,64 s, projectile à 0,288 s. Vérification à ×1, ×2 et à temps figé dans les deux sens sur la mission 94. Validateur : 29 dossiers, 0 problème. Bibliothèque : 170 contrôles. [Fiche](design/Visuels_Boutique_Guetteurs.md#lancer-du-javelinier-troll).

**Sentinelle et javelinier.** Le porteur a validé la sentinelle (`3e15175`) et le javelinier redessiné (`53ef317`) le 14 novembre. Portrait au guet et sprite de garde de la sentinelle, ainsi que visuel du javelinier avec javeline basse, pan ocre et peau mauve, prêts à brancher. Copie d’essai v0.197 : 40 contrôles d’illustrations réussis et six passages jusqu’au premier tir, dont les deux unités de base de référence. [Comparatif des trolls](design/essais/boutique_guetteurs/Troll_haches_javelinier_veilleur.jpg).

**Tireur d’élite elfe, type 11.** Le porteur valide le geste et la visée inclinée du lot `a2cdab9`, avec sept angles, un départ dans l’axe de la flèche et une garde commune. Les essais en jeu couvrent +16° à droite et −8° à gauche, à ×1, ×2 et à temps figé sur la mission 94. Le branchement de la visée est à faire par Claude. Validateur : 28 dossiers, 0 problème. Bibliothèque : 169 contrôles. Présentation : 63 contrôles. [Fiche](design/Visuels_Boutique_Guetteurs.md#tir-du-tireur-délite-elfe).

**Nécropole 191–200 et Revenant.** Cinq placements par carte, trois planches de marche en combat et portrait livré. 26 passages en vague 4 dans les deux factions. Le validateur couvre 23 dossiers sans problème. Sept suites ciblées passent (31 528 contrôles Godot et 17 tests Python). Le portrait et la relève sont à brancher par Claude Code. La planche de relève a un aperçu isolé. [Fiche](design/Visuels_Necropole.md#chapitre-20--missions-191-à-200).

**Nécropole et terres maudites, missions 181–190.** Six pièces, quatre variantes miroir et brume périphérique. Cinq pièces par carte et 26 passages en combat dans les deux factions. Le validateur couvre 22 dossiers sans problème. Les trois suites ciblées passent (24 222 contrôles Godot et 17 tests Python). Prêt pour intégration et avis visuel. Suite : missions 191–200 et Revenant. [Fiche](design/Visuels_Necropole.md).

**Côtes et récifs 171–180 et Brume marine.** Cinq pièces par carte et deux planches `effect.seamist` sur le branchement `6b3d706`. 26 passages dans les deux factions, quatre états par passage. Le validateur couvre 22 dossiers sans problème. Six suites ciblées passent (30 569 contrôles Godot et 17 tests Python). Prêt pour intégration et avis visuel. Suite : nécropole et terres maudites. [Fiche](design/Visuels_Cotes_Recifs.md#chapitre-18--missions-171-à-180).

**Côtes et récifs, missions 161–170.** Six pièces et quatre variantes, cinq placements par carte et calque de falaises et d’écume. 26 passages en combat dans les deux factions. Le validateur couvre 21 dossiers sans problème. Les quatre suites ciblées passent (30 356 contrôles Godot et 17 tests Python). Prêt pour intégration et avis visuel. Suite : missions 171–180 et Brume marine. [Fiche](design/Visuels_Cotes_Recifs.md).

**Îles flottantes 151–160 et Aigle des cimes.** Cinq pièces par carte et trois planches de vol. Vague 3 vérifiée dans les deux factions (26 passages, 24 poses et trois diagonales), validateur sans problème et six suites ciblées au vert. Portrait statique livré, association dans le catalogue visuel à faire par Claude Code. Suite de la file : côtes et récifs. [Aperçu](design/Visuels_Iles_Flottantes.md#chapitre-16--missions-151-à-160).

**Îles flottantes, missions 141–150.** Palette bleu ardoise, calque nuages et falaises, cinq pièces par carte. 26 passages en combat dans les deux factions, dont 144, 148 et 150 à ×1 et ×2. Validateur à zéro problème et quatre suites ciblées au vert (29 238 contrôles Godot et 17 tests Python). Prêt pour intégration et avis visuel. Suite : habillage du chapitre 16 et Aigle des cimes. [Fiche](design/Visuels_Iles_Flottantes.md).

**Mines 131–140 et éboulement.** Cinq pièces par carte et deux planches `effect.rockfall` pour l’avertissement et le blocage. Contrôle de combat dans les deux factions, 26 passages pour le premier cycle et 12 contrôles du second sur 131, 134 et 140. Validateur à zéro problème, six suites ciblées au vert (29 196 contrôles Godot, 17 tests Python). Prêt pour intégration et avis visuel. [Fiche](design/Visuels_Biome_Mines.md#chapitre-14--missions-131-à-140).

**Marche de Gueule-de-Vase.** Trois planches de 24 poses synchronisées avec la distance. Contrôle sur les sources de la v0.189 aux Eaux Mortes (vague 2), trois diagonales à ×1 et ×2 dans les deux factions, pause à ×1 et régénération dans l’eau. Validateur sans problème et cinq suites ciblées au vert. En attente de retour visuel. [Aperçu](design/Visuel_Gueule_de_Vase.md#marche-de-gueule-de-vase).

**Marche des deux boss et du capitaine humain.** Trois planches de 24 poses par unité. Appuis et armes contrôlés aux Coulées Figées (vague 10, quatre diagonales) et à La Brèche (vague 5, trois diagonales), à ×1 et ×2, avec pause de contrôle. Validateur à zéro problème et quatre suites ciblées au vert. En attente du retour visuel. [Boss](design/Visuels_Marche_Boss.md) · [Capitaine](design/Visuels_Garnison.md#marche-du-capitaine-humain).

**Marche du garde noir.** Trois planches de 24 poses sur `enemy.horde.guard`. Épée et bouclier gardent leur silhouette, le pan de cape accompagne le pas. Quatre diagonales à ×1 et ×2 et pause vérifiées aux Coulées Figées, vague 7. Validateur et trois suites au vert (1 620 contrôles Godot, 17 tests Python). En attente d’un retour visuel. [Aperçu](design/Visuel_Garde_Noir.md).

**Marche du garde royal.** Trois planches de 24 poses sur `enemy.alliance.guard`. Épée et bouclier gardent leur forme, le cimier suit le pas. Quatre diagonales à ×1 et ×2 et pause vérifiées aux Coulées Figées, vague 7. Validateur à zéro problème, trois suites ciblées au vert (1 619 contrôles Godot, 17 tests Python). En attente du retour visuel du porteur. [Aperçu](design/Visuel_Garde_Royal.md).

**Souterrains et mines, missions 121–130.** Palette ardoise bleutée, calque de strates et cinq pièces par carte dans `decor.json`. 26 passages en combat avec les deux factions, dont les missions 124, 127 et 130 à ×1 et ×2. Les routes, les emplacements et les anneaux de portée restent lisibles. Les bassins du Lac Noir sont décoratifs. Trois suites ciblées au vert (22 632 contrôles Godot, 17 tests Python). [Fiche et captures](design/Visuels_Biome_Mines.md).

**Marche du colosse troll.** Trois planches de 24 poses sur `enemy.horde.colossus`. Pas plus amples, épaules et masse solidaires, transfert de poids à l’appui. Quatre diagonales à ×1 et ×2 et pause vérifiées aux Coulées Figées (vague 6). Validateur et trois suites ciblées au vert (1 618 contrôles Godot, 17 tests Python). En attente du retour visuel du porteur. [Aperçu](design/Visuel_Colosse_Troll.md).

**Marche du brise-remparts nain.** Trois planches de 24 poses sur `enemy.alliance.siegebreaker`, avec pas plus courts et balancement de la masse. Quatre diagonales, vitesses ×1 et ×2 et pause de contrôle vérifiées sur Les Coulées Figées, vague 6. Validateur à zéro problème et trois suites ciblées au vert (1 617 contrôles Godot, 17 tests Python). Attente du retour visuel du porteur. [Aperçu](design/Visuel_Brise_Remparts.md).

**Course de l’éclaireur elfe.** Trois planches de 20 poses sur `enemy.alliance.scout`, contrôlées sur les quatre diagonales à ×1 et ×2. La pause de contrôle fige le sprite. Validateur à zéro problème et sept suites ciblées au vert pour le lot elfe et tempête (23 580 contrôles Godot, 17 tests Python). Le porteur a donné un avis favorable à l’aperçu du gobelin et demande de poursuivre. [Aperçu de l’elfe](design/Visuel_Eclaireur_Elfe.md).

**Tempête de sable, contrôle v0.182.** L’effet de la version publiée a été vérifié sur l’export Windows (111 et 120) et sur les sources (40 passages, missions 111–120, deux factions et deux vitesses). Traînées plus lumineuses et voile renforcé proposés dans deux PNG au même format. Les 40 passages ont été rejoués avec le nouveau contraste. Les cendres intégrées ont été contrôlées sur les six emplacements, à ×1 et ×2 dans les deux factions. [Comparatif](design/Visuels_Biome_Desert.md#contraste-de-la-rafale-sur-la-v0182).

**Course de l’éclaireur gobelin.** Le porteur trouve l’aperçu convaincant et souhaite poursuivre. Le test négatif de Claude Code utilise désormais `enemy.horde.inconnu` (`47eefa5`). Les trois planches sont installées dans les ressources d’exécution et intégrées sur `main` (`332c7f1`). [Fiche et captures](design/Visuel_Eclaireur_Gobelin.md).

**Marche du fantassin humain.** Trois planches de 20 poses vérifiées à ×1 et ×2 sur les quatre diagonales. Le porteur trouve le résultat « une bonne base » et le juge encore perfectible. Le lot `9999fa0` attend son feu vert avant intégration. [Fiche et capture](design/Visuel_Fantassin_Marche.md).

**Éruptions, désactivation.** Les coins de l’avertissement sont renforcés. La planche `effect.eruption/disabled` ajoute des cendres autour des bottes et une dissipation sur la fin des cinq secondes. Contrôle sur les six emplacements, dans les deux factions à ×1 et ×2. Le validateur et les trois suites ciblées passent (4 173 contrôles Godot, 17 tests Python). La désactivation est branchée dans la v0.182. [Aperçu et réglages](design/Avertissement_Eruptions.md#désactivation-par-les-cendres).

**Désert et ruines, missions 101–120.** Les vingt cartes ont cinq pièces chacune. Citerne, sphinx, sarcophage et pyramide donnent des repères aux missions 115, 116, 118 et 120. L’effet `effect.sandstorm` affiche un avertissement progressif puis une rafale animée. La miniature de campagne utilise la palette du désert depuis la v0.181. Depuis la v0.182, la rafale suit le temps de combat. Contrôle en combat sur 26 passages (deux factions, vitesses ×1 et ×2), validateur à zéro problème, cinq suites au vert (21 353 contrôles Godot et 17 tests Python). [Fiche et captures](design/Visuels_Biome_Desert.md).

**Prise de hache du troll.** La hache d’origine reste dans la main jusqu’à l’extension du bras, tranchant vers l’avant. La main s’ouvre à la huitième image. Validateur sans problème, deux suites ciblées au vert (199 contrôles Godot, 17 tests Python). Rendu contrôlé sur quatre tirs au Gué, dans les deux sens à ×1 et ×2. Attendre l’avis du porteur avant intégration. [Comparatif](design/Visuel_Troll_Lancer.md#prise-de-la-hache-pendant-le-geste).

**Raccords du lancer du troll.** Après le retour sur le clipping, ajout de deux poses intermédiaires, pour la rotation du torse et la remontée de la hache. Déformation des raccords bornée, marge minimale de 16 px autour du sprite. Quatre tirs avec rebond vérifiés dans les deux sens et aux deux vitesses, validateur et quatre suites ciblées au vert. Intégration en attente du retour du porteur. [Comparatif](design/Visuel_Troll_Lancer.md#raccords-du-bras-et-de-la-hache).

**Lancer du troll retravaillé.** Le porteur trouve le premier essai raide. Nouvelle planche à 24 images sur 0,80 s sur les sources de la v0.179. Transfert de poids, rotation du torse et reprise basse de la hache. Quatre tirs avec rebond vérifiés dans les deux sens à ×1 et ×2. Validateur et quatre suites ciblées au vert (511 contrôles Godot, 17 tests Python). Attendre son avis avant intégration. Les cartes du chapitre 11 sont désormais disponibles pour le prochain lot de décor. [Comparatif](design/Visuel_Troll_Lancer.md#lancer-retravaillé).

**Lancer de hache du troll.** Planche `defender.horde.axe/attack.png` à douze images sur 0,48 s. Quatre tirs avec rebond contrôlés dans les deux sens et aux deux vitesses. Validateur et quatre suites ciblées au vert (511 contrôles Godot, 17 tests Python). Mage, arbalétrier et filtrage du capitaine humain sont fusionnés dans `main`. Le biome désert et ruines est annoncé, en attente des cartes pour l’habillage. [Aperçu du troll](design/Visuel_Troll_Lancer.md).

**Lancement du sort du mage.** Planche `defender.alliance.mage/attack.png` à 12 images sur 0,40 s. Tirs gauche et droite contrôlés au Gué à ×1 et ×2. Le validateur et cinq suites ciblées passent (12 038 contrôles Godot, 17 tests Python). Le porteur a donné un retour favorable sur l’aperçu de l’arbalétrier. Les dix calques d’eau et le contrôle de compatibilité géométrique sont fusionnés dans `main`. [Aperçu du mage](design/Visuel_Mage_Incantation.md).

**Tir et réarmement de l’arbalétrier nain.** Planche `defender.alliance.crossbow/attack.png` à 18 images sur 0,72 s. Départ du carreau, recul et prise de corde vérifiés au Gué dans les deux sens à ×1 et ×2. Trois cycles enchaînés à ×2 avec le bonus de cadence. Validateur et quatre suites ciblées au vert (509 contrôles Godot, 17 tests Python). [Aperçu en jeu](design/essais/arbaletrier_tir/README.md#tir-par-planche-sur-les-sources-de-la-v0178).

**Calques d’eau des marais.** Sur les sources de la v0.178, transitions de la 51 et croisement de la 58 vérifiés en combat dans les deux factions. Le surlignage passe déjà devant l’eau. Les huit autres cartes (52–57, 59–60) sont ajoutées à `marsh.overlays` et contrôlées en vague 2. Les dix géométries concordent. Le validateur et les deux suites ciblées passent (16 130 contrôles Godot, 17 tests Python). [Captures](design/Visuels_Troncons_Inondes.md#contrôle-en-combat-et-extension-sur-la-v0178).

**Rendu du capitaine humain.** Mipmaps activés pour son sprite fixe afin d’adoucir les contours en combat. Douze comparaisons en vague 5 sur 91, 94, 98 et 100 côté Horde. Les tests ciblés des visuels ennemis et de la Garnison passent (4 741 contrôles Godot, 17 tests Python), validateur d’animations sans problème. [Comparatif](design/Visuels_Garnison.md#lisibilité-du-capitaine-humain-sur-le-plateau).

**Remous de Gueule-de-Vase.** Nouvelle planche à contour sombre et écume claire pour améliorer la lecture sur la chaussée inondée. Quarante captures comparatives dans les deux factions, à ×1 et ×2, sur la vague 2 de la mission 51. Les quatre paires au sec sont identiques autour de la créature. Le jeu charge la nouvelle planche. Le validateur et deux suites ciblées passent, avec 4 768 contrôles Godot et 17 tests Python. [Comparatif](design/Visuel_Gueule_de_Vase.md#contraste-des-remous-en-combat).

**Variantes des terres volcaniques.** Basalte éclaté et ruine d’angle dans `assets/decor/volcan/`, 120 placements recomposés sur 61–80. Quarante captures en combat dans les deux factions, douze captures à ×2 pour l’alerte sur les six cases de la mission 71. Le validateur et quatre suites ciblées passent, avec 18 586 contrôles Godot et 17 tests Python. [Variantes et captures](design/Visuels_Biome_Volcanique.md#variantes-et-placements-des-missions-61-à-80).

**Extension du décor des citadelles.** Les missions 83–86 et 88–100 ont maintenant leurs pièces. Contrôle des 17 cartes en combat dans les deux factions. Régression ciblée décor et Garnison au vert, 15 779 contrôles Godot et 17 tests Python, validateur d’animations sans problème. Les 81 et 87 conservent leurs placements. Le Pont-levis a rejoint les autres cartes décorées en v0.178. [Captures et proposition du Pont-levis](design/Visuels_Citadelles.md#extension-aux-chapitres-9-et-10).

**Contrôle des visuels intégrés à la v0.176.** Travail dans `C:/Projet/For the Fortress! - Codex` sur `art/codex`, synchronisée avec `main` au commit `bf8c654` pour l’essai. Les captures, la fiche et le retour à Claude sont livrés sur `art/codex`. Le validateur et les quatre tests ciblés passent. Le détail des essais et leurs limites figurent dans la [fiche de contrôle](design/Visuels_Controle_v0176.md).

- **Gueule-de-Vase et Éruptions.** Régénération et remous observés en vague 2 sur la 51 dans les deux factions. Contraste du remous renforcé dans le lot ci-dessus. La 61 sert de témoin sans affixe. Sur la 71, alerte et désactivation durent 3 s et 5 s à ×1, puis 1,5 s et 2,5 s à ×2. Les fissures restent partiellement sous les bottes. [Fiche de Gueule-de-Vase](design/Visuel_Gueule_de_Vase.md) · [Fiche de l’avertissement](design/Avertissement_Eruptions.md).
- **Citadelles et Garnison.** Trois entrées lisibles sur la 87 avec les deux décors adverses. Capitaine humain visible en vague 5 sur les missions 91–100 côté Horde. Ses contours à petite échelle ont été retravaillés par filtrage dans le lot ci-dessus. L’illustration du capitaine orc attend l’avis du porteur avant la production des animations. [Citadelles](design/Visuels_Citadelles.md) · [Garnison](design/Visuels_Garnison.md).
- **Pilote et appuis orcs.** L’archer et les planches de marche du guerrier orc sont intégrés. Les quatre diagonales avaient été contrôlées sur la 62 à ×1 et ×2, avec pause. Le point de départ des projectiles (`muzzle`) reste à brancher si le décalage gêne. [Pilote](design/Pilote_animations.md) · [Appuis du guerrier orc](design/Appuis_Guerrier_Orc.md).
- **Lots artistiques à venir.** Le porteur a donné un retour favorable sur les captures des variantes volcaniques. Le Pont-levis et les variantes volcaniques sont intégrés à la v0.178. Garder les anciens sprites jusqu’à leur archivage avec mise à jour des références.
- **Loup et sanglier.** La marche du loup par maillage reste celle approuvée. Les études du sanglier sont dans `design/essais/sanglier_peau_continue/` et `design/essais/sanglier_virages/`. Le choix planches ou maillage reste à faire avec le porteur.

