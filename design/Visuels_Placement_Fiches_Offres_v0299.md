# Formation serrée et Francs-tireurs dans le détail des offres

Maquette contrôlée sur le Gué et à la Grotte aux Cristaux en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Bénéficiaires de Formation serrée et Francs-tireurs sur le même déploiement](essais/bonus_placement_offre_v0299/Formation_Francs_tireurs_Comparatif.png)

[Voir la fiche complète de Francs-tireurs côté Horde](essais/bonus_placement_offre_v0299/Francs_tireurs_Horde.png)

La miniature marque en doré les défenseurs qui bénéficient du bonus avec leur placement actuel. Formation serrée relie les voisins qui remplissent la condition. Francs-tireurs signale les défenseurs isolés. Les portraits et le gain figurent à côté de la miniature. Les variations chiffrées restent disponibles sous l’aperçu.

## Pour l’intégration

- Afficher cet aperçu dans R-26 et R-27. Utiliser les bénéficiaires renvoyés par le modèle pour le déploiement courant. Formation serrée s’applique si un autre défenseur est à 3 ou moins. Francs-tireurs s’applique s’il n’y a aucun voisin à 4,2 ou moins.
- Réutiliser la miniature de campagne en 539 × 230 px. Dessiner les liens entre voisins en pointillé sous les décors et les repères d’emplacement, puis poser les losanges des bénéficiaires. Laisser les emplacements vides et les autres unités visuellement distincts.
- Garder le détail des statistiques sous la miniature lorsque des défenseurs sont concernés, ainsi que les boutons de choix et de retour.

## Contrôles de l’atelier

24 captures et douze choix dans les deux factions. Couverture d’un défenseur seul, de trois défenseurs isolés et d’un déploiement mixte sur une carte à trois entrées. Le moteur confirme les bénéficiaires, les dégâts et la portée après le choix. Le défilement donne accès aux statistiques. Les douze comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 54 563 contrôles Godot et 17 contrôles Python.
