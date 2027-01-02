# Prototype v0.359 — Le Bouquetin des crêtes a un dessin par direction

**Dans les deux factions : une nouvelle marche et une nouvelle charge pour le Bouquetin**
- Le Bouquetin a maintenant une peinture par direction. De dos, on voit enfin son dos et ses cornes : avant, il montrait sa face même en s'éloignant, et il était retourné en miroir.
- Sa marche à quatre temps garde le rythme et la taille d'avant. La pente du chemin est dans le dessin : le jeu ne penche plus l'animal.
- Quand il charge, sa tête baisse, ses épaules s'engagent et ses sabots montent plus haut, dans les quatre directions.
- Les dessins de la charge se chargent à l'avance, pour que l'image ne se fige pas à la première charge d'un combat.

**Aucune règle ni valeur de jeu ne change.** Il charge toujours une seule fois, sous la moitié de ses points de vie, 70 % plus vite pendant deux secondes.

Animation de Claude Code sur les peintures de Codex, adoptée par le porteur le 2 janvier 2027 (« Oui, l'adopter ») ; publication du même jour (« Oui, publier »). Fiche : `design/Visuels_Bouquetin_Cretes.md`.

## Contrôles

- **Marche et charge** : toutes les poses regardées sur planches, puis en combat à ×1,5 dans les missions 31 (Alliance) et 35 (Horde). La vue de dos vers la gauche a été regardée en marche dans la mission 105 en Héroïque, dans les deux factions.
- **Régression complète** : 219 suites sur 219, 2 280 291 contrôles Godot, 22 tests Python.
- **Régression visuelle** : 281 écrans comparés aux références, aucun écart. Aucun ne montrait de Bouquetin : quatre références de la mission 35 sont ajoutées, après avoir été regardées.
- **Défauts volontaires** : huit erreurs introduites exprès, huit détectées par les tests.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé, 1 312 fichiers comparés aux sources ; les quatre écrans avec des Bouquetins sont identiques dans le jeu exporté.

## Limites

- De dos, la charge se remarque moins que de face.
- Dix-neuf unités bougent maintenant avec une peinture par direction : les douze attaquants des deux factions, le Sanglier, l'Ours, le Loup, la Tortue, le Golem, la Taupe et le Bouquetin. Les autres gardent leurs animations dessinées.
