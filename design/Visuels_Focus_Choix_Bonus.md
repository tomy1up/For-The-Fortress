# Repère de la carte active dans les choix de bonus

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Repère au-dessus de la carte associée au bouton actif](essais/focus_bonus_v0296/Carte_active_clavier.png)

[Voir l’écran de choix héroïque complet](essais/focus_bonus_v0296/Choix_heroique_Horde.png)

Quand « Voir les détails » ou « Choisir ce bonus » reçoit le focus, deux coins clairs repèrent le haut de la carte concernée. Le bouton garde son cadre de focus, la rareté conserve son habillage. Le repère disparaît quand le focus quitte les cartes.

## Pour l’intégration

- Suivre le bouton qui a réellement le focus. Montrer les deux coins sur sa carte visible en liste d’offres ou de bonus acquis. Les masquer pour la relance, le retour et la fiche détaillée.
- Dessiner les coins en haut de la carte, à 10 px de ses bords. Segments de 12 px, ombre de 4 px et trait de 1,5 px. Garder la zone de clic et l’ordre de navigation existants.
- Au retour de la fiche, le jeu remet déjà le focus sur « Voir les détails » de la carte d’origine. Le repère doit suivre ce retour. Vérifier le parcours complet avec Tab et les flèches après branchement.

## Contrôles de l’atelier

36 captures, listes ordinaires et héroïques ainsi qu’inventaire à huit cartes, dans les deux factions. L’atelier a attribué le focus dans le moteur et activé les boutons d’ouverture et de retour de la fiche. La comparaison d’images confirme que seules les deux marques de la carte associée changent. Deux suites ciblées réussies, 1 436 contrôles Godot et 17 tests Python.
