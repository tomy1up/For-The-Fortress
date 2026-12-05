# Focus clavier au passage d’un choix ordinaire au choix héroïque

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison du focus au passage au choix héroïque](essais/focus_transition_heroique_v0296/Focus_choix_heroique.png)

[Voir l’écran de choix héroïque proposé](essais/focus_transition_heroique_v0296/Choix_heroique_Horde.png)

Quand Entrée valide un bonus ordinaire, le bouton « Choisir ce bonus » peut garder le focus alors qu’il correspond désormais à une offre héroïque. La maquette place le focus sur « Voir les détails » de la première nouvelle carte. Le joueur peut consulter la nouvelle offre ou rejoindre un bouton de choix avec les commandes habituelles. La planche superpose le repère de carte précédemment validé aux deux images pour rendre le déplacement visible.

## Pour l’intégration

- Distinguer le passage effectif du choix ordinaire au choix héroïque dans le contexte de navigation. À cette transition, si le joueur arrive depuis un bouton de choix, donner le focus au premier bouton de détails visible une fois les nouvelles cartes affichées.
- Garder le reste de la navigation du panneau. En particulier, fermer une fiche doit rendre le focus à son bouton d’origine. Un choix unique ne déclenche pas ce déplacement.
- Vérifier lors du branchement la navigation avec Tab et les flèches, une relance au second écran et la fermeture du panneau.

## Contrôles de l’atelier

Quatre transitions, deux par faction. L’atelier a envoyé des pressions et relâchements de l’action clavier `ui_accept` à l’interface. Dans le rendu actuel, les boutons de choix 1 et 2 conservent leur focus à l’arrivée sur les offres héroïques. Dans l’essai, Entrée ouvre la fiche du premier bonus héroïque et le nombre de bonus acquis reste à un. Seize captures et deux suites ciblées réussies, 1 436 contrôles Godot.
