# Frénésie sanguinaire dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Progression du bonus de dégâts de Frénésie sanguinaire](essais/bonus_frenesie_offre_v0299/Frenesie_sanguinaire_Comparatif.png)

[Voir la fiche complète à une élimination du plafond](essais/bonus_frenesie_offre_v0299/Frenesie_sanguinaire_Horde.png)

La jauge montre le bonus de dégâts acquis dès le choix et la progression restante jusqu’au plafond de +50 %. Les éliminations effectuées depuis le début de la partie comptent. Le compteur affiche le total réel, y compris au-delà du plafond. Les variations de dégâts des défenseurs restent accessibles sous la jauge.

## Pour l’intégration

- Afficher cet aperçu dans R-56. Partir du nombre d’ennemis éliminés depuis le début de la partie et de la règle en vigueur pour le bonus immédiat. La jauge se remplit à hauteur du bonus et le cartouche indique le nombre d’éliminations encore nécessaires ou « Plafond atteint ».
- Cadre de 640 × 110 px et jauge de 608 px. Insérer le cartouche en tête de la zone d’aperçu. Conserver les valeurs de dégâts par défenseur et les boutons de choix et de retour.

## Contrôles de l’atelier

24 captures et douze choix dans les deux factions pour des compteurs de 0, 1, 17, 49, 50 et 73 éliminations. Le gain correspond à celui du moteur après le choix, puis après une élimination supplémentaire. Les douze comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 54 563 contrôles Godot et 17 contrôles Python.
