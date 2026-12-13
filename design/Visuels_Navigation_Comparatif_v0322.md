# Boutique · parcourir les comparatifs

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Fronde elfe entre deux fiches](essais/navigation_comparatif_v0322/Fronde.png)

[Première recrue de l’Alliance](essais/navigation_comparatif_v0322/Premiere.png) · [Dernière recrue de la Horde](essais/navigation_comparatif_v0322/Derniere.png)

## Navigation proposée

Chaque bouton montre la recrue voisine dans l’ordre du catalogue de la faction. Le clic ou la flèche correspondante du clavier change de fiche, y compris entre deux pages. Masquer et désactiver la direction indisponible aux extrémités. Échap ou Retour referme le comparatif sur la page de la dernière recrue consultée et rend le focus à son bouton Comparer. La consultation ne modifie aucun choix ni achat.

## Intégration proposée

Sur le voile du comparatif, boutons de 108 × 76 px en (46, 362) et (1126, 362), indépendants de la hauteur du tableau. Portraits de 64 × 64 px, nom en infobulle et libellé accessible avec direction. Position dans la faction en haut à droite du tableau. Recalculer les lignes et les décalages depuis leurs positions initiales à chaque fiche. Conserver les commandes de la boutique sous le voile inactives.

## Contrôles

Atelier Godot isolé à 1280 × 800. 100 affichages sur deux profils en mémoire. Pour chaque faction, parcours des 20 fiches par signal des boutons, retour par événements de flèche gauche, puis 11 clics simulés au même point sur le bouton droit. Échap sur la douzième fiche ramène à la page 6 et au second bouton Comparer. Profils inchangés. Aucun changement dans le jeu.
