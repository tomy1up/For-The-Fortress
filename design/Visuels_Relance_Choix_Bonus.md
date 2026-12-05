# Relance disponible dans le choix d’un bonus

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Le bouton affiche la relance restante](essais/relance_choix_v0296/Relance_offres.png)

[Voir le second choix avec la relance déjà utilisée](essais/relance_choix_v0296/Relance_utilisee_Horde.png)

Le bouton indique que la relance est gratuite et affiche la réserve de la partie. Le repère 1/1 devient 0/1 après utilisation. Dans une vague à deux choix, le second écran conserve cette réserve et permet la relance si elle est encore disponible.

## Pour l’intégration

- Conserver le bouton, ses états de focus, sa zone de clic et ses conditions d’affichage. Lire la réserve dans `rerolls_available()` et la capacité dans la règle existante. Dans la maquette, la flèche circulaire est à gauche et le compteur à droite.
- Utiliser « Relancer · Gratuit » lorsqu’une relance est disponible et « Relance utilisée » une fois consommée. L’infobulle peut indiquer « Remplace les offres affichées. Une relance gratuite par partie. » Elle s’applique aux trois offres ordinaires et aux deux offres du choix héroïque.
- La maquette couvre la liste des offres. Vérifier le focus clavier et la coexistence avec le repère du double choix lors du branchement.

## Contrôles de l’atelier

Six scénarios, trois par faction, et 32 captures. Relance utilisée dans un choix ordinaire, utilisée avant le second choix, puis conservée pour le choix héroïque. Le moteur remplace les offres sans réduire l’or et interdit une deuxième relance. La différence d’image est contenue dans le bouton. Deux suites ciblées réussies, 1 783 contrôles Godot.
