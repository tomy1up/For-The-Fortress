# Prototype v0.351 — Le Loup de meute a un dessin par direction

**Dans les deux factions : une nouvelle marche pour le Loup**
- Le Loup a maintenant une peinture par direction : de face et de dos, vers la gauche et vers la droite. Avant, un seul dessin de profil servait pour tout le trajet, retourné et penché sur la pente.
- De face, il baisse la tête et fixe le chemin. De dos, il garde la même posture : épaules hautes, tête basse, mêmes pattes.
- Il garde sa démarche d'avant : même pas, mêmes appuis, même cadence.
- Sa patte avant se plie vraiment quand elle recule et se lève.
- Le survol suit son corps visible.

**Aucune règle ni valeur de jeu ne change.**

Animation de Claude Code sur les peintures de Codex. Accords du porteur : démarche et modèle des vues de dos le 27 décembre 2026 (« Oui, elle me convient », « Oui, elles conviennent »), marche complète et retrait de l'ancienne le 28 décembre 2026 (« Oui, l'adopter », « Oui, la retirer »). Fiche : `design/Guide_animation_unites.md`.

## Contrôles

- **Régression complète** : 218 suites sur 218, 2 269 968 contrôles Godot, 22 tests Python.
- **Marche** : 192 poses regardées, puis en combat dans les deux factions : quatre directions, virages et recouvrements, à ×1,5.
- **Régression visuelle** : 273 écrans comparés aux références. 114 changent : les 96 vues des défenseurs, dont le loup est la cible, 6 effets et 12 vues d'attaquants ; tous ont été regardés en gros plan, seuls les loups y sont différents. Quatre nouvelles captures suivent le Loup dans ses quatre directions.
- **Défauts volontaires** : sept sur sept détectés.
- **Paquet** : 1 050 lancements sur 1 050, fichiers comparés aux sources ; 35 écrans du jeu exporté identiques aux références.

## Limites

- De dos, les cuisses arrière sont un peu plus larges que de face (192 à 196 px contre 176 à 182 sur la peinture), comme sur le modèle validé.
- Quinze unités bougent maintenant avec une peinture par direction : les douze attaquants des deux factions, le Sanglier, l'Ours et le Loup. Les autres gardent leurs animations dessinées.
