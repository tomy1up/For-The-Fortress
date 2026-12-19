# Rage du désespoir dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![PV manquants de la forteresse et dégâts de Rage du désespoir](essais/bonus_rage_offre_v0299/Rage_du_desespoir_Comparatif.png)

[Voir la fiche complète au plafond côté Horde](essais/bonus_rage_offre_v0299/Rage_du_desespoir_Horde.png)

La première jauge montre l’état de la forteresse et ses PV manquants. La seconde indique le gain de dégâts calculé sur cet état et son plafond. À 12 PV sur 20, les 8 PV manquants donnent +24 % aux dégâts. Le gain atteint +45 % à partir de 15 PV manquants et peut diminuer après des soins.

## Pour l’intégration

- Afficher cet aperçu dans R-49. Calculer les PV manquants avec les PV actuels et maximum au moment de l’aperçu. Faire correspondre le gain aux dégâts calculés par le modèle, à raison de +3 % par PV manquant jusqu’à +45 %. Conserver les PV en nombres entiers.
- Prévoir deux cadres de 446 × 110 px, séparés par une flèche, avec des jauges de 414 px. Les statistiques par défenseur restent sous le cartouche, dans la zone défilante. Conserver les boutons de choix et de retour.

## Contrôles de l’atelier

24 captures et douze choix dans les deux factions. Couverture d’une forteresse intacte, de deux plafonds de PV, des états juste avant le seuil et au-delà, et des soins de fin de vague. La valeur de la maquette correspond au calcul du moteur après le choix et la valeur du modèle s’ajuste après soins. Les douze comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 54 563 contrôles Godot et 17 contrôles Python.
