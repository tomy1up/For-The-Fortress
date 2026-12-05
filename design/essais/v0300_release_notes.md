# Prototype v0.300 — Menus de campagne : faction, progression et chapitres

- **Choix de faction** : une colonne aux couleurs de chaque faction, emblème sur le bouton, contour de focus visible ; parcours inchangés.
- **Progression** : PO, PV de départ, talents et XP vers le prochain point en lignes illustrées, avec une barre ; « Plafond de talents atteint » au plafond ; « Placer les points » quand des points attendent.
- **Solde et récompenses** : solde « PO » et « XP » en pictogrammes ; gains de première victoire en cases « +60 PO » et « +100 XP », atténuées si la mission est verrouillée ; coche « Récompenses déjà perçues » une fois la mission réussie.
- **Chapitres** : pictogramme du biome, numéro et une case par mission ; cadenas, sablier ou tiret selon l'état de la difficulté ; libellé complet et biome au survol.
- **Option de boutique** : la quatrième case dit l'état (« + » cliquable, coche, médaille héroïque, cadenas), la phrase du pied disparaît, le bouton devient « Boutique ».
- **Perce-armures** : la pastille « Lourds » passe sur l'effet de dégâts dans les offres et les bonus acquis, comme dans la fiche héroïque.

**Aucune règle ni valeur de jeu ne change.**

Seconde moitié du lot 4 « Menus et campagne » des maquettes de Codex (cinq maquettes acceptées par le porteur du 2 au 4 décembre 2026, et seize icônes du lot 5B ; branchement demandé le 5 décembre). Le lot 4 est entièrement branché. Fiche : `design/Menus_campagne_v0300.md`.

## Contrôles

- Régression complète : 184 suites sur 184, 1 479 965 contrôles Godot, 17 tests Python. Nouveau test `test_menus_v300.gd` (73 963 contrôles) : réglages des maquettes (tailles, positions, teintes, polices) écrits tels quels dans le test, pour qu'une constante modifiée par erreur soit vue. Choix de faction : fond, emblème, couleurs et focus des deux colonnes, parcours vers la campagne et les talents. Progression : chaque nombre de points de 0 à 51, au seuil et juste avant le suivant, dans les deux factions (PO, PV au départ, talents, XP, barre, plafond), puis sauvegarde à vérifier ou absente. Campagne : 6 000 vues (cinq profils par faction, trois difficultés, 200 missions) pour le solde, les récompenses et la liste des chapitres. Option de boutique : chaque unité de boutique de chaque faction, choisie ou améliorée, puis les cases vide, bloquée et du héros. Dessin des repères comparé aux maquettes, redessin quand l'état change, profil jamais modifié, déclarations dans les trois listes d'export.
- Deux tests adaptés : `test_home_progress.gd` (bouton « Placer les points ») et `test_bonus_icons_v297.gd` (pastille « Lourds » sur l'effet de dégâts, 18 905 contrôles).
- **Défauts introduits exprès** : 64, dont 61 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Les trois autres n'ont pas d'effet aujourd'hui (voir « Limites »). La première campagne en avait laissé passer 13, d'où le renforcement du test décrit plus haut.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.299 et en v0.300.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 200 contrôles de sources (33 de plus qu'en v0.299 : le script des repères, les 16 PNG et leurs `.import`), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 914 changent : 490 seulement par le numéro de version affiché, 418 dans les écrans de ce lot (410 écrans de campagne, 4 parcours d'exemple qui passent par la campagne, 4 choix de faction), 6 par une variation d'animation sans lien avec ce lot (3 à 36 px : poussière, drapeau).
- Comparaison visuelle sur le jeu exporté : 243 captures sur 251 identiques aux références. Les 8 autres sont les écrans de campagne des deux factions (profil neuf, mission réussie, dernier chapitre, progression indisponible), changés par ce lot dans la liste des chapitres, le solde, les récompenses et le pied de campagne. Regardées puis renouvelées, elles repassent toutes.
- Écrans de contrôle rendus à taille de jeu dans les mêmes états que les captures « après » de Codex, dans les deux factions : 35 écrans, 79 zones comparées, 37 identiques au pixel, écarts expliqués plus haut. Le dessin en liste rend les 35 écrans identiques au pixel près à l'ancien dessin direct. Captures du paquet regardées (choix de faction, campagne neuve, avancée et bloquée). Planches avant/après dans `design/essais/menus_v0300/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
