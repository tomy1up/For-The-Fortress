# Hiver éternel dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.300, proposée au porteur le 5 décembre 2026.

Acceptée pour le prototype le 9 décembre et intégrée en v0.320. [Fiche de branchement](Reperes_v0320.md)

![Distance parcourue en cinq secondes avec Hiver éternel et un ralentissement](essais/bonus_hiver_offre_v0300/Hiver_eternel_Comparatif.png)

[Voir la fiche complète côté Horde](essais/bonus_hiver_offre_v0300/Hiver_eternel_Horde.png)

Trois lignes comparent la distance parcourue par le même ennemi pendant cinq secondes. Hiver éternel s’applique dès son entrée et lui laisse 70 % de sa vitesse de base. Avec un ralentissement temporaire de facteur ×0,6 qui couvre ces cinq secondes, il avance à 42 % de sa vitesse de base. Le bonus permanent s’applique aussi au boss et aux champions Insensibles.

## Pour l’intégration

- Afficher cet aperçu dans l’offre H-05. Partir des facteurs de vitesse utilisés par les règles en cours et multiplier les deux facteurs pour le cumul. Garder la distinction entre la vitesse appliquée dès l’entrée et le ralentissement temporaire, dont l’illustration suppose qu’il est actif pendant tout l’intervalle.
- Trois rangées de 929 × 49 px, au pas de 59 px. Les traits partagent une échelle de 492 px pour la distance à vitesse de base. Le portrait montre le point atteint sur cette échelle. Conserver la description et les boutons de choix et de retour.
- Pour les anciennes règles, prendre les facteurs historiques et harmoniser les chiffres de la description avec ceux de l’aperçu.

## Contrôles de l’atelier

Huit captures dans les deux factions avec les règles actuelles et historiques. 28 distances mesurées dans le moteur, dont la combinaison avec un ralentissement temporaire ainsi que des essais sur le boss et un champion Insensible. Les quatre comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 1 396 contrôles Godot et 17 contrôles Python.
