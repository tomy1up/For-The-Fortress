# Prototype v0.354 — La Tortue gardienne montre une plus belle carapace de dos

**Dans les deux factions : la Tortue vue de dos**
- Quand elle remonte le chemin, la Tortue porte maintenant la carapace dessinée par Codex : des plaques plus nettes, des arêtes éclairées et de la mousse par touches.
- Elle garde sa tête, ses pas, sa taille et sa vitesse. De face, rien ne change.
- Le haut des pattes arrière, que la nouvelle carapace laisse mieux voir, est redessiné.

**Aucune règle ni valeur de jeu ne change.**

Peintures de Codex ; tête, raccords et animation de Claude Code. Le sommet de la carapace est abaissé à la hauteur des vues de face, ses bruns et sa mousse sont accordés à ces vues. Accords du porteur du 28 décembre 2026 : dessin (« Carapace de Codex »), marche (« Oui, on la garde »), publication (« Oui, publie »). Fiche : `design/Guide_animation_unites.md`.

## Contrôles

- **Régression complète** : 218 suites sur 218, 2 275 978 contrôles Godot, 22 tests Python.
- **Marche** : les 48 poses des deux vues de dos regardées une par une, puis en combat : mission 11 dans les deux factions, missions Héroïques 145 (Alliance) et 162 (Horde), virage à ×1,5 (Alliance) et à ×2 (Horde).
- **Régression visuelle** : 277 écrans comparés aux références, aucun écart. Les deux qui montrent la Tortue de dos en mission 11 avaient été regardés puis renouvelés.
- **Paquet** : 1 050 cas réussis sur 1 050, 1 298 fichiers comparés aux sources. Deux cas relancés une fois : Windows avait fait échouer le démarrage avant la première ligne du jeu (code 0xC06D007F), un incident déjà rencontré dont la cause n'est pas connue.
- **Jeu exporté** : 56 écrans identiques aux références.
- Pas de défaut volontaire cette fois : aucun test ni script n'a changé.

## Limites

- Dans les missions 11 à 20, les chemins ne montent jamais vers la gauche : la vue de dos vers la gauche ne se voit qu'en Héroïque, dans les missions 145 et 162.
- Les plateaux peints par Codex depuis le 29 décembre 2026 ne font pas partie de cette version.
