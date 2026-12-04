# Nouveautés et récompense de l’encart héroïque

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. L’encart associe chaque nouveau trait ou bonus à son pictogramme. Les changements de règles du chapitre restent en une ligne courte quand la place le permet. Le détail reste consultable au survol et avec le bouton « Voir le détail ».

![Nouveautés et récompenses à taille de jeu](essais/encart_heroique_v0294/Encart_comparatif.png)

[Voir l’encart actuel du chapitre 11](essais/encart_heroique_v0294/Encart_avant.png) · [Voir le Paladin et sa progression](essais/encart_heroique_v0294/Encart_paladin.png) · [Voir le Seigneur de guerre débloqué](essais/encart_heroique_v0294/Encart_seigneur.png)

## Pour l’intégration

- Dans `_refresh_heroic_box`, continuer d’utiliser `Overview.new_traits`, `Overview.new_bonuses` et `Overview.chapter_news`. Reprendre `Overview.trait_icon` et le premier pictogramme d’effet du lot 5C pour les entrées de nouveautés. L’infobulle indique le type de nouveauté et sa règle complète.
- Remplacer le bloc de texte par des lignes de 166 px de large et d’au moins 25 px de haut, espacées de 3 px. Les images occupent 19 × 19 px. Mesurer la hauteur après retour à la ligne. Quand il n’y a aucune nouveauté, rapprocher le bouton du compteur. Le laurier indique déjà qu’un chapitre est terminé.
- Au chapitre 20, afficher le portrait de `ShopCatalogue.heroic_unit_for(faction)`. Lire `heroic_chapters_done()` et `profile.heroic_unit_unlocked(faction)` pour la progression ou l’état « Débloquée ». La carte est de 176 × 69 px, le portrait de 42 × 55 px. La barre des chapitres reste basse et discrète. Conserver la condition des 20 chapitres et le nom de l’unité dans l’infobulle.
- Maintenir les nouveautés sous les fenêtres Rencontres et Voir le détail. Garder la position et le rôle de l’encart sur la carte, le compteur de bonus, les traits possibles et l’accès au détail.

## Contrôles

40 encarts contrôlés sur les 20 chapitres dans les deux factions, 12 captures et 75 contrôles de référence. Cas de récompense testés avec 13 chapitres terminés côté Alliance et 20 côté Horde. L’ouverture et la fermeture du détail gardent la navigation et la progression. Les différences de pixels restent dans l’encart. Maquette sans modification du jeu.
