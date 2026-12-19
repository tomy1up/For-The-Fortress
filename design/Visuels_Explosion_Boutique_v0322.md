# Boutique · déclenchement des explosions

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/explosion_boutique_v0322/Comparaison.png)

[Alchimiste](essais/explosion_boutique_v0322/Alchimiste.png) · [Gobelin des braises](essais/explosion_boutique_v0322/Braises.png)

Le comparatif précise que la cible doit mourir dans les quatre secondes après avoir été touchée. Un nouveau tir renouvelle ce délai. Les dégâts de zone de la recrue et de son unité de base dépendent de conditions différentes, donc aucun écart chiffré sur ces lignes.

## Intégration proposée

Pour les types 39 et 44, lire volatile_seconds et volatile_damage dans le modèle. Ajouter « Déclenchement » avant les dégâts de zone. Afficher « À l’impact » pour le Mage humain et le Sapeur gobelin, puis « Si la cible meurt dans les 4 s » pour leur alternative. Reporter les seuls dégâts dans la ligne suivante et garder le nombre de voisins et le rayon. Réinitialiser la présentation en changeant de fiche.

Conserver les dimensions du panneau. Quatre lignes à y 319 au pas de 35 px, police 16, colonnes x 48, 324 et 624. Bandeau de 912 × 32 en (14, 318), fond 213d33, coins de 4 px, pictogramme cadence_16, condition en f6d794. Ne pas déplacer les boutons, le coût ou les lignes précédentes.

## Vérification

Atelier à 1280 × 800 avec les écarts chiffrés sur les deux versions. Sur 40 paires, seuls les deux blocs prévus changent. Largeurs, marge du pied, profil et focus contrôlés. Les suites test_shop_effects, test_shop_interface, test_shop_comparison, test_shop_area_v279 et test_shop_lot4 du jeu actuel passent avec 1 538 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
