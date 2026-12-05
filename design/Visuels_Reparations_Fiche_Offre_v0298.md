# Réparations dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Aperçu des PV récupérés en fin de vague gagnée avec Réparations](essais/bonus_reparations_offre_v0298/Reparations_Comparatif.png)

[Voir la fiche complète avec des soins cumulés côté Horde](essais/bonus_reparations_offre_v0298/Reparations_Horde.png)

La fiche projette les PV à la fin d’une vague gagnée en partant de l’état actuel de la forteresse. Le vert clair montre le soin supplémentaire apporté par Réparations. Le segment bleuté et son libellé montrent les soins de fin de vague déjà acquis. Le gain supplémentaire est limité aux PV encore manquants après ces soins.

## Pour l’intégration

- Afficher cet aperçu dans l’offre R-41, à la place du rappel de la règle dans la zone d’aperçu. Conserver la description complète au-dessus.
- Calculer les deux projections avec la règle du modèle pour les soins de fin de vague gagnée, avant et après ajout du bonus. Utiliser la différence entre les résultats plafonnés pour la part de Réparations. Garder les nombres de PV entiers.
- Poser les segments sur une même jauge de 608 px dans un cadre de 642 × 132 px. Décrire le cas intact et celui où les soins déjà acquis remplissent la jauge. Le résultat réel suit les PV à la fin de la vague.

## Contrôles de l’atelier

24 captures et douze choix sur les deux factions. Couverture de la forteresse intacte, du cas à un PV manquant et du soin entier, ainsi que du cumul de deux soins Horde. Le choix ne modifie pas les PV sur le moment. Le traitement de fin de vague gagnée confirme la projection pour les PV testés. Les douze comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 450 contrôles Godot et 17 contrôles Python.
