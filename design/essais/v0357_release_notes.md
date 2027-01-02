# Prototype v0.357 — La Taupe des galeries a un dessin par direction

**Dans les deux factions : une nouvelle marche pour la Taupe**
- La Taupe a maintenant une peinture par direction : de face et de dos, vers la gauche et vers la droite. Avant, deux dessins servaient pour tout le trajet, retournés en miroir.
- Ses quatre pattes creuseuses avancent l'une après l'autre, griffes vers l'avant, et gardent leurs trois griffes dans toutes les directions.
- Elle est un peu plus grande à l'écran : 31 pixels de haut au lieu de 25 environ. Sa vitesse ne change pas.

**Aucune règle ni valeur de jeu ne change.** Elle parcourt toujours une case sur trois sous terre, où elle ne peut pas être visée. Elle s'enfonce et ressort au même rythme qu'avant.

Animation de Claude Code sur les peintures de Codex. Accords du porteur du 1er janvier 2027 : peintures à l'arrêt (« Oui, les six »), marche et taille (« Oui, on la garde »), publication (« Oui, publie »). Fiche : `design/Visuels_Taupe_Galeries.md`.

## Contrôles

- **Marche** : 192 poses regardées, puis en combat à ×1,5 et ×2 : missions 131 et 134 dans les deux factions, mission 138 pour la Horde, avec les virages et l'élimination. La vue de dos vers la gauche a été regardée dans la mission 172 en Héroïque, dans les deux factions : aucune route des Mines ne monte de ce côté.
- **Passage sous terre** : comparé à l'ancienne marche aux mêmes instants, à l'entrée et à la sortie.
- **Régression complète** : 219 suites sur 219, 2 277 368 contrôles Godot, 22 tests Python.
- **Régression visuelle** : 281 écrans comparés aux références, aucun écart. Deux avaient été renouvelés avant, ceux de la mission 134 où marche une Taupe, après avoir été regardés.
- **Défauts volontaires** : dix erreurs introduites exprès, dix détectées par les tests.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé, 1 302 fichiers comparés aux sources ; 60 écrans du jeu exporté identiques aux références.

## Limites

- Dix-huit unités bougent maintenant avec une peinture par direction : les douze attaquants des deux factions, le Sanglier, l'Ours, le Loup, la Tortue, le Golem et la Taupe. Les autres gardent leurs animations dessinées.
