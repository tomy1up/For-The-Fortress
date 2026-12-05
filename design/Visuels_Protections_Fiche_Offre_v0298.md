# Herse et Muraille vivante dans le détail des offres

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Nombre de passages sans dégâts avec la Herse, la Muraille seule et leur cumul](essais/bonus_protections_offre_v0298/Protections_Comparatif.png)

[Voir la fiche complète avec les deux protections côté Horde](essais/bonus_protections_offre_v0298/Muraille_et_Herse_Horde.png)

La fiche indique combien d’arrivées seront sans dégâts au début de chaque vague si le joueur accepte l’offre. Les losanges reprennent le repère des protections acquises. Si l’autre protection est déjà acquise, la fiche montre les deux rangées dans l’ordre où elles s’épuisent. Avec la Herse et la Muraille vivante, la réserve du prototype couvre six arrivées.

## Pour l’intégration

- Afficher la capacité par vague dans le détail des offres R-47 et H-11, à la place du rappel redondant de la règle. Garder la description en tête de fiche. Utiliser cinq losanges pour la Muraille vivante dans les règles actuelles, ou la capacité définie par le modèle pour les règles historiques.
- Afficher la Herse en premier, une rangée par protection. Les mentions « Déjà acquise » et « Avec ce choix » différencient les deux sources. Utiliser les capacités au début de vague, y compris si la réserve de la vague précédente a déjà été dépensée.
- Cadre de 544 px de large et 99 ou 132 px de haut, losanges de 10 px au pas de 17 px. Conserver les états de consommation dans les fiches consultées après acquisition, conformément à leur maquette.

## Contrôles de l’atelier

20 captures et dix choix dans les deux factions. La Herse et la Muraille ont été vérifiées seules et en cumul, ainsi qu’avec l’ancienne capacité de trois passages pour la Muraille. Le premier passage excédentaire réduit les PV après épuisement de la réserve. Le premier passage de la vague suivante est protégé. Les dix comparaisons d’images limitent le changement à la zone d’aperçu. Les deux suites ciblées passent avec 1 745 contrôles Godot et 17 contrôles Python.
