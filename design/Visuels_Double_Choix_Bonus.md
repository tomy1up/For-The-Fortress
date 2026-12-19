# Repère de deux choix de bonus avant la reprise

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Premier et second choix avant la reprise](essais/double_choix_v0296/Deux_choix.png)

[Voir le second choix en plein écran côté Horde](essais/double_choix_v0296/Choix_heroique_Horde.png)

Quand une vague donne deux choix, deux pastilles montrent la progression. La première est active lors du choix ordinaire. Elle devient une coche lorsque le choix héroïque s’ouvre. Le premier écran précise que les 30 secondes de préparation commencent après les deux choix. Un choix unique garde son écran habituel.

## Pour l’intégration

- Afficher le repère pendant le choix de bonus si les règles de la mission prévoient un choix héroïque pour la vague. Utiliser la règle de `heroic_waves` et l’état de liste `heroic_choice`. Le repère doit également refléter la réalité si aucun second choix n’est disponible.
- Aligner les deux pastilles sur le titre, à un emplacement fixe basé sur le titre le plus large. Les disques font 24 px, séparés par un trait de 18 px. Le choix courant a un contour marqué, le premier choix terminé une coche.
- Sur le premier panneau seulement, indiquer « Vague N terminée · 30 s de préparation après les deux choix. » lorsqu’un second choix est prévu. Conserver les règles de reprise existantes. Vérifier également l’accès aux détails et la relance d’offres au branchement.

## Contrôles de l’atelier

Huit scénarios, quatre par faction, et 40 captures. Le mode normal et la vague 2 du chapitre 3 n’affichent aucun repère. La vague 4 du chapitre 3 et la vague 2 du chapitre 12 ouvrent les deux choix. Avec le départ automatique actif, le décompte est désarmé pendant les panneaux et revient à 30 s après le choix final. La différence d’image se limite aux éléments de l’en-tête. Deux suites ciblées réussies, 1 436 contrôles Godot et 17 tests Python.
