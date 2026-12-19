# Aperçu du prochain rang d’un talent

Maquette contrôlée sur la v0.294 et présentée le 4 décembre 2026 pour avis. Le bandeau « Prochain rang » distingue les valeurs actuelles et futures. La description conserve les bénéficiaires, y compris les unités alternatives, et la ligne sous l’aperçu conserve le coût ou la condition qui bloque l’investissement.

Acceptée pour le prototype le 9 décembre et intégrée en v0.320. [Fiche de branchement](Reperes_v0320.md)

![Aperçus de rang à taille de jeu](essais/prochain_rang_v0294/Apercus_rangs.png)

[Voir l’écran actuel](essais/prochain_rang_v0294/Talents_avant.png) · [Voir la proposition en plein écran](essais/prochain_rang_v0294/Talents_proposition.png)

## Pour l’intégration

- Dans `_inspect`, alimenter trois lignes avec la description, le résultat de `_rank_gain` et le coût ou la raison. Garder les montants et les groupes de familles fournis par la prévision. Le bandeau peut abréger « et ses alternatives » quand la description les mentionne déjà.
- Ancrer les lignes sur la position du texte actuel et conserver la largeur calculée par `_show_detail_portraits`. Le bandeau réserve 118 px au libellé et laisse la largeur restante aux gains. Fond `#1e382b` pour un rang disponible et `#1b322b` pour un aperçu encore inaccessible. Les chiffres peuvent revenir à la ligne, avec un ajustement de taille uniquement si le texte l’exige.
- Garder le bandeau absent quand la prévision est vide. En particulier, un rang maximum ou une sauvegarde indisponible garde la fiche d’origine. Conserver les portraits, les prérequis, les règles de survol et l’investissement par clic.

## Contrôles

882 fiches consultées dans les deux factions et huit états, dont 100 aperçus de prochain rang. 95 aperçus restent à 14 px, deux à 13 px et trois à 11 px. Douze captures sans changement hors de la fiche du talent et 747 contrôles de référence réussis. L’inspection conserve le focus et la sauvegarde. Maquette sans modification du jeu. [Mesures](essais/prochain_rang_v0294/Mesures.json)
