# Pacte de sang dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Aperçu de la baisse des PV maximum et des dégâts des défenseurs](essais/bonus_pacte_offre_v0298/Pacte_de_sang_Comparatif.png)

[Voir la fiche complète avec Réparations côté Horde](essais/bonus_pacte_offre_v0298/Pacte_de_sang_Horde.png)

La contrepartie du Pacte de sang est affichée au-dessus des gains de dégâts par défenseur. Le cartouche précise le moment de la perte et montre les PV qui résulteraient d’une fin de vague gagnée à partir des PV actuels. Si des soins de fin de vague ont déjà été acquis, l’aperçu en tient compte et l’indique. Au plancher de 1 PV maximum, le cartouche signale que le minimum est atteint.

## Pour l’intégration

- Afficher le cartouche au-dessus de l’aperçu des défenseurs pour l’offre H-12. Garder la description et les gains pour les défenseurs. Reprendre leur présentation par ligne au branchement.
- Projeter la valeur à la fin d’une vague gagnée en suivant l’ordre du modèle. Appliquer les soins de fin de vague déjà acquis, puis réduire le plafond et borner les PV à ce plafond. Le minimum est de 1 PV maximum. Garder les nombres de PV entiers.
- Prévoir un cadre de 704 × 63 px dans la zone défilante et 82 px avant le début des lignes des défenseurs. Reprendre la tour et la flèche de contrepartie lorsque le maximum baisse.

## Contrôles de l’atelier

Seize captures et huit choix dans les deux factions. Profils vérifiés avec une forteresse intacte ou blessée, des soins déjà acquis et le plancher de 1 PV. Le choix applique les changements de dégâts et laisse les PV inchangés. Le traitement de fin de vague gagnée confirme les PV indiqués dans la projection à partir de l’état testé. Les huit comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 1 436 contrôles Godot et 17 contrôles Python.
