# Médaillon des Éruptions sur le défenseur visé (v0.289)

**Statut.** Maquette de Codex (ffe021e3, `Avertissement_Eruptions.md` sur sa branche), acceptée pour le prototype ; intégration demandée par le porteur le 1er décembre 2026 : « Oui, intègre-le ». Première application de la règle de lisibilité (MAJ-145).

- **Médaillon au-dessus du défenseur visé** : pictogramme de la phase (18 px) dans un cercle de 22 px, orange pendant l'annonce, rouge pendant l'arrêt, avec une petite pointe vers l'unité. Il est centré 14 px au-dessus du haut de la pose fixe : sa hauteur ne bouge pas pendant les gestes. Il suit la profondeur du défenseur et disparaît à la fin de l'arrêt.
- **Bandeau** : « Éruption dans 2 s », puis « Éruption · 3 s d'arrêt », avec « Rappel · » devant en Héroïque. Le numéro d'emplacement (« E6 sera désactivé ») est retiré : il ne se lisait plus sur le plateau depuis la v0.286.
- Le repère au sol et les cendres sont conservés.
- **Rendu seulement** : aucune règle, aucune valeur ne change.
- Code : `_draw_eruption_badge`, `eruption_badge_center` et `_stage_eruption` (`valley_view.gd`) ; texte dans `affix_banner_for`.

![Huit situations, annonce et arrêt](essais/medaillon_eruptions_v0289/Medaillon.png)

Regardé à taille de jeu : missions 64, 66, 71, 73, 77 et 80 en Normal, 86 et 101 en rappel héroïque, deux factions, unités identiques côte à côte. Calculé sur les cartes des chapitres 7 et 8 et des rappels d'Éruptions, six emplacements et toutes les unités (11 100 positions) : le médaillon ne touche jamais le bandeau ni une étiquette d'entrée.

## Captures reproductibles

La respiration des défenseurs suivait l'horloge réelle, même dans les captures automatiques : deux captures du Paladin variaient d'une fois sur l'autre. Elle est figée pendant les captures (`_ambient_clock`), sans effet sur le jeu.

## Contrôles

- Régression complète : 173 suites sur 173, 376 622 contrôles Godot, 17 tests Python. Nouveau test `test_eruption_badge_v289.gd` (34 085 contrôles) : dimensions et hauteur du médaillon pour chaque unité, textes du bandeau avec et sans rappel, vraies vagues des missions 61 à 80 et des rappels héroïques d'Éruptions. Six défauts introduits exprès sont tous détectés. `test_affix_banner.gd`, `test_board_labels_v286.gd` et `test_board_depth_v287.gd` suivent le nouveau bandeau et le médaillon.
- **Combat inchangé** : `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 10 changées, toutes regardées : chacune montre le médaillon. 18 références renouvelées (les 10 et le reste de leurs séries), puis 251 sur 251 au recontrôle. Respiration figée : la capture du Paladin, qui variait, est identique sur trois passages.
- Aucun essai en jeu par le porteur à ce stade.

## Non intégré

Les **chevrons** au bord du socle pendant la dernière seconde de l'annonce (maquette 7a875630 de Codex, profondeur corrigée par 56acb468) ne sont pas dans le jeu. Le médaillon répond au même besoin : désigner le défenseur visé au milieu des Braises. À l'appréciation du porteur.
