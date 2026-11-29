# Désert et ruines · habillage du chapitre 11

Première proposition visuelle, préparée sur les sources de la v0.180 le 12 novembre 2026. Le sable ocre et les rides basses structurent le sol. Les quatre silhouettes de grès (colonne brisée, mur et départ d’arche, rochers érodés, obélisque) existent dans les deux orientations. Les pièces proviennent d’une planche générée sur fond transparent, avec une lumière chaude et des silhouettes simples pour le rendu isométrique.

## Placements

Cinq pièces sur chacune des missions 101 à 110, avec une disposition par carte. Les Premières Dunes alternent rochers et vestiges isolés. Les Colonnes Brisées reprennent plusieurs fûts de grès. Les obélisques se retrouvent sur le site qui leur donne son nom et à la Nécropole Ancienne. La Mer de Sable utilise surtout des rochers bas pour garder un horizon ouvert.

Les ancres gardent au moins 1,16 unité de distance aux trajets et 1,45 aux emplacements. Les silhouettes projetées ont aussi été contrôlées contre les routes, les losanges d’emplacement et la forteresse. Les dix cartes ont été capturées sur la première vague avec deux défenseurs placés, dans les deux factions. Les suites décor, chapitre désert, chapitre tempête et bibliothèque d’animations passent (21 277 contrôles Godot, 17 tests Python). Le contrôle propre aux placements du désert a été réalisé pendant la capture.

- [Missions 101 à 105](essais/desert_ch11/Desert_101_105.jpg)
- [Missions 106 à 110](essais/desert_ch11/Desert_106_110.jpg)

La miniature reprend la palette du désert depuis la v0.181, qui intègre aussi les placements des missions 101–110.

## Chapitre 12 · la tempête de sable

Les dix cartes reçoivent cinq éléments de décor chacune. Quatre nouveaux éléments en grès reprennent la matière et l’angle des ruines du chapitre 11. La citerne, le sphinx ébréché, le sarcophage fermé et la pyramide servent de repères sur les cartes correspondantes. Les tracés de combat et les emplacements viennent des données de la v0.180.

La planche d’avertissement suit la progression des trois secondes d’annonce. Une poussière dorée monte le long des bords du plateau. Pendant la rafale, les traînées se déplacent en diagonale et traversent le plateau sous les unités. Le voile s’arrête au retour à la portée normale. Les cellules mesurent 384 × 192 px. L’avertissement compte 24 images en mode `progress`. La rafale boucle sur 36 images à 24 images/s en mode `time`. Depuis la v0.182, le jeu choisit ses états et la phase de la rafale selon le temps de combat.

Les dix cartes ont été contrôlées en combat avec chaque faction. Les missions 111, 114 et 120 ont été contrôlées à ×1 et ×2 pour chaque faction, soit 26 passages au total. L’annonce conserve la portée normale, la rafale applique le facteur 0,75 et la portée revient à 1 à sa fin. Le validateur signale zéro problème sur huit dossiers. Les cinq suites ciblées passent (21 353 contrôles Godot, 17 tests Python).

- [Quatre monuments sur le plateau](essais/desert_ch12/Desert_111_120_monuments.jpg)
- [Étapes d’une rafale aux Arches de Grès, Horde ×2](essais/desert_ch12/Tempete_etapes.jpg)
- [Annonce, rafale et retour au calme à la Pyramide Ensablée, Horde ×1](essais/desert_ch12/Tempete_en_combat.gif)

## Contraste de la rafale sur la v0.182

La rafale publiée a été contrôlée en jeu sur les missions 111 à 120, avec les deux factions à ×1 et ×2. Deux contrôles supplémentaires ont utilisé l’exécutable Windows de la v0.182, sur Le Mirage et La Pyramide Ensablée. Les traînées de la version publiée se confondent parfois avec le sol ocre.

L’essai renforce la teinte claire du voile et allonge les traînées. Le bord lumineux de l’annonce est aussi renforcé. Les routes, les cases et le cercle de portée restent lisibles. Le comparatif est pris à 16,20 s simulées, à ×2, avec le même placement et le même état de combat. Les dimensions et cadences des deux planches restent celles de la v0.182. Les 40 passages ont été rejoués après la retouche. L’avertissement conserve la portée de départ, la rafale réduit la portée et la fin de rafale rétablit la portée normale dans chaque cas.

[Comparatif en combat](essais/desert_ch12/Tempete_contraste_v0182.jpg)

