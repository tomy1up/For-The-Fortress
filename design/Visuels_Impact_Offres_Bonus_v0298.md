# Comparer les effets d’une offre sur les défenseurs

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison des valeurs avant choix de Cadence effrénée](essais/bonus_impact_v0298/Cadence_effrenee_Comparatif.png)

[Voir la fiche complète côté Horde](essais/bonus_impact_v0298/Cadence_effrenee_Horde.png)

Une ligne par défenseur réunit son portrait, son nom et les seules valeurs modifiées. La flèche et les deux chiffres restent lisibles indépendamment des couleurs. Le vert indique un avantage et le corail une contrepartie. Par exemple, un intervalle plus court est favorable, alors qu’une portée plus courte est défavorable.

## Pour l’intégration

- Alimenter les lignes directement avec les valeurs de l’aperçu de combat. La maquette reprend les données affichées par le jeu existant. Préserver les précisions d’affichage de chaque statistique. Déterminer le sens favorable selon la statistique à partir des valeurs du modèle.
- Conserver les lignes sur la forteresse, les achats, l’or et les conditions propres à l’offre. Si aucun défenseur actuel ne change, garder la présentation actuelle de l’aperçu.
- Lignes de 58 px au pas de 64 px, portrait de 40 × 44 px, colonnes au pas de 154 px, cinq valeurs par ligne avant retour. Conserver le défilement dans la zone actuelle, avec retour en haut à l’ouverture d’une autre offre.

## Contrôles de l’atelier

Seize captures avec six défenseurs dans les deux factions. Cadence effrénée couvre la hausse de cadence, la perte de portée et le défilement jusqu’aux dernières lignes. Armes affûtées et Ascension couvrent les variations de dégâts et de niveau. La Herse vérifie l’aperçu sans défenseur concerné. L’atelier a affiché 76 variations et contrôlé le retour de focus. La suite du panneau de bonus passe avec 70 contrôles Godot et 17 contrôles Python. Les autres offres et les noms longs restent à vérifier au branchement.
