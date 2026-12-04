# Prérequis visuel des talents

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Le talent consulté garde ses coins dorés. Lorsque son prérequis direct reste à terminer, deux crochets vert pâle encadrent le talent à monter et sa flèche s’éclaircit.

![Comparatif des prérequis dans les deux factions](essais/prerequis_talents_v0295/Prerequis_comparatif.png)

[Voir l’arbre de l’Alliance en plein écran](essais/prerequis_talents_v0295/Prerequis_Alliance.png)

## Pour l’intégration

- Dans la couche `TreeTracks`, utiliser le talent consulté et l’état `prerequisite`. Identifier le talent requis par `parent_index` et réutiliser les deux points de `link_route`. Le trait reste vertical. Mettre à jour à chaque changement de sélection et après une modification des points.
- Le trait est vert pâle `#acd7c9` sur un filet sombre, avec sa pointe d’origine. Les crochets courent à 4 px à l’extérieur du talent requis. Leur forme reste distincte des coins dorés de la sélection.
- Dès que le prérequis est rempli, la flèche reprend son rendu habituel. Le repère reste absent si le talent n’a pas de prérequis direct à compléter ou si la sauvegarde est indisponible. Conserver les infobulles, le détail du rang demandé et les quatre colonnes.

## Contrôles

756 fiches dans les deux factions, 72 repères de prérequis vérifiés et huit captures. Les cas avec prérequis rempli et sauvegarde indisponible sont identiques pixel par pixel. Les suites des talents liés et de leurs états passent 303 contrôles de référence. Maquette sans modification du jeu.
