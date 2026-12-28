# Prototype v0.352 — La Tortue gardienne avance avec son vrai dessin

**Dans les deux factions : une nouvelle marche pour la Tortue**
- La Tortue a maintenant une peinture par direction : de face et de dos, vers la gauche et vers la droite. Avant, un seul dessin servait pour tout le trajet, retourné et penché sur la pente.
- Ses pas sont plus lents et plus amples. Elle balance sa carapace, et sa tête va et vient avec le pas.
- Elle garde sa vitesse et sa taille. Le survol suit son corps visible.
- Quand elle protège un voisin, l'éclat vert apparaît bien sur sa carapace, dans toutes les directions.

**Aucune règle ni valeur de jeu ne change.**

Animation de Claude Code. Peintures de Codex ; de dos, la carapace et la tête sont de Claude Code, d'après les vues de face de Codex. Accords du porteur du 28 décembre 2026 : rythme (« B, pas plus ample »), marche (« Oui, on la garde »), retrait de l'ancienne planche et publication (« Oui, publie »). Fiche : `design/Guide_animation_unites.md`.

## Contrôles

- **Régression complète** : 218 suites sur 218, 2 270 215 contrôles Godot, 22 tests Python.
- **Marche** : regardée pose par pose, puis en combat dans les deux factions, à ×1,5 : trois virages image par image en mission 11, recouvrements, protection et élimination ; vue de dos vers la gauche dans les missions Héroïques 145 et 162.
- **Régression visuelle** : 277 écrans comparés aux références, tous identiques, dont quatre nouveaux qui suivent la Tortue.
- **Défauts volontaires** : sept erreurs introduites exprès, sept détectées par les tests.
- **Paquet** : 1 050 lancements sur 1 050, fichiers comparés aux sources ; 48 écrans du jeu exporté identiques aux références.

## Limites

- Codex n'a pas encore relu les deux vues de dos. Il en a livré une autre version le 28 décembre (`7b2469ac`), approuvée à l'arrêt par le porteur ; elle n'est pas animée et ne fait pas partie de cette version.
- Dans les missions 11 à 20, les chemins ne montent jamais vers la gauche : la vue de dos vers la gauche ne se voit qu'en Héroïque.
- Seize unités bougent maintenant avec une peinture par direction : les douze attaquants des deux factions, le Sanglier, l'Ours, le Loup et la Tortue. Les autres gardent leurs animations dessinées.
