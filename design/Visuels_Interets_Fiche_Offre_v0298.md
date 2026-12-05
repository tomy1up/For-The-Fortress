# Intérêts dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Aperçu du gain d’intérêts pour un solde courant, un petit solde et un gain plafonné](essais/bonus_interets_offre_v0298/Interets_Comparatif.png)

[Voir la fiche complète côté Horde](essais/bonus_interets_offre_v0298/Interets_Horde.png)

La fiche applique la règle des intérêts au solde actuel. Le montant indiqué est celui que le joueur recevrait à la fin d’une vague gagnée si le solde de fin de vague est le même. La jauge représente le gain sur son plafond de 25 or. À 9 or le gain est nul, à 85 or il est de 8 et à 380 or il est plafonné à 25.

## Pour l’intégration

- Afficher le cartouche de 544 × 91 px à la place du rappel redondant de la règle dans l’aperçu de l’offre R-43. Garder la description complète et le calcul d’arrondi en haut de la fiche. Réutiliser la règle de versement existante pour le calcul de l’estimation.
- Garder le solde de référence, le gain et le plafond visibles ensemble. Afficher « 0 or » si le gain est nul. La jauge a une largeur fixe de 405 px et sa partie remplie représente le rapport entre le gain estimé et le plafond.
- L’intitulé précise que le versement intervient à la fin d’une vague gagnée sous réserve du solde. Garder la distinction avec les versements immédiats de Trésor de guerre et Fortune royale.

## Contrôles de l’atelier

32 captures sur les deux factions pour huit soldes, dont les seuils 9/10 et 249/250 or. Les seize choix laissent le solde intact au moment de la sélection. L’appel au traitement de fin de vague gagnée verse ensuite le montant estimé lorsque le solde de référence est inchangé. Les seize comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 449 contrôles Godot et 17 contrôles Python.
