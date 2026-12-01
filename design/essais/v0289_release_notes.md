# Prototype v0.289 — Médaillon des Éruptions

- **Médaillon au-dessus du défenseur visé** : pictogramme de la phase (18 px) dans un cercle de 22 px, orange pendant l'annonce, rouge pendant l'arrêt, avec une petite pointe vers l'unité. Il est centré 14 px au-dessus du haut de la pose fixe : sa hauteur ne bouge pas pendant les gestes. Il suit la profondeur du défenseur et disparaît à la fin de l'arrêt.
- **Bandeau** : « Éruption dans 2 s », puis « Éruption · 3 s d'arrêt », avec « Rappel · » devant en Héroïque. Le numéro d'emplacement (« E6 sera désactivé ») est retiré : il ne se lisait plus sur le plateau depuis la v0.286.
- Le repère au sol et les cendres sont conservés.
- **Rendu seulement** : aucune règle, aucune valeur ne change.

Fiche : `design/Medaillon_Eruptions_v0289.md`.

## Contrôles

- Régression complète : 173 suites sur 173, 376 622 contrôles Godot, 17 tests Python. Nouveau test `test_eruption_badge_v289.gd` (34 085 contrôles) : dimensions et hauteur du médaillon pour chaque unité, textes du bandeau avec et sans rappel, vraies vagues des missions 61 à 80 et des rappels héroïques d'Éruptions. Six défauts introduits exprès sont tous détectés. `test_affix_banner.gd`, `test_board_labels_v286.gd` et `test_board_depth_v287.gd` suivent le nouveau bandeau et le médaillon.
- **Combat inchangé** : `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 10 changées, toutes regardées : chacune montre le médaillon. 18 références renouvelées (les 10 et le reste de leurs séries), puis 251 sur 251 au recontrôle. Respiration figée : la capture du Paladin, qui variait, est identique sur trois passages.
- Aucun essai en jeu par le porteur à ce stade.
