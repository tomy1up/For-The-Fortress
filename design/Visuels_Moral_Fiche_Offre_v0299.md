# Moral montant dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Progression des dégâts de Moral montant dans les vagues restantes](essais/bonus_moral_offre_v0299/Moral_montant_Comparatif.png)

[Voir la fiche complète après la vague 2 côté Horde](essais/bonus_moral_offre_v0299/Moral_montant_Horde.png)

La frise montre le bonus de dégâts à partir de la prochaine vague. Après un choix à la fin de la vague 4, la frise démarre à +8 % en vague 5 et se termine à +18 % en vague 10. Les pourcentages des vagues déjà terminées ne sont pas affichés. Le +18 % est la valeur de la dernière vague de campagne.

## Pour l’intégration

- Afficher cet aperçu dans R-33. Utiliser le calcul du moteur sur chaque numéro de vague restant. L’offre s’ouvre avant que le compteur passe à la suivante. L’aperçu ordinaire des défenseurs se fonde sur la vague qui vient de se terminer.
- Afficher une tuile de 110 × 153 px par vague, au pas de 120 px. Mettre la première vague à venir en évidence. Les barres partagent l’échelle de progression de la mission. Garder la description et les boutons de choix et de retour.

## Contrôles de l’atelier

Seize captures et huit choix dans les deux factions, en fin de vague 2, 4, 6 ou 8. Quarante préparations de vague contrôlées dans le moteur, avec le gain attendu à chaque changement de numéro. Les huit comparaisons d’images limitent la modification à la zone d’aperçu. Le mode infini reste en dehors de cet essai de campagne. Les deux suites ciblées passent avec 449 contrôles Godot et 17 contrôles Python.
