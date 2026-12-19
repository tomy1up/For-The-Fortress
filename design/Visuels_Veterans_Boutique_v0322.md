# Boutique · progression des vétérans

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/veterans_boutique_v0322/Comparatif.png)

[Vétéran royal](essais/veterans_boutique_v0322/Royal.png) · [Chef de guerre vétéran](essais/veterans_boutique_v0322/Chef.png)

## Lecture

Chaque segment doré représente une vague terminée depuis le recrutement en mission. Le vétéran gagne 16 % de ses dégâts initiaux par vague. Le plafond de 90 % limite le sixième gain à 10 points de pourcentage. Les pastilles comparent les dégâts directs par tir avec ceux de l’unité de base.

## Intégration proposée

Pour les types 40 et 45, remplacer la ligne des dégâts directs par trois lignes de 42 px à l’achat, après une vague et au plafond. Recentrer le panneau agrandi de 84 px. Prévoir neuf lignes pour la Horde. Afficher six segments de 12 × 10 px espacés de 3 px. Reprendre le calcul de pivot_bonus sans modifier le profil ni la mission. La vente suivie d’un rachat remet le compteur à zéro.

## Contrôles

Atelier isolé en 1280 × 800. Seules les deux fenêtres prévues changent sur 40 paires de captures. Focus clavier et profil en mémoire conservés. Comparaison de pivot_bonus et de get_stats sur dix indices de vague par faction. La suite test_veterans_v275.gd contrôle aussi l’enchaînement réel des vagues, les reventes et les relectures. Aucun changement dans le jeu.
