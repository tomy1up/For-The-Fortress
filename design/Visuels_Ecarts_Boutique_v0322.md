# Boutique · écarts dans le comparatif

Maquette du 13 décembre 2026 sur la v0.322. Écarts acceptés provisoirement par le porteur le 13 décembre 2026.

![Écarts à taille native](essais/ecarts_boutique_v0322/Ecarts.png)

[Pyromancien](essais/ecarts_boutique_v0322/Pyromancien.png) · [Grenadier](essais/ecarts_boutique_v0322/Grenadier.png) · [Gobelin des braises](essais/ecarts_boutique_v0322/Braises.png)

Le signe exprime la variation numérique de la recrue par rapport à l’unité de base. La couleur garde le sens du repère actuel. Un coût ou un délai inférieur est favorable. Une baisse des dégâts ou de la portée est défavorable.

## Intégration proposée

Sur les seules lignes où le jeu affiche déjà une pastille, utiliser la différence entre les deux valeurs de la paire existante, recrue moins base. Conserver la décision de Trend.good et les infobulles de Benefit. Pour éviter les résidus de calcul, formater la valeur absolue à la précision des données avec la virgule française. Préfixer le signe et ajouter « or » au recrutement ou « s » à l’intervalle. Une égalité ou des effets non comparables ne reçoivent pas de pastille.

Dans comparison_panel, cadre de 98 × 26 px à x 806 et y de la ligne + 1, coins de 5 px, filet de 1 px et texte centré en 15 px. Reprendre les trois couleurs de BENEFIT_INKS. Réinitialiser les lignes masquées à chaque ouverture.

## Contrôles

40 paires avant-après dans Godot à 1280 × 800. 165 écarts vérifiés contre les valeurs affichées et le sens des tendances, largeurs contrôlées. Changements de pixels limités aux colonnes des pastilles. Profil et focus du bouton de retour préservés. Sur le jeu actuel les suites test_shop_interface, test_shop_comparison, test_shop_area_v279, test_shop_burn_v278 et test_shop_v302 passent avec 9 328 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
