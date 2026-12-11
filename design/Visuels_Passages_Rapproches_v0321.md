# Bulle de dégâts pour les arrivées rapprochées

Maquette contrôlée sur la v0.321 et acceptée pour le prototype par le porteur le 11 décembre 2026. À intégrer.

![Comparatif sur les missions 194 et 198](essais/passages_denses_v0321/Bulle_passages_rapproches.png)

Aujourd’hui, une nouvelle perte peut remplacer la précédente dès l’image suivante. La maquette additionne les PV réellement perdus et affiche le nombre d’arrivées dans une seule bulle. Sur la mission 194, deux arrivées séparées de 0,18 s donnent « −2 PV ×2 ». Sur la mission 198, deux arrivées séparées de 0,34 s donnent « −4 PV ×2 ».

## Pour l’intégration

- Essayer une fenêtre fixe de 0,40 s de temps de combat à partir de la première perte effective. Afficher la première perte immédiatement, puis mettre la bulle à jour pendant sa fenêtre. Une arrivée après la fin de la fenêtre ouvre un nouveau groupe. Les temps d’arrivée du moteur donnent la même règle à ×1 et ×2.
- Réutiliser la bulle, sa pointe et ses décalages autour de la forteresse. Garder la position tant que le contenu et l’espace disponible le permettent. Si la bulle s’élargit, vérifier les barres ennemies et conserver la pointe vers la forteresse.
- La maquette valide le rendu des pertes effectives non bloquées. Au branchement, vérifier séparément la Herse, la Muraille vivante et Dernier souffle pour que l’addition ne prenne ni une protection ni des soins pour une perte. La bulle de protection garde son propre signal.

## Contrôles de l’atelier

Balayage de 120 vagues héroïques des missions 181 à 200 à ×2, sans défenseurs et en lançant directement les vagues 5, 7 et 10. Les comparaisons utilisent les vagues 10 de la mission 194 et 5 de la mission 198, avec la composition planifiée, les trajets et les rappels. Huit comparaisons à ×1 et ×2 dans les deux factions. Dans la 194, la maquette laisse visibles les barres des 18 ennemis restant sur le plateau à l’image comparée. Les pixels modifiés restent dans l’emprise de la bulle et l’état du combat est identique.

Les tests ciblés `test_marks_v320.gd` et `test_mission_cues_v321.gd` passent sur le jeu actuel (20 646 contrôles Godot et 17 contrôles Python). L’atelier vérifie séparément le regroupement proposé.
