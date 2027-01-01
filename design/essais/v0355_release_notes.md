# Prototype v0.355 — Le Golem de magma a un dessin par direction

**Dans les deux factions : une nouvelle marche pour le Golem**
- Le Golem a maintenant une peinture par direction : de face et de dos, vers la gauche et vers la droite. Avant, deux dessins servaient pour tout le trajet, retournés en miroir.
- Ses blocs de pierre restent nets : ils glissent les uns sous les autres sans se déformer. Les bords effrangés et les petits éclats de l'ancienne marche ont disparu.
- Il garde sa démarche, sa vitesse et sa taille : même pas lourd, même balancement des poings.

**Aucune règle ni valeur de jeu ne change.** Son éclatement et les deux Braises restent les mêmes.

Animation de Claude Code sur les peintures de Codex. Accords du porteur du 1er janvier 2027 : peintures à l'arrêt (« Oui, les six »), marche (« Oui, l'adopter »), publication (« Oui, publier »). Fiche : `design/Guide_animation_unites.md`, étape 0 ter.

## Contrôles

- **Marche** : 192 poses regardées, puis en combat dans les deux factions, à ×1,5 : missions 71 et 72, quatre directions, virages et recouvrements avec les loups.
- **Éclatement** : regardé dans les deux camps, sans saut entre la marche, l'éclatement et le départ des Braises.
- **Régression complète** : 218 suites sur 218, 2 275 986 contrôles Godot, 22 tests Python.
- **Régression visuelle** : 281 écrans comparés aux références. Quatre changent, ceux de la mission 74 où marche un Golem ; ils ont été regardés, puis renouvelés. Quatre nouveaux écrans suivent le Golem dans ses quatre directions.
- **Défauts volontaires** : sept erreurs introduites exprès, sept détectées par les tests.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé, 1 300 fichiers comparés aux sources ; 61 écrans du jeu exporté identiques aux références.

## Limites

- Dix-sept unités bougent maintenant avec une peinture par direction : les douze attaquants des deux factions, le Sanglier, l'Ours, le Loup, la Tortue et le Golem. Les autres gardent leurs animations dessinées.
