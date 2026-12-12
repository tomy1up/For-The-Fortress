# Boutique · statistiques des recrues

Maquette du 12 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 12 décembre 2026.

![Comparatif des statistiques](essais/stats_boutique_v0322/Comparaison.png)

[Voir deux cartes dans la boutique](essais/stats_boutique_v0322/Boutique.png)

Les deux cartes présentent dans le même ordre le recrutement en or de combat, les dégâts par tir et le délai entre deux tirs. La ligne suivante garde le détail des effets. Les PO qui servent à débloquer la recrue restent sur le bouton d’achat.

## Pour le branchement

Dans shop_screen.gd, conserver le texte de Stats pour l’accessibilité. Dans chaque carte, trois cadres de 176 × 46 px à partir de (24, 201), au pas de 184 px. Fond 192f28, bord 39574b sur 1 px et rayon 4 px. Icônes or_16, degats_16 et cadence_16 en (9, 15). Libellé de 13 px en (33, 2), couleur b1c8b9. Valeur de 16 px en (33, 20), f4d18a pour le prix et f1ecd9 ailleurs. Lire price, damage et interval dans card.stats.

Conserver les détails existants en 14 px à (47, 254), avec le pictogramme de 16 px en (24, 257) fourni par ShopMarks.area_icons ou curse_icon. Réutiliser _number pour enlever le zéro décimal inutile sans arrondir les dégâts. Réinitialiser la ligne à chaque changement de carte. Aucun élément ne prend le focus ni la souris.

## Vérification

Atelier Godot à 1280 × 800. Vingt paires avant-après couvrent les 40 fiches des deux factions. Contrôle des valeurs principales par rapport aux libellés existants, de la largeur des textes, des pixels hors statistiques, du profil et du focus. Sur le jeu actuel, test_shop_interface, test_shop_comparison, test_shop_area_v279 et test_shop_burn_v278 passent avec 2 383 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
