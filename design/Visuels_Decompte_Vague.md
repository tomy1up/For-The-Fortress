# Compte à rebours de l’annonce de vague

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Le bandeau sépare le nom de la vague et les secondes avant le départ. La finale conserve le crâne et le nom du boss. Le cartouche de secondes disparaît lorsque la vague démarre.

![Compte à rebours et départ](essais/decompte_vague_v0295/Annonce_comparatif.png)

[Voir la finale sur la mission 197](essais/decompte_vague_v0295/Annonce_finale.png)

## Pour l’intégration

- Dans la branche de compte à rebours de `_update_wave_notice`, afficher « VAGUE N / 10 » ou « VAGUE FINALE ». Conserver le nom du boss sur la même ligne pour la finale.
- Afficher `ceili(countdown_remaining)` suivi de « s » dans un cartouche de 70 × 34 px en (438, 4), relatif au bandeau actuel. Chiffres centrés à 20 px, fond `#3c3020`, bordure `#b4975c`, texte `#ffe2a3`. La hauteur et la position du bandeau restent celles de la v0.295.
- Retirer le cartouche au départ et suivre les conditions d’apparition existantes. Conserver le fondu, les pictogrammes et le bouton de départ dans le panneau de mission.

## Contrôles

90 états et huit captures. Contrôle du compte à rebours à 5 s, 3 s et moins d’une seconde, du départ et du cas hors de la fenêtre d’annonce, aux vitesses ×1, ×2 et ×10. La finale et la jauge du boss restent séparées à l’écran. Les 78 contrôles de référence des annonces passent. Les différences de pixels restent dans le bandeau. Maquette sans modification du jeu.
