# Perce-armures dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Contournement des protections et bonus contre les lourds](essais/bonus_perce_offre_v0299/Perce_armures_Comparatif.png)

[Voir la fiche complète côté Horde](essais/bonus_perce_offre_v0299/Perce_armures_Horde.png)

La fiche présente deux effets. À gauche, le tir atteint les PV malgré un bouclier ou le trait Blindé, même si l’ennemi est léger. Le bouclier reste en place. À droite, un ennemi lourd sans protection subit le bonus de dégâts. Les trois exemples prennent le même tir direct de 20 dégâts de base.

## Pour l’intégration

- Afficher cet aperçu dans H-10. Présenter deux cadres de 482 × 170 px et garder l’intitulé « Exemples pour un tir direct de 20 dégâts de base ».
- Associer la pastille « Lourds » à l’icône des dégâts dans l’offre comme dans la fiche héroïque. Sa condition concerne la hausse de dégâts contre les ennemis lourds. Le premier cadre reprend le pictogramme Perce-armures pour les protections ignorées.
- Suivre le taux en vigueur pour les dégâts contre les lourds. Pour les anciennes règles, aligner la phrase de description et l’aperçu sur ce même taux. Conserver les PV affichés en nombres entiers.

## Contrôles de l’atelier

Huit captures sur les deux factions avec les règles actuelles et historiques. 24 tirs d’exemple évalués dans le moteur, avec ou sans le bonus. Le tir retire 0 puis 20 PV face au bouclier, 14 puis 20 PV face à Blindé et 20 puis 30 PV face au lourd dans les règles actuelles. Le lourd passe de 20 à 25 PV retirés dans les anciennes règles. Les quatre comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 381 515 contrôles Godot et 17 contrôles Python.