## Décor sur les nouveaux tracés des missions 101 à 110

Les dix cartes réutilisent le grès, les colonnes brisées et les murs du désert. Les pièces s’organisent en arête rocheuse au Canyon Rouge, en alignement de colonnes sur la mission 104 et en paire d’obélisques à la Nécropole Ancienne. La citerne existante sert de repère à L’Oasis Asséchée et au Puits Perdu. Un sarcophage bas marque le flanc de la Nécropole.

Les 50 emplacements ont été vérifiés contre les chaussées, les entrées, les six cases de défense et la forteresse. Les vingt captures montrent la vague 5 dans les deux factions sur une copie de la v0.238. Un rocher des Premières Dunes a été déplacé après inspection pour le distinguer du défenseur en E5. Les suites décor et chapitre du désert passent avec 11 240 et 4 714 contrôles respectivement.

Le porteur a validé le lot a317885 le 22 novembre 2026. L’activation par Claude Code consiste à retirer les dix identifiants `dune_first` à `dune_necropolis` de `REWORKED_MAPS` dans `decor_art.gd`.

- [Missions 101 à 104](essais/desert_refonte/Desert_101_104.jpg)
- [Missions 105 à 107](essais/desert_refonte/Desert_105_107.jpg)
- [Missions 108 à 110](essais/desert_refonte/Desert_108_110.jpg)

## Décor sur les nouveaux tracés des missions 111 à 120

Cinquante emplacements ont été adaptés à la nouvelle géométrie. Les deux citernes rythment la boucle de la mission 115. Le Sphinx brisé et son obélisque sont sur la bordure de la mission 116. Le sarcophage et ses fragments occupent le flanc de la mission 118. La pyramide et le sphinx encadrent la dernière carte.

Vingt captures de la rafale ont été vérifiées à 16,20 s de combat dans les deux factions sur copie v0.238. Les Arches de Grès et la Pyramide Ensablée ont aussi été observées lors de l’annonce et du retour au calme dans les deux factions, soit 28 captures au total. Les suites décor, tempête et campagne passent avec respectivement 11 010, 78 et 4 776 contrôles. Sur les missions 116, 117 et 120, le bandeau de l’affixe chevauche l’étiquette Entrée 1. [Détail de la mission 120](essais/tempete_refonte/banniere120.jpg)

Le porteur a validé le lot f438dd5 le 22 novembre 2026. Pour l’activer, lever le masquage des dix cartes de dune_mirage à dune_pyramid dans REWORKED_MAPS.

- [Missions 111 à 114](essais/tempete_refonte/Tempete_111_114.jpg)
- [Missions 115 à 117](essais/tempete_refonte/Tempete_115_117.jpg)
- [Missions 118 à 120](essais/tempete_refonte/Tempete_118_120.jpg)
- [Les trois phases à la Pyramide](essais/tempete_refonte/Pyramide_phases_tempete.jpg)

## Pictogramme de la Tempête de sable en v0.274

Pictogrammes validés par le porteur pour le prototype le 30 novembre 2026 (da6ffdb9). Trois traînées obliques et quelques grains signalent la Tempête de sable. La rafale est dorée à l’annonce puis ocre avec davantage de grains pendant la réduction de portée.

[Avant-après à taille native](essais/bandeau_tempete_v0274/Tempete_bandeau_avant_apres.png) · [Combat dans le désert](essais/bandeau_tempete_v0274/Tempete_en_combat.png) · [Rappel sur le littoral](essais/bandeau_tempete_v0274/Tempete_rappel_en_combat.png)

Centrer les PNG de 24 × 24 px sur l’ancre du pictogramme du bandeau (20, 17). Pour `sandstorm`, utiliser `tempete_warning_24.png` à l’annonce et `tempete_active_24.png` en phase active. Le texte et la sélection du bandeau reprennent leur réglage v0.274.

84 captures en copie v0.274. Missions 111 Alliance et 120 Horde en Normal, et rappels en Héroïque des missions 137 Alliance et 173 Horde. Sur la 137, la Tempête de sable succède à l’Éboulement. Sur la 173, elle succède à la Brume marine. Les deux comparaisons héroïques affichent les pictogrammes déjà approuvés de ces affixes. Les changements dans le bandeau se limitent au dessin de la Tempête et les étiquettes d’entrée restent hors du bandeau. Les trois suites des bandeaux, de la tempête et des rappels passent (7 747 contrôles).
