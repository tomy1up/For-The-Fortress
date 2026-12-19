# Résultat de chaque vague dans le bilan

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparatif de la colonne Résultat](essais/resultats_vagues_v0296/Resultats_vagues.png)

[Voir l’onglet Vagues à taille de jeu](essais/resultats_vagues_v0296/Bilan_Horde.png)

La colonne « Résultat » utilise une coche pour une vague terminée, une croix pour une défaite, un tiret pour une vague non jouée et un point d’interrogation pour une vague sans relevé. La forme distingue les quatre états, même sans les couleurs.

## Pour l’intégration

- Conserver les états du tableau existant. Une vague sans relevé et antérieure ou égale à la vague finale est « Non relevée ». Les vagues suivantes sont « Non jouées ».
- Poser chaque pictogramme dans une réserve de 18 × 18 px au début de la cellule. L’infobulle de cellule doit donner le libellé complet et le nom accessible doit garder le résultat en toutes lettres. Conserver la zone de clic de la ligne.
- Le repère du boss dans la première colonne reste indépendant. Au branchement, contrôler l’accès au libellé pour les lignes grisées et le retour depuis la défense finale.

## Contrôles de l’atelier

Six bilans et douze captures dans les deux factions. Victoire, défaite à la deuxième vague et relevé volontairement incomplet. Les changements d’image se limitent à la colonne « Résultat », la sélection de vague fonctionne et le rapport est identique. Deux suites ciblées réussies, 357 contrôles Godot et 17 tests Python.
