# Décors des biomes : plateaux en relief

**Demande du porteur, 27 décembre 2026.** S'inspirer de la façon dont *Dofus* dessine ses cartes et ses donjons, « avec un 3D qui tire vers le bas », pour tous les biomes. Pilote choisi le même jour : « Oui, le Gué d'abord ». Il souhaite aussi des silhouettes de plateau différentes selon les missions (relayé par Codex le même jour). On reprend le principe, pas les motifs, les personnages ni le logo de *Dofus* : nos sculptures sont originales.

**État** : pilote du Gué peint par Codex (`dd652e07`) et branché sur `feature/decors-biomes`. Pas encore adopté par le porteur, pas encore publié. Aucun autre biome n'est commencé.

## Ce que le jeu affiche

Trois couches remplacent le fond noir, la tranche de 16 px et le sol uni. La rivière, le pont, les routes, les emplacements, les arbres, la cour et les unités restent dessinés par le jeu, par-dessus.

| Couche | Gué | Contenu |
| --- | --- | --- |
| `backdrop` | `gue/fond_gue.png`, 1280 × 800, opaque | Ciel et brume, plein écran |
| `base` | `gue/socle_gue.png`, 2560 × 1600, transparent | Parois et colonnes qui descendent dans la brume, chouette sculptée |
| `ground` | `gue/sol_gue.png`, 2560 × 1600, transparent | Dalles d'herbe et de pierre, contour irrégulier |

- Les trois images couvrent l'écran de jeu entier : elles se superposent sans réglage. Une couche absente laisse le dessin calculé d'avant.
- Les 200 missions ont le même plateau de 18 × 10 cases au même endroit, et la forteresse au même point. Un décor commun suffit donc par biome (deux pour les Citadelles, selon le camp adverse).
- Règles du jeu, tracés, clics et équilibrage : inchangés.
- Une seule carte reste en mémoire à la fois.

## Silhouette propre à une carte

Dans `decor.json`, `terrains.<biome>.maps.<id de carte>` donne à une carte son socle **et** son sol. S'il manque l'un des deux, la carte garde le décor commun. Le fond reste celui du biome.

Le test `test_decor_art.gd` vérifie, carte par carte, que tout ce que le jeu pose repose sur le sol peint : largeur de la chaussée, quatre coins de chaque emplacement, arbres, décors, cour, rivière. Essai avec les deux études de Codex (`valley_ford` et `ford_heights`, non versionnées) : aucun défaut à leur place, 209 défauts quand elles sont interverties.

**Poids.** Une paire de couches pèse environ 0,8 Mo et le jeu compte environ 180 cartes. Livrer chaque silhouette en image ajouterait environ 150 Mo. Codex assemble déjà les siennes par programme, à partir de quatre dessins (dessus, paroi, sculpture, fond) et d'une liste de cases. Piste retenue par Claude Code pour la suite, à réaliser : le jeu fait cet assemblage lui-même, avec les dessins du biome et la liste de cases de chaque carte. Les images par carte restent possibles.

## Lisibilité

- Contraste des textes posés à même le décor, mesuré sur le Gué : 5,8 ou plus en haut de l'écran, mais 2,8 en bas, où la brume est claire. Ces textes ont maintenant un fin contour de la couleur du fond d'origine, invisible sur les biomes non refaits.
- Le sol reste peu contrasté et moins vif que les unités.

## Contrôles

- Les dix cartes du Gué regardées en combat, six défenseurs, dans l'une ou l'autre faction, Crue comprise ; préparation, achat, victoire et forteresse touchée regardés sur la carte d'ouverture.
- Résultats des tests : voir la section Claude Code de `PASSATION.md`.

## Reste à faire

- Avis du porteur sur le pilote du Gué, puis sur les silhouettes par carte.
- Miniatures du Gué dans le menu de campagne : elles montrent encore l'ancien plateau.
- Idées à soumettre à Codex : la rivière qui tombe en cascade au bord du plateau ; une cour de forteresse assortie aux dalles.
- Références des captures : les poses d'unités se font sur la carte du Gué, elles changent toutes. À renouveler à la préparation de la version, une fois la silhouette de cette carte arrêtée.
