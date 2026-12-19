# Exécution dans le détail de l’offre

Maquette contrôlée sur le Gué en v0.299, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Seuil, boss et relève du Revenant dans l’offre Exécution](essais/bonus_execution_offre_v0299/Execution_Comparatif.png)

[Voir la fiche complète côté Horde](essais/bonus_execution_offre_v0299/Execution_Horde.png)

Quatre cas illustrent un coup qui retire 1 PV à une cible de 100 PV maximum. À 10 PV, l’ennemi survit. À 9 PV, Exécution se déclenche. Le boss subit les dégâts du coup et survit à 9 PV. Le Revenant peut encore se relever après une exécution.

## Pour l’intégration

- Afficher cet aperçu dans R-45. Les flèches montrent les PV après le coup, avant le traitement de l’exécution. Le pictogramme indique le résultat du bonus. Utiliser les portraits adverses de la faction jouée.
- Garder le texte de la règle et ses exceptions. Le modèle exige une perte réelle de PV. Une attaque entièrement absorbée ne déclenche pas l’effet. Le seuil reste strict et utilise les PV précis du moteur. Afficher les exemples en PV entiers.
- Prévoir quatre cadres de 473 × 86 px sur deux colonnes. Garder les boutons de choix et de retour.

## Contrôles de l’atelier

Quatre captures et 22 cas moteur dans les deux factions. Couverture du seuil exact, du passage juste en dessous, du boss, du Revenant avant et après sa relève, d’un coup absorbé, d’un coup sans dégâts et d’un coup fatal par ses propres dégâts. Les deux comparaisons d’images limitent la modification à la zone d’aperçu. Les deux suites ciblées passent avec 449 contrôles Godot et 17 contrôles Python.
