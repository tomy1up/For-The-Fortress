# Synchronisation simulée des deux lanceurs de la Horde

Atelier Godot du 14 décembre 2026 sur la v0.324. Modèle et vue du Gué pilotés en atelier.

Les lâchers du Traqueur à 0,27 s et du Grenadier à 0,30 s coïncident avec la première main ouverte dans l’atelier. L’intégration des deux planches et des repères reste à faire par Claude. Le lancer du Traqueur sur cible presque verticale conserve un bras horizontal.

En haut, [Traqueur](Silhouettes_Traqueur_v0324.md). En bas, [Grenadier](Silhouettes_Grenadier_v0324.md). À gauche E2 à ×1 et à droite E1 à ×2, 75 images à 50 images par seconde depuis le premier tir. Les angles différents viennent des emplacements. Le montage boucle au premier tir.

La vue de la v0.324 est instanciée en mémoire avec les deux délais et les origines (±30, −38) et (±28, −32) px, sans modifier les scripts du dépôt. Les quatre textures sont chargées depuis design avec niveaux de réduction. Dimensions, descriptions, indices de lâcher 9 et 10 en base zéro, retour à la garde et stabilité du cadre de 84 × 86 pendant cinq rendus à temps suspendu contrôlés sur les quatre essais. Le menu de pause et le jeu exporté ne sont pas couverts.

![Essai au Gué](essais/silhouettes_v0324/Horde_Gue.gif)
