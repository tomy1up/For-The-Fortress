# Miniatures de campagne

Contrôle commun du 30 novembre 2026 sur une copie de la v0.275. Les quatorze propositions ont reçu l’accord du porteur pour le prototype. Elles sont à brancher.

![Exemples du Gué aux citadelles, à taille de jeu](essais/miniatures_campagne_ensemble_v0275/Miniatures_ensemble_1.png)

![Exemples du désert à la nécropole, à taille de jeu](essais/miniatures_campagne_ensemble_v0275/Miniatures_ensemble_2.png)

## Ordre de dessin

Dans `CampaignScreen.TerrainPreview`, garder la projection, le cadre et la légende actuels. Après le fond du cadre, dessiner les éléments qui débordent sous le terrain, comme les falaises suspendues et les nuages des îles. Dessiner ensuite le sol, les calques de terrain et de bassin, la chaussée, les tronçons inondés et le pont du Gué. Puis dessiner les petites pièces de décor, les emplacements, les entrées, la forteresse et la légende.

Les calques reprojetés depuis le plateau partagent la même conversion. Les miniatures filtrent à une taille adaptée les textures existantes. Quand les textures réduites sont mises en cache, la clé inclut la texture source, les dimensions et le miroir si applicable. Les citadelles utilisent le décor de la faction adverse et la forteresse de la faction jouée.

| Éléments | Fiches de branchement |
| --- | --- |
| Repères communs | [Entrées numérotées](Visuels_Entrees_Miniatures.md) · [Forteresses par faction](Visuels_Forteresses_Miniatures.md) |
| Missions 1 à 20 | [Rivière et pont](Visuels_Miniature_Gue.md) · [Paysages du Gué](Visuels_Miniatures_Decors_Gue.md) |
| Missions 21 à 40 | [Ardoises](Visuels_Miniatures_Ardoises.md) |
| Missions 41 à 60 | [Bassins et végétation](Visuels_Miniatures_Decors_Marais.md) · [Tronçons inondés en 51 à 60](Visuels_Miniatures_Marais.md) |
| Missions 61 à 100 | [Terres volcaniques](Visuels_Miniatures_Volcan.md) · [Citadelles](Visuels_Miniatures_Citadelles.md) |
| Missions 101 à 140 | [Désert](Visuels_Miniatures_Desert.md) · [Mines](Visuels_Miniatures_Mines.md) |
| Missions 141 à 180 | [Îles flottantes](Visuels_Miniatures_Iles.md) · [Littoral](Visuels_Miniatures_Littoral.md) |
| Missions 181 à 200 | [Nécropole](Visuels_Miniatures_Necropole.md) |

## Contrôles

Le composant des miniatures a rendu les 200 missions à 358 × 144 px en alternant la faction dans la même session. Les 400 comparaisons avant-après (800 captures) gardent tous les changements dans la miniature. Seules les missions 51 à 60 modifient les pixels de la légende, pour indiquer les tronçons inondés. Dans les 200 comparaisons Alliance-Horde du rendu commun, les différences hors citadelles restent autour de la forteresse. Les citadelles présentent aussi les différences prévues de palette et de décor.

Les suites de l’aperçu de campagne, de la navigation et du décor totalisent 40 961 contrôles réussis. Les deux planches montrent des exemples à taille native. Ce contrôle porte sur la copie d’essai et les fichiers de branchement restent du ressort de Claude Code.
