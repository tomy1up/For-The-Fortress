# Consignes communes aux agents — For the Fortress!

Source unique des consignes de développement : Codex lit ce fichier directement, Claude Code via `CLAUDE.md`. Une règle durable s'ajoute ici, avec l'accord du porteur. Les procédures de Claude Code sont dans `.claude/skills/` : `publier-version`, `integrer-codex`, `verify`.

## Le projet

Tower defense 2D isométrique sous Godot, deux factions (Alliance des Royaumes, Horde des Cendres), campagne de missions de dix vagues. « For the Fortress! » est un nom de travail.

- `For_the_Fortress_GDD.md` : référence pour retrouver une décision (sections 48 et 49) et l'historique des versions (66). Près de 500 Ko : y chercher, ne pas le lire en entier. Le `.docx` en est dérivé.
- `design/` : décisions et fiches de lot. Points d'entrée : `Cadrage_campagne_2026-10-29.md` (règles CAMP-xxx), `Biomes_cumul_2026-10-31.md` (biomes, chapitres).
- `design/essais/` : notes de version, captures, ateliers artistiques. `design/archives/` : anciennes passations.
- `TODO_VISUELS.md` : file des visuels. `TODO_ANIMATIONS_UNITES.md` et `PILOTE_CODEX.md` : mission animations, unités et effets.

## Travailler avec le porteur

- Lui écrire en français.
- Il décide de la direction : périmètre, expérience visible, règles de jeu, équilibrage, priorités. Les choix techniques reviennent à l'agent, qui les explique brièvement.
- Une valeur ou un habillage non validé s'écrit « réglage/habillage de prototype à confirmer ». Une décision validée est datée et attribuée au porteur dans `design/`. Il s'appuie sur ces documents pour décider : une hypothèse présentée comme acquise le trompe.
- Rapporter les contrôles réellement lancés et les nombres obtenus ; dire ce qui n'a pas été vérifié.
- Préserver la progression persistante (PO, XP, talents, missions réussies) et l'isolation des factions : chaque faction a son parcours, ses gains et ses talents.
- Il utilise le même PC pendant le travail, et chaque fenêtre lui prend le clavier et la souris. Lancer le jeu et les captures sur le bureau caché : `python prototype/tests/hidden_desktop.py <commande>`. `visual_regression.py` le fait seul ; `verify_windows_export.py` avec `--background`. Un script qui lance Godot passe `creationflags=CREATE_NO_WINDOW`. Une fenêtre visible demande son accord.

## Lisibilité dans tout le jeu

Décision du porteur, 1er décembre 2026. Pour chaque écran et chaque phase de jeu, privilégier les repères visuels que le joueur peut comprendre d’un coup d’œil. Placer l’information sur l’unité, l’objet ou l’action concernée quand c’est possible. Réserver le texte aux informations que le visuel seul ne transmet pas clairement, comme un compte à rebours, une consigne ou la description d’une règle. Éviter les doublons entre texte et image. Vérifier la lisibilité à taille de jeu et en situation, notamment quand plusieurs informations se présentent en même temps.

Décision du porteur, 5 décembre 2026. Afficher tous les nombres de points de vie en entiers, à l’entier le plus proche. Une entité vivante dont les PV sont positifs affiche au minimum 1 PV. Le calcul du combat, les jauges et les données de rejeu conservent leur précision.

## Profondeur du plateau

Décision du porteur, 1er décembre 2026. Sur tout le plateau, les éléments qui occupent l’espace du monde respectent la perspective isométrique. Dessiner d’abord les éléments les plus éloignés, en utilisant la coordonnée verticale de l’appui projeté au sol. Appliquer le même ordre aux unités, à la forteresse, aux pièces de décor et aux effets ancrés au sol. Le point d’appui au sol fixe la profondeur pendant les sauts, les vols et les animations. Une unité au premier plan masque la partie qu’elle recouvre d’un élément plus éloigné.

