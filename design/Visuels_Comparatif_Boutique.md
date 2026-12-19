# Avantages et compromis en boutique

Acceptée pour le prototype par le porteur le 3 décembre 2026. À brancher.

Maquette Godot présentée le 3 décembre 2026 sur la v0.294. Les deux valeurs sont visibles côte à côte. Un + indique un gain de l’unité de boutique, un − une contrepartie. Par exemple, un intervalle plus court donne un + parce que l’unité tire plus vite. Le même signe s’applique à un coût de recrutement plus bas.

![Le Rôdeur elfe comparé à l’Archer elfe](essais/comparatif_boutique_v0294/Comparatif_avant_apres.png)

[Voir les comparaisons d’effets de zone du Grenadier et du Gobelin des braises](essais/comparatif_boutique_v0294/Comparatif_effets.png)

## Réglages proposés

- Réutiliser le classement actuel des lignes comparables. Valeurs égales et effets au déclenchement différent gardent leur libellé et leurs valeurs sans pastille. Les effets périodiques gardent le moment et le type de dégâts.
- Placer une pastille de 18 × 16 px à `x = 754` dans le panneau, à `y = ligne + 7`. Le gain reprend #244338, #83BDA5 et #DAF4CB pour le fond, le filet et le signe. La contrepartie utilise #4A312E, #D69988 et #FFCAB8. Mettre le sens du signe au survol.
- Utiliser les icônes de 16 px des lots 5A et 5B. Laisser un retrait de 24 px au libellé à gauche. La pile de pièces précède le prix de recrutement et la bourse précède le coût de déblocage en PO. Garder les précisions sur les talents et le niveau de comparaison.

## Contrôles

Les 40 fiches actives et leurs 235 lignes ont été ouvertes sur des profils d’essai, dans les deux factions. Les libellés et les valeurs comparées tiennent à côté des pastilles. Le coût et l’intervalle suivent le sens inverse des autres caractéristiques. Le focus revient au bouton qui a ouvert le comparatif. Dix captures montrent cinq fiches avant et après. Les écarts restent dans la zone des caractéristiques et de la note de déblocage. [Relevé](essais/comparatif_boutique_v0294/Mesures.json)

Les suites existantes du comparatif et des effets de zone passent respectivement 224 et 1 020 contrôles sur la v0.294 de référence. Le branchement de production suit l’avis du porteur.
