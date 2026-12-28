# Prototype v0.349 — L'Ours sauvage marche avec son vrai dessin

**Dans les deux factions : une nouvelle marche pour l'Ours**
- L'Ours a maintenant une peinture par direction : de face et de dos, vers la gauche et vers la droite. Avant, un seul dessin de face servait pour tout le trajet, retourné et penché sur la pente.
- Vu de dos, il regarde devant lui, là où il va.
- Son corps a retrouvé la longueur et le poids de l'illustration. Il avance à pas lourds, quatre pattes bien posées, et son dos suit le mouvement.
- Le survol suit son corps visible.

**Aucune règle ni valeur de jeu ne change.**

Animation de Claude Code sur les peintures de Codex. Marche adoptée par le porteur le 27 décembre 2026 (« Oui, on le garde ») ; retrait des deux anciennes planches (« Oui, retire-les ») et publication (« Oui, publie ») le 28 décembre 2026. Fiche : `design/Guide_animation_unites.md`.

## Contrôles

- **Régression complète** : 218 suites sur 218, 2 266 707 contrôles Godot, 22 tests Python.
- **Marche** : regardée pose par pose, puis en combat dans les deux factions : quatre directions, virages, recouvrements et élimination, à ×1,5 ; deux virages image par image à ×2.
- **Régression visuelle** : 265 écrans comparés aux références. 28 changent, dans sept missions (34, 62, 74, 114, 134, 174 et 195) ; tous ont été regardés en gros plan, seuls les ours y sont différents. Quatre nouvelles captures suivent l'Ours dans ses quatre directions.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 293 sources conformes au projet. Face à la v0.348, 4 captures sur 1 049 changent : deux montrent l'Ours, deux diffèrent de 4 et 38 pixels. Une première vérification avait été interrompue par l'arrêt d'un lancement (code 0xC06D007F, incident connu du PC d'essai depuis le 26 décembre) ; elle a été refaite en entier.

## Limites

- De dos, l'Ours paraît un peu plus grand que de face, comme dans la vidéo adoptée.
- Quatorze unités bougent maintenant avec une peinture par direction : les douze attaquants des deux factions, le Sanglier et l'Ours. Les autres gardent leurs animations dessinées.
