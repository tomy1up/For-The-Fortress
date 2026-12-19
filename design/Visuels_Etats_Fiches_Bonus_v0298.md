# États des protections dans les fiches détaillées

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![États de la Herse, de la Muraille vivante et du Dernier souffle dans les fiches](essais/bonus_fiches_etat_v0298/Protections_fiches.png)

[Voir la fiche complète du Dernier souffle côté Horde](essais/bonus_fiches_etat_v0298/Dernier_souffle_Horde.png)

La pastille se place à côté du titre pour rendre le statut visible dès l’ouverture. Elle conserve le pictogramme de l’effet, car la colonne de pictogrammes de l’inventaire disparaît dans la fiche. Les losanges pleins indiquent les protections restantes, les creux les protections dépensées. Le Dernier souffle affiche « Disponible » ou « Utilisé ».

## Pour l’intégration

- Aligner la pastille sur le titre, à 16 px de la fin du texte, en réservant la zone du bouton à droite. Hauteur de 22 px. Largeurs à taille native de 42 px pour la Herse, 94 px pour la Muraille vivante et 102 px pour le Dernier souffle.
- Faire reprendre au détail le statut affiché dans l’inventaire. Le texte de survol précise le nombre restant sur le total et le renouvellement par vague, ou indique si le Dernier souffle est disponible ou utilisé.
- Conserver le retour de focus au bouton qui a ouvert la fiche.

## Contrôles de l’atelier

36 captures avant et après sur les deux factions, avec huit bonus acquis. Vérification du premier usage de la Herse, de la consommation partielle puis totale de la Muraille vivante, du déclenchement du Dernier souffle et du retour de focus. Les 18 comparaisons d’images localisent la modification autour du titre, à distance du bouton et de la description. Les deux suites ciblées totalisent 18 973 contrôles Godot et 17 contrôles Python.