Les calques à plat sur le sol et les éléments de l’interface écran gardent leur couche propre. Les éléments qui suivent une unité, comme les effets attachés à son corps, suivent sa profondeur. Vérifier tout nouveau visuel du plateau à taille de jeu avec un recouvrement, dans les deux sens de profondeur. [Contrôle et points d’intégration](design/Visuels_Profondeur_Plateau.md). Dès la conception de toute carte, y compris les variantes, vérifier la perspective de tous les volumes et l’identité propre du lieu et de chaque entrée. Écarter les passages répétés. Pour chaque carte et chaque entrée, appliquer la [revue visuelle obligatoire](design/Format_decor.md#revue-visuelle-obligatoire-de-chaque-carte) avec le Colosse et le Golem, y compris le contrôle au pixel près des éléments qui occultent les unités pendant leur apparition.

## Outils et commandes

- Moteur : Godot 4.7.2 stable, `C:/Projet/.tools/Godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe`. `C:/Projet/.tools/` contient aussi des scripts ponctuels, hors dépôt.
- Scripts `.ps1` : `powershell.exe -NoProfile -ExecutionPolicy Bypass -File …`, car la stratégie de la machine les bloque par défaut.
- GitHub : dépôt privé `tomy1up/For-The-Fortress`, `gh` authentifié. Les Actions ont un quota limité : les tests tournent en local.

```
python prototype/tests/quick_check.py                                     # quelques secondes : listes d'export, version, contrats du GDD, scripts modifiés
python prototype/tests/run_regression.py --test test_marsh_campaign.gd    # suite ciblée, répétable
python prototype/tests/run_regression.py                                  # tout, environ 10 minutes
python prototype/tests/visual_regression.py                               # captures comparées aux références (design/Regression_visuelle.md)
```

- Une suite réussie imprime `TESTS checks=N failures=0`, la régression `REGRESSION ok=True`. Chaque suite est coupée après 120 images : un test qui attend plus finit sans résumé.
- Tout nouveau script ou asset d'exécution se déclare dans trois listes : `prototype/export_presets.cfg`, `prototype/Exporter_Windows.ps1`, `prototype/tests/export_sources.py`. Un oubli passe les tests, mais le jeu exporté ne démarre pas ; `quick_check.py` le détecte.

## Versions

Une version est un lot cohérent, testé, exporté et publié, numéroté `0.XXX`. Claude Code est seul à construire, taguer et publier, en suivant `.claude/skills/publier-version/SKILL.md`. À chaque version, il met à jour le GDD et son docx (décision du porteur, 12 novembre 2026). Pousser `main` et publier demandent l'accord du porteur.

## Répartition des rôles

Décisions du porteur des 9, 15 et 16 novembre 2026 ; animations des unités, 21 et 22 décembre 2026.

- **Codex** : toute la production artistique. Sprites, icônes, décors, palettes, habillage des cartes, direction graphique des écrans. Pour les animations des unités, il fournit les quatre peintures de jeu (une par direction, sans miroir), leurs cartes des pièces, les vues de construction (face, profil, dos, arme) et juge le rendu.
- **Claude Code** : le code (règles, campagne, missions, interface, tests, export, publication), les animations des unités en 3D (modèle, squelette, animations, rendu, intégration), les effets dessinés par le jeu (projectiles, impacts, anneaux, particules, traînées, avertissements, synchronisations) et le contrôle visuel des captures, dont il signale les défauts à Codex.
- **Son** : Claude Code, par banques libres de droits (CC0 de préférence, aucune dépense), sources et licences dans `design/Credits_audio.md`. En attente de longue durée depuis le 24 novembre 2026 : ne pas le proposer.
- Un visuel manquant s'ajoute à `TODO_VISUELS.md` avec son contexte ; un emplacement neutre ou un visuel existant permet au code d'avancer.

**Animation des unités — décisions du porteur des 21 et 22 décembre 2026**, qui remplacent la règle du 18 décembre (dessin image par image, sans marionnette articulée). Les peintures de Codex sont découpées en pièces et portées par un squelette 3D ; les jambes sont faites en volume. La marche du Guerrier orc est l'étalon.

- **[Guide d'animation des unités](design/Guide_animation_unites.md)** : à lire en entier avant toute animation d'unité, par Claude Code comme par Codex. Il contient la commande à passer à Codex, les étapes, les contrôles et le registre des problèmes connus.
- Tout problème nouveau, sa cause et son remède s'ajoutent à ce guide, et nulle part ailleurs, avant de passer à l'unité suivante.
- **Cohérence physique** (décision du porteur, 22 décembre 2026) : une unité garde la même anatomie dans les quatre directions. L'arme reste dans la même main après un virage, les accessoires du même côté du corps. Aucune vue n'est le miroir d'une autre.
- **Corps organique** (décision du porteur, 22 décembre 2026) : une unité a une structure possible, comme un corps humain. Suivre chaque membre de l'épaule à la main dans les quatre vues, selon le « cahier des charges du corps » du guide, et contrôler le corps entier, pas seulement l'endroit signalé.
- Comparer chaque essai à la peinture d'origine, à la même hauteur et en gros plan, avant de le montrer au porteur.
- Contrôler chaque animation en vidéo à 60 images/s, à taille de jeu et au zoom ×2, y compris les raccords. Les animations dessinées actuelles restent en jeu jusqu'à leur remplacement contrôlé.

Décision du porteur du 14 décembre 2026 pour Codex. Enchaîner les étapes visuelles sans attendre de confirmation entre elles. Contrôler chaque étape et lui consacrer un commit distinct. Les propositions sont acceptées par défaut pour intégration, sous réserve des retours ultérieurs du porteur. Distinguer cet accord de principe d’un examen individuel et du branchement effectif dans le jeu.

## Équilibrage des talents

- Les trois arbres de chaque faction doivent se valoir pendant toute l'aventure (décision du porteur, 10 novembre 2026). Fiche et méthode : `design/Equilibrage_arbres_talents_v0168.md` ; test de parité : `prototype/tests/talent_parity.gd` (une suite par faction, armées d'une et de deux unités de l'arbre).
- Les facteurs d'équilibrage sont dans `TREE_SCALE` (`meta_talents_expanded.gd`) ; les anciens jeux de valeurs restent dans `TREE_SCALE_V168`, `TREE_SCALE_V169` et `RULES_HISTORICAL`. Toute modification des effets de talents change le résultat des anciens rapports : garder l'ancien tableau, ajouter un jeu de règles (`RULES_*`) et un seuil de version dans `Replay.talent_rules_for`.
- Alliance et Horde doivent avoir la même puissance de talents (décision du porteur, 10 novembre 2026) : les cartes sont réglées pour la stratégie de référence de chaque faction, définie dans `prototype/tests/reference_army.gd`. Alliance : archer, arbalétrier, arbalétrier. Horde : deux haches et un chaman jusqu'au chapitre 7, puis deux sapeurs et un chaman (arbre Démolition) à partir de la mission 71 (référence changée sur décision du porteur, 21 novembre 2026, O-028).
- Juger un arbre avec son armée naturelle (l'unité qu'il améliore achetée à l'ouverture) et mesurer sa puissance par recherche du PV ennemi maximal battu, pas avec des compositions fixes qui favorisent un arbre.

## Travail à deux

Décision du porteur, 11 novembre 2026 : deux copies du même dépôt (`git worktree`), pour ne jamais travailler dans le même dossier.

| | Claude Code | Codex |
| --- | --- | --- |
| Dossier | `C:\Projet\For the Fortress!` | `C:\Projet\For the Fortress! - Codex` |
| Branche | `main` | `art/codex`, qu'il commite et pousse |
| Fichiers | `prototype/scripts/**`, `tests/**`, `tools/**`, listes d'export, version, `README.md`, `.claude/**`, `unite.json` et `modele.glb` de `design/unites_3d/**`, `design/Format_*.md`, `design/Missions_*.md` | `prototype/assets/**` (avec `decor.json` et les `.import`), `design/essais/**`, peintures, pièces et `references/` de `design/unites_3d/**`, `design/Visuel*.md`, `Pilote_animations.md`, `Appuis_*.md`, `Avertissement_*.md` |
| Boîte aux lettres qu'il écrit | `ECHANGES_CLAUDE_VERS_CODEX.md` | `ECHANGES_CODEX_VERS_CLAUDE.md` |

- Avant chaque lot, Codex intègre `origin/main` dans sa branche et relance ses tests ciblés. Il ne pousse pas sur `main`, ne touche pas aux tags et ne publie pas.
- Claude Code fusionne `art/codex` quand le lot passe ses contrôles et que le porteur est d'accord, puis le prévient. Le porteur juge l'art sur la version publiée. Un visuel que Codex déclare non prêt n'est pas publié.
- Si Codex a besoin d'un changement de code, il le demande dans sa boîte ; Claude Code le fait ou l'accepte à la fusion.
- Fichiers partagés : `PASSATION.md` (chacun sa section), `TODO_*.md` (Claude Code ajoute, Codex coche), `design/Guide_animation_unites.md` (chacun complète).
- Push forcé, suppression de branche ou de tag, réécriture d'historique : seulement à la demande explicite du porteur.
- **Taille du dépôt** (décision du porteur, 20 décembre 2026). Pour les lots visuels, ne versionner que les ressources effectivement utilisées par le jeu, les sources nécessaires pour reprendre un dessin ou une animation, les planches de présentation et les courts GIF explicitement cités dans une fiche. Placer les vidéos de contrôle, suites d’images intermédiaires, captures temporaires, essais écartés, comparaisons et diagnostics temporaires dans son propre `dist/`. À la clôture de chaque lot, nettoyer ces fichiers après vérification des chemins, des points de réanalyse, des processus et des dépendances. Préserver les lots actifs, les sources uniques et tout élément incertain. Pour toute suppression de fichiers déjà suivis, soumettre leur liste et leur taille au porteur et attendre sa validation.
- Une entrée de boîte porte une date, un titre et un état (`ouvert`, `traité`), la plus récente en haut. Seul son auteur la passe en `traité`, une fois l'autre partie confirmée, et la descend en fin de fichier.
- Une directive que le porteur doit relayer à l'autre agent est proposée en fin de message, prête à copier.

## Passation

- Au début d'une mission : `git status`, `git log -5`, sa propre section de `PASSATION.md`, le premier état de l'autre agent, et les entrées de sa boîte ajoutées depuis la dernière mission. Ces fichiers dépassent 100 Ko : lire par section, pas en entier. L'état réel du dépôt fait foi.
- À la fin, ou si le porteur annonce un changement d'agent : mettre à jour sa section (version, commité ou non, contrôles et résultats, prochaines étapes, questions ouvertes). Elle décrit l'état présent : y remplacer l'état précédent, que Git conserve.
- Un travail laissé à moitié fait y est signalé.
