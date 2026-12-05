# Pertes par vague dans le bilan essentiel

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Frise des pertes de la forteresse](essais/frise_pertes_v0296/Pertes_par_vague.png)

[Voir le bilan Essentiel en plein écran](essais/frise_pertes_v0296/Bilan_pertes_Alliance.png)

Le total des PV perdus est suivi d’une barre par vague sur une échelle commune. Le point clair indique la première perte. Les barres les plus claires signalent les plus fortes pertes, même en cas d’égalité. Un tiret indique une vague sans relevé. Chaque case jouée ouvre le détail de sa vague dans l’onglet « Vagues ».

## Pour l’intégration

- Lire `RunReport.wave_losses` pour chaque vague. La hauteur de 33 px correspond à la plus forte perte observée dans la partie. Utiliser une hauteur minimale visible de 2 px si la perte est positive. Le total additionne les pertes brutes, y compris si un soin les a compensées.
- Afficher dix cases de 55 × 72 px au pas de 61 px. L’infobulle indique le nombre exact de PV perdus et les éventuels repères de première perte ou de plus forte perte. Les cases sans relevé sont grisées et inactives. Si aucun relevé n’existe, garder le message courant.
- Réutiliser la sélection de vague et placer le focus sur la ligne correspondante dans « Vagues ». Vérifier le parcours complet au clavier après branchement.

## Contrôles de l’atelier

Huit scénarios, quatre par faction, et 18 captures. Défaite précoce simulée, bilans sans perte ou sans relevé, et cas d’égalité préparé à partir d’un relevé de contrôle. Les boutons des vagues 6 et 10 ont ouvert leur détail dans cet essai. Les rapports restent identiques avant et après le rendu. Deux suites ciblées réussies, 357 contrôles Godot et 17 tests Python.
