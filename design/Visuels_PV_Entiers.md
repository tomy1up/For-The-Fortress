# Points de vie affichés en nombres entiers

Décision du porteur le 5 décembre 2026. La maquette corrigée est acceptée pour le prototype. Tout nombre de points de vie destiné au joueur s’affiche sans décimales. La règle s’applique aux PV des ennemis, du boss et de la forteresse, ainsi qu’aux montants explicitement présentés en PV, comme les contributions au bilan.

![Comparatif de la prévision et de l’inspection](essais/capacites_prevision_v0295/PV_entiers_avant_apres.png)

Arrondir à l’entier le plus proche. Un ennemi vivant avec des PV strictement positifs affiche au moins 1 PV. Appliquer ce minimum aux PV restants et au maximum d’une entité vivante, et garder 0 pour un solde nul ou une contribution arrondie à zéro. Les jauges, les données de partie et le rapport de rejeu restent calculés avec leur précision actuelle. Les durées, pourcentages et caractéristiques de dégâts conservent leur propre format.

## Pour l’intégration

| Surface | Point d’affichage |
| --- | --- |
| Prévision de vague | Quantité de PV dans la ligne de groupe et dans l’infobulle. Le repositionnement de la menace se fait après mise à jour du texte. |
| Inspection et panneau du boss | PV restants et maximum partagent le même format à toute difficulté. Les jauges continuent à lire les valeurs brutes. |
| Rencontres | PV de chaque fiche de la mission et de chaque vague. |
| Bilan et rapport lisible | PV retirés par défenseur, détail par composante, part du boss et texte de son issue. Calculer chaque total à partir des données brutes avant son arrondi. Le rapport lisible emploie actuellement le même formateur pour les secondes et les PV du boss. Appliquer l’arrondi aux seuls arguments en PV. |
| Forteresse | La valeur et le maximum s’affichent déjà en entiers dans les écrans contrôlés. |

## Contrôles

La maquette de la prévision des capacités a été régénérée avec des PV entiers. Trente-deux captures dans les deux factions couvrent la prévision, l’inspection et le bandeau du boss. Quarante-deux valeurs ont été vérifiées dans la maquette. Les différences de pixels restent dans les panneaux concernés. Un ennemi de test à 0,2 PV s’affiche à 1 PV et sa jauge garde la valeur exacte. Les cinq suites de référence de la prévision, de l’inspection, du boss, du bilan et du rapport totalisent 1 007 contrôles réussis. L’application dans Rencontres et les bilans est documentée pour le branchement.
