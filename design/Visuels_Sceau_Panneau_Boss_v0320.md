# Sceau des anciens près du panneau du boss

Maquette sur la v0.320, acceptée pour le prototype par le porteur le 10 décembre 2026. À intégrer.

![Comparatif Alliance et Horde à taille native](essais/sceau_boss_v0320/Sceau_pres_du_boss.png)

Le rappel annulé garde sa carte violette, son pictogramme d’affixe atténué, son nom et le sceau. Quand la place manque, retirer « Rappel · » du nom pour afficher « Scellé » à côté du sceau. Le cadre doré désigne toujours l’affixe actif du biome.

## Branchement proposé

Dans `MissionMarks.affix_cards`, mesurer d’abord le cadre avec le préfixe et le statut. S’il dépasse la limite, recalculer la largeur du rappel sans le préfixe. Conserver les tailles de texte, les pictogrammes, les espacements et l’infobulle. Le bord droit reste au moins à 8 px du panneau du boss. Avec la place disponible, le libellé complet reste identique.

## Contrôles

Les 280 en-têtes héroïques avec rappel d’affixe ont été contrôlés sous le Sceau, sur les deux factions. Le cas compact concerne les missions 142, 145, 148, 149, 152, 155, 156 et 158. Les huit captures avant et après proviennent des vagues finales des missions 142 et 158, avec le boss affiché, dans les deux factions. Les différences de pixels restent dans le cadre du rappel, et les données de partie sont identiques avant et après.

Les suites ciblées `test_mission_marks_v312.gd` et `test_heroic_recalls.gd` passent sur le jeu actuel (12 445 contrôles Godot et 17 contrôles Python). L’atelier vérifie séparément le rendu compact proposé.
