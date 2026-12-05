# Pictogrammes dans le détail d’une offre de bonus

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Effet, condition et contrepartie dans les titres de trois offres](essais/bonus_fiches_offres_v0298/Detail_offres.png)

[Voir la fiche complète de Cadence effrénée côté Horde](essais/bonus_fiches_offres_v0298/Cadence_effrenee_Horde.png)

L’ouverture d’une offre masque la carte et sa bande de pictogrammes. La maquette reprend cette bande à côté du titre de la fiche. Le joueur retrouve les mêmes signes en relisant les chiffres et les conditions. La bande affiche aussi les contreparties, par exemple la baisse de portée pour Cadence effrénée.

## Pour l’intégration

- Afficher la bande dans le détail d’une offre normale ou héroïque, à 20 px après la largeur mesurée du titre, à sa hauteur + 2 px. Reprendre le format 32 px des offres et les associations par faction de BonusIcons.Strip.
- Conserver la description, l’aperçu avec la défense actuelle, le bouton de choix et le retour. Le détail des bonus déjà acquis conserve la proposition séparée pour les états de protection.

## Contrôles de l’atelier

Les 75 fiches ont été ouvertes dans chaque faction. Vérification du placement, des textures, de la présence du bouton de choix et de la bande d’origine masquée. Vingt captures à taille native couvrent cinq offres par faction avant et après. Les dix comparaisons limitent la modification à la zone du titre et le retour au clavier rend le focus au bouton de la carte ouverte.
