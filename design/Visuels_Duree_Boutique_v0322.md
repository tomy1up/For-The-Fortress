# Boutique · dégâts sur la durée

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/duree_boutique_v0322/Comparaison.png)

[Pyromancien humain](essais/duree_boutique_v0322/Pyromancien.png) · [Brûleur de cendres](essais/duree_boutique_v0322/Bruleur.png) · [Chaman des marais](essais/duree_boutique_v0322/Chaman.png)

La ligne précise les deux échéances après un tir isolé de niveau 1 sans bonus. Un nouveau tir de la même source sur la même cible remplace l’effet et relance son délai dans _apply_curse. Le Chaman des marais peut tirer à nouveau après 1,8 s. Éviter de promettre un total.

## Intégration proposée

Réutiliser la dernière ligne des effets périodiques. Identifier chaque colonne séparément avec ShopMarks.curse_icon et _curse_label sur le type concerné. Sans curse_damage, afficher « Aucun ». Sinon, placer le nom et le pictogramme au-dessus des deux valeurs de curse_damage formatées avec _number. Conserver les indications accessibles et retirer les repères au changement de fiche.

Origine verticale 6 px au-dessus de la ligne existante. Libellé à x 24, colonnes à 324 et 624. Brûlure en ffc188, malédiction en d6bcfa. Repères de temps de 35 × 19 px sur fond 2a4941 à y + 23 au pas de 125 px. Valeurs à x + 43 en 16 px. Flèche à x + 89. Aucun changement de hauteur du panneau.

## Contrôles

40 paires avant-après en atelier Godot 1280 × 800 avec les maquettes précédentes du comparatif. Seules les dernières lignes des fiches 15, 21 et 33 changent. Valeurs comparées au texte actuel, largeurs, marge du pied, profil et focus contrôlés. Les suites test_shop_interface, test_shop_comparison, test_shop_area_v279, test_shop_burn_v278 et test_shop_v302 du jeu actuel passent avec 9 328 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
